#!/usr/bin/env python3
"""TestFlight family link: show (check) the state of beta groups, builds and Beta App Review.
Usage: asc_testflight.py check
"""
import sys, json
sys.path.insert(0, "tools")
import asc_signing as a

PRIVATE = ("contact", "phone", "email", "demoAccount", "Name")

def redact(o):
    # the repo is public, so its Actions logs are too: never print contact details
    if isinstance(o, dict):
        return {k: (("<set>" if v else "<empty>") if any(p in k for p in PRIVATE) else redact(v)) for k, v in o.items()}
    if isinstance(o, list):
        return [redact(x) for x in o]
    return o

def show(label, res):
    code, js = res
    print(f"\n== {label} (HTTP {code})")
    print(json.dumps(redact(js), indent=1)[:4000])
    return js

js = a.must(a.api("GET", "/apps?filter[bundleId]=com.hatem.fireflyjars"), "finding the app")
app = js["data"][0]["id"]
print("app", app)
groups = show("beta groups", a.api("GET", f"/apps/{app}/betaGroups?limit=20"))
for g in groups.get("data", []):
    at = g["attributes"]
    print("GROUP", g["id"], at.get("name"), "internal" if at.get("isInternalGroup") else "EXTERNAL",
          "link:", at.get("publicLink"), "linkOn:", at.get("publicLinkEnabled"), "limit:", at.get("publicLinkLimit"),
          "feedback:", at.get("feedbackEnabled"), "allBuilds:", at.get("hasAccessToAllBuilds"))
    c, b = a.api("GET", f"/betaGroups/{g['id']}/builds?limit=10&sort=-version" if False else f"/betaGroups/{g['id']}/builds?limit=50")
    print("   builds in group:", sorted([x["attributes"]["version"] for x in b.get("data", [])], key=int)[-10:], c)
    c, t = a.api("GET", f"/betaGroups/{g['id']}/betaTesters?limit=50")
    print("   testers:", len(t.get("data", [])), c)
show("beta app localizations", a.api("GET", f"/apps/{app}/betaAppLocalizations"))
show("beta app review detail", a.api("GET", f"/apps/{app}/betaAppReviewDetail"))
show("beta license", a.api("GET", f"/apps/{app}/betaLicenseAgreement"))
bl = a.must(a.api("GET", f"/builds?filter[app]={app}&sort=-uploadedDate&limit=6&include=buildBetaDetail"), "builds")
inc = {(i["type"], i["id"]): i["attributes"] for i in bl.get("included", [])}
for b in bl["data"]:
    bd = b["relationships"]["buildBetaDetail"]["data"]
    d = inc.get((bd["type"], bd["id"]), {}) if bd else {}
    print("BUILD", b["attributes"]["version"], b["attributes"]["processingState"], "expired" if b["attributes"].get("expired") else "",
          "int:", d.get("internalBuildState"), "ext:", d.get("externalBuildState"), "encr:", b["attributes"].get("usesNonExemptEncryption"))
c, s = a.api("GET", f"/betaAppReviewSubmissions?filter[build]={bl['data'][0]['id']}")
print("latest build beta review submission", c, json.dumps(s)[:800])
c, s = a.api("GET", f"/betaAppReviewSubmissions?filter[build]={','.join(b['id'] for b in bl['data'])}")
print("beta review submissions", c, json.dumps([(x["attributes"]) for x in s.get("data", [])]) if c == 200 else s)
c, s = a.api("GET", f"/builds/{bl['data'][0]['id']}/betaBuildLocalizations")
print("what-to-test latest", c, json.dumps(s)[:600])
