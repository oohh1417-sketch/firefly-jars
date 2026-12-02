#!/usr/bin/env python3
"""Send iPhone builds to the family TestFlight link (the external group "Family").

People who join with the public link are *external* testers. Apple only shows them
a build that is (1) added to their group and (2) passed Beta App Review. Builds from
ios.yml only reach the internal group "Me", so the family link had nothing to install.

Usage:
  asc_testflight.py check            read-only: groups, builds, review states
  asc_testflight.py next-version     prints AUTO_VERSION=<live App Store version + 0.0.1> for $GITHUB_ENV
  asc_testflight.py share [BUILD]    add BUILD (default: newest) to "Family",
                                     set its "What to Test" and submit it for Beta App Review
Env: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_FILE, optional WHAT_TO_TEST
"""
import os, sys, json, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asc_signing as a

BUNDLE = "com.hatem.fireflyjars"
GROUP = "Family"
DEFAULT_WHAT = ("Thanks for testing Jar World! Play a few levels, try the map and the new chapters, "
                "and send a screenshot with feedback (take a screenshot in TestFlight) if something looks wrong.")
PRIVATE = ("contact", "phone", "email", "demoAccountName", "demoAccountPassword")


def redact(o):
    # the repo is public, so its Actions logs are too: never print contact details
    if isinstance(o, dict):
        return {k: (("<set>" if v else "<empty>") if any(p in k for p in PRIVATE) else redact(v)) for k, v in o.items()}
    if isinstance(o, list):
        return [redact(x) for x in o]
    return o


def app_id():
    return a.must(a.api("GET", f"/apps?filter[bundleId]={BUNDLE}"), "finding the app")["data"][0]["id"]


def family(app):
    js = a.must(a.api("GET", f"/apps/{app}/betaGroups?limit=50"), "listing groups")
    ext = [g for g in js["data"] if not g["attributes"].get("isInternalGroup")]
    named = [g for g in ext if g["attributes"].get("name") == GROUP]
    if not (named or ext):
        sys.exit("No external TestFlight group found")
    return (named or ext)[0]


def builds(app, limit=8):
    js = a.must(a.api("GET", f"/builds?filter[app]={app}&sort=-uploadedDate&limit={limit}&include=buildBetaDetail"), "listing builds")
    inc = {(i["type"], i["id"]): i["attributes"] for i in js.get("included", [])}
    out = []
    for b in js["data"]:
        bd = b["relationships"]["buildBetaDetail"]["data"]
        out.append((b, inc.get((bd["type"], bd["id"]), {}) if bd else {}))
    return out


def check():
    app = app_id()
    print("app", app)
    js = a.must(a.api("GET", f"/apps/{app}/betaGroups?limit=50"), "listing groups")
    for g in js["data"]:
        at = g["attributes"]
        c, b = a.api("GET", f"/betaGroups/{g['id']}/builds?limit=200")
        nums = sorted((x["attributes"]["version"] for x in b.get("data", [])), key=int)
        c, t = a.api("GET", f"/betaGroups/{g['id']}/betaTesters?limit=200")
        print("GROUP", at.get("name"), "internal" if at.get("isInternalGroup") else "EXTERNAL",
              "| link:", at.get("publicLink"), "on:", at.get("publicLinkEnabled"), "limit:", at.get("publicLinkLimit"),
              "| testers:", len(t.get("data", [])), "| builds:", nums[-8:])
    c, d = a.api("GET", f"/apps/{app}/betaAppReviewDetail")
    print("review detail:", json.dumps(redact(d.get("data", {}).get("attributes", d))))
    c, d = a.api("GET", f"/apps/{app}/betaAppLocalizations")
    print("beta app info:", json.dumps(redact([x["attributes"] for x in d.get("data", [])])))
    c, d = a.api("GET", f"/apps/{app}/appStoreVersions?limit=5")
    for v in d.get("data", []):
        print("APP STORE VERSION", v["attributes"].get("versionString"), v["attributes"].get("appStoreState"), v["attributes"].get("appVersionState"))
    c, d = a.api("GET", f"/apps/{app}/preReleaseVersions?limit=5")
    for v in d.get("data", []):
        print("TESTFLIGHT VERSION", v["attributes"].get("version"))
    for b, d in builds(app):
        at = b["attributes"]
        print("BUILD", at["version"], at["processingState"], "EXPIRED" if at.get("expired") else "",
              "| internal:", d.get("internalBuildState"), "| external:", d.get("externalBuildState"))


