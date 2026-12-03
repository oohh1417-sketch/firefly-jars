#!/usr/bin/env python3
"""Get an App Store version ready and send it for review, without clicking through App Store Connect.

Usage (run by .github/workflows/app-store.yml):
  asc_release.py status     read-only: versions, the build, What's New, screenshot counts
  asc_release.py prepare    create the version if needed, pick the build, set What's New and
                            promotional text, replace the iPhone screenshots
  asc_release.py submit     send the prepared version to App Review
Env: ASC_KEY_ID, ASC_ISSUER_ID, ASC_KEY_FILE
"""
import hashlib, json, os, sys, time, urllib.request
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import asc_signing as a

BUNDLE = "com.hatem.fireflyjars"
VERSION = "1.1.0"
BUILD = "235"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHOTS = os.path.join(ROOT, "app-store", "screenshots-1.1.0")
# display type -> file name part (6.9" pictures go in the 6.7" slot, which takes 1320x2868)
SETS = {"APP_IPHONE_67": "6.9in-1320x2868", "APP_IPHONE_65": "6.5in-1242x2688"}
WHATS_NEW = {
    "en": ("Jar World 1.1.0 is here!\n\n"
           "- 10 hand-painted worlds, from Bubble Reef to Balloon Carnival, each with its own jars, helpers and moving scenery\n"
           "- Earn up to 3 stars on every level\n"
           "- A new painted map, home screen and buttons\n"
           "- The daily puzzle visits a different world each day\n"
           "- Arabic layout fixes\n\n"
           "More chapters are on the way!"),
    "ar": ("وصل عالم الجرار 1.1.0!\n\n"
           "- ١٠ عوالم مرسومة باليد، من شعاب الفقاعات إلى كرنفال البالونات، لكل عالم جِراره ومساعدوه ومناظره المتحركة\n"
           "- اجمع حتى ٣ نجوم في كل مرحلة\n"
           "- خريطة وشاشة رئيسية وأزرار مرسومة جديدة\n"
           "- لغز اليوم يزور عالمًا مختلفًا كل يوم\n"
           "- تحسينات لواجهة العربية\n\n"
           "فصول جديدة في الطريق!"),
}
PROMO = {"en": "Now with 10 hand-painted worlds to explore, and 3 stars to win on every level!",
         "ar": "الآن مع ١٠ عوالم مرسومة باليد، واجمع ٣ نجوم في كل مرحلة!"}


def must(res, what):
    return a.must(res, what)


def app_id():
    return must(a.api("GET", f"/apps?filter[bundleId]={BUNDLE}"), "finding the app")["data"][0]["id"]


def versions(app):
    return must(a.api("GET", f"/apps/{app}/appStoreVersions?filter[platform]=IOS&limit=10"), "listing versions")["data"]