def share(number=None):
    app = app_id()
    grp = family(app)
    print("Group:", grp["attributes"]["name"], grp["attributes"].get("publicLink"))

    # "family": the newest build already in the group (put there after a main build),
    # so test builds made from other branches never reach the family
    if number == "family":
        c, d = a.api("GET", f"/betaGroups/{grp['id']}/builds?limit=200")
        nums = sorted((x["attributes"]["version"] for x in d.get("data", [])), key=int)
        if not nums:
            sys.exit("The family group has no builds yet")
        number = nums[-1]
        print("Newest build in the family group:", number)

    # 1. find the build, waiting for Apple to finish processing a fresh upload
    deadline = time.time() + 50 * 60
    while True:
        lst = builds(app, 20)
        pick = [x for x in lst if number is None or x[0]["attributes"]["version"] == str(number)]
        if pick and pick[0][0]["attributes"]["processingState"] == "VALID":
            break
        state = pick[0][0]["attributes"]["processingState"] if pick else "not uploaded yet"
        if time.time() > deadline:
            sys.exit(f"Build {number or 'newest'} is still '{state}' after 50 minutes")
        print(f"Build {number or 'newest'}: {state}; checking again in 60 s", flush=True)
        time.sleep(60)
    b, detail = pick[0]
    bid, num = b["id"], b["attributes"]["version"]
    print("Build", num, "| external state:", detail.get("externalBuildState"))

    # 2. the game has no sign-in, so the reviewer needs no demo account
    c, d = a.api("GET", f"/apps/{app}/betaAppReviewDetail")
    rd = d.get("data", {})
    if rd and rd["attributes"].get("demoAccountRequired"):
        a.must(a.api("PATCH", f"/betaAppReviewDetails/{rd['id']}", {"data": {"type": "betaAppReviewDetails", "id": rd["id"],
               "attributes": {"demoAccountRequired": False}}}), "turning off the demo account")
        print("Demo account: not required")

    # 3. "What to Test" (testers see it in TestFlight; needed for external review)
    what = (os.environ.get("WHAT_TO_TEST") or DEFAULT_WHAT).strip()[:3900]
    c, d = a.api("GET", f"/builds/{bid}/betaBuildLocalizations")
    locs = d.get("data", [])
    if not os.environ.get("WHAT_TO_TEST") and any(l["attributes"].get("whatsNew") for l in locs):
        what = locs[0]["attributes"]["whatsNew"]   # keep the note written when the build was made
        locs = []
        print("What to Test (kept):", what)
    elif locs:
        for loc in locs:
            a.must(a.api("PATCH", f"/betaBuildLocalizations/{loc['id']}", {"data": {"type": "betaBuildLocalizations",
                   "id": loc["id"], "attributes": {"whatsNew": what}}}), "setting What to Test")
    else:
        a.must(a.api("POST", "/betaBuildLocalizations", {"data": {"type": "betaBuildLocalizations",
               "attributes": {"locale": "en-US", "whatsNew": what},
               "relationships": {"build": {"data": {"type": "builds", "id": bid}}}}}), "adding What to Test")
    print("What to Test:", what)

    # 4. put the build in the family group
    a.must(a.api("POST", f"/betaGroups/{grp['id']}/relationships/builds", {"data": [{"type": "builds", "id": bid}]}),
           "adding the build to the family group")
    print("Added build", num, "to", grp["attributes"]["name"])

    # 5. Beta App Review (the first one takes about a day; later builds are usually quick)
    if detail.get("externalBuildState") in ("WAITING_FOR_BETA_REVIEW", "IN_BETA_REVIEW", "BETA_APPROVED", "IN_BETA_TESTING", "BETA_REJECTED"):
        print("Already submitted (or rejected):", detail["externalBuildState"])
    else:
        c, d = a.api("POST", "/betaAppReviewSubmissions", {"data": {"type": "betaAppReviewSubmissions",
                     "relationships": {"build": {"data": {"type": "builds", "id": bid}}}}})
        if c >= 300:
            print(f"::warning::Beta App Review submission refused (HTTP {c}):")
            for e in d.get("errors", [d]):
                print("  ", e.get("title", ""), "-", e.get("detail", e))
        else:
            print("Submitted build", num, "for Beta App Review:", d["data"]["attributes"].get("betaReviewState"))
    time.sleep(5)
    for x, det in builds(app, 20):
        if x["id"] == bid:
            print("Now: build", num, "external state =", det.get("externalBuildState"))


def vtuple(v):
    p = [int(x) for x in v.split(".")[:3]]
    return tuple(p + [0] * (3 - len(p)))


def next_version():
    """Apple closes TestFlight (external) and App Store uploads for a version once it is
    live, so new builds need the next version: one more than the newest live version."""
    try:
        c, d = a.api("GET", f"/apps/{app_id()}/appStoreVersions?limit=50")
        live = [v["attributes"]["versionString"] for v in d.get("data", [])
                if v["attributes"].get("appStoreState") in ("READY_FOR_SALE", "REPLACED_WITH_NEW_VERSION",
                                                            "DEVELOPER_REMOVED_FROM_SALE", "REMOVED_FROM_SALE")]
        if not live:
            return
        top = max(vtuple(v) for v in live)
        print(f"AUTO_VERSION={top[0]}.{top[1]}.{top[2] + 1}")
    except Exception as e:  # never break the build over this
        print("next-version failed:", e, file=sys.stderr)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else "check"
    if cmd == "check":
        check()
    elif cmd == "next-version":
        next_version()
    elif cmd == "share":
        share(sys.argv[2] if len(sys.argv) > 2 and sys.argv[2] else None)
    else:
        sys.exit(__doc__)