def our_version(app, create=False):
    for v in versions(app):
        if v["attributes"]["versionString"] == VERSION:
            return v
    if not create:
        return None
    body = {"data": {"type": "appStoreVersions",
                     "attributes": {"platform": "IOS", "versionString": VERSION, "releaseType": "AFTER_APPROVAL"},
                     "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}
    v = must(a.api("POST", "/appStoreVersions", body), "creating version " + VERSION)["data"]
    print("created version", VERSION)
    return v


def find_build(app):
    js = must(a.api("GET", f"/builds?filter[app]={app}&filter[version]={BUILD}&filter[preReleaseVersion.version]={VERSION}&limit=5"), "finding the build")
    if not js["data"]:
        sys.exit(f"Build {BUILD} ({VERSION}) not found")
    b = js["data"][0]
    print("build", BUILD, "state:", b["attributes"].get("processingState"))
    return b


def localizations(vid):
    return must(a.api("GET", f"/appStoreVersions/{vid}/appStoreVersionLocalizations?limit=50"), "listing localizations")["data"]


def shot_sets(loc_id):
    return must(a.api("GET", f"/appStoreVersionLocalizations/{loc_id}/appScreenshotSets?limit=50"), "listing screenshot sets")["data"]


def status():
    app = app_id()
    for v in versions(app):
        at = v["attributes"]
        print("VERSION", at["versionString"], at.get("appStoreState"), at.get("appVersionState"), at.get("releaseType"))
    v = our_version(app)
    if not v:
        print("version", VERSION, "not created yet")
        return
    c, b = a.api("GET", f"/appStoreVersions/{v['id']}/build")
    print("chosen build:", (b.get("data") or {}).get("attributes", {}).get("version"))
    for loc in localizations(v["id"]):
        at = loc["attributes"]
        print("LOCALE", at["locale"], "| whatsNew:", repr((at.get("whatsNew") or "")[:60]), "| promo:", repr((at.get("promotionalText") or "")[:40]))
        for s in shot_sets(loc["id"]):
            c, js = a.api("GET", f"/appScreenshotSets/{s['id']}/appScreenshots?limit=20")
            states = [x["attributes"].get("assetDeliveryState", {}).get("state") for x in js.get("data", [])]
            print("   ", s["attributes"]["screenshotDisplayType"], len(states), "shots", states)


def upload_shot(set_id, path):
    data = open(path, "rb").read()
    body = {"data": {"type": "appScreenshots", "attributes": {"fileName": os.path.basename(path), "fileSize": len(data)},
                     "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": set_id}}}}}
    shot = must(a.api("POST", "/appScreenshots", body), "reserving " + os.path.basename(path))["data"]
    for op in shot["attributes"]["uploadOperations"]:
        chunk = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=chunk, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op.get("requestHeaders", [])})
        with urllib.request.urlopen(req, timeout=120) as r:
            r.read()
    must(a.api("PATCH", f"/appScreenshots/{shot['id']}", {"data": {"type": "appScreenshots", "id": shot["id"],
         "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}}), "finishing " + os.path.basename(path))
    return shot["id"]


def replace_shots(loc_id, lang):
    have = {s["attributes"]["screenshotDisplayType"]: s["id"] for s in shot_sets(loc_id)}
    # older iPhone sizes (e.g. the 6.1"/6.3" set) still hold the old pictures; without them Apple
    # shrinks the new 6.9" ones for those phones
    for dtype, sid in list(have.items()):
        if dtype.startswith("APP_IPHONE_") and dtype not in SETS:
            must(a.api("DELETE", f"/appScreenshotSets/{sid}"), "removing old set " + dtype)
            print("  ", dtype, "old set removed")
            del have[dtype]
    for dtype, part in SETS.items():
        files = [os.path.join(SHOTS, f"{lang}-{part}-{i}.jpg") for i in range(1, 9)]
        files = [f for f in files if os.path.exists(f)]
        if not files:
            continue
        sid = have.get(dtype)
        if not sid:
            body = {"data": {"type": "appScreenshotSets", "attributes": {"screenshotDisplayType": dtype},
                             "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc_id}}}}}
            sid = must(a.api("POST", "/appScreenshotSets", body), "making set " + dtype)["data"]["id"]
        old = must(a.api("GET", f"/appScreenshotSets/{sid}/appScreenshots?limit=20"), "listing old shots")["data"]
        for o in old:
            a.api("DELETE", f"/appScreenshots/{o['id']}")
        ids = [upload_shot(sid, f) for f in files]
        must(a.api("PATCH", f"/appScreenshotSets/{sid}/relationships/appScreenshots",
                   {"data": [{"type": "appScreenshots", "id": i} for i in ids]}), "ordering " + dtype)
        print("  ", dtype, "replaced", len(old), "old with", len(ids), "new")


def prepare():
    app = app_id()
    v = our_version(app, create=True)
    vid = v["id"]
    b = find_build(app)
    must(a.api("PATCH", f"/appStoreVersions/{vid}/relationships/build", {"data": {"type": "builds", "id": b["id"]}}), "choosing the build")
    print("build", BUILD, "chosen")
    for loc in localizations(vid):
        locale = loc["attributes"]["locale"]
        lang = locale.split("-")[0]
        if lang not in WHATS_NEW:
            print("skipping locale", locale)
            continue
        must(a.api("PATCH", f"/appStoreVersionLocalizations/{loc['id']}", {"data": {"type": "appStoreVersionLocalizations", "id": loc["id"],
             "attributes": {"whatsNew": WHATS_NEW[lang], "promotionalText": PROMO[lang]}}}), "What's New for " + locale)
        print("LOCALE", locale, "What's New + promo set")
        replace_shots(loc["id"], lang)
    print("Waiting for Apple to process the screenshots...")
    time.sleep(60)
    status()


def submit():
    app = app_id()
    v = our_version(app)
    if not v:
        sys.exit("Run prepare first")
    sub = must(a.api("POST", "/reviewSubmissions", {"data": {"type": "reviewSubmissions", "attributes": {"platform": "IOS"},
               "relationships": {"app": {"data": {"type": "apps", "id": app}}}}}), "starting a review submission")["data"]
    must(a.api("POST", "/reviewSubmissionItems", {"data": {"type": "reviewSubmissionItems",
         "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sub["id"]}},
                           "appStoreVersion": {"data": {"type": "appStoreVersions", "id": v["id"]}}}}}), "adding the version")
    res = must(a.api("PATCH", f"/reviewSubmissions/{sub['id']}", {"data": {"type": "reviewSubmissions", "id": sub["id"],
               "attributes": {"submitted": True}}}), "submitting")["data"]
    print("SUBMITTED:", res["attributes"].get("state"))
    status()


if __name__ == "__main__":
    {"status": status, "prepare": prepare, "submit": submit}[sys.argv[1] if len(sys.argv) > 1 else "status"]()
