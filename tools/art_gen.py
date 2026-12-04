#!/usr/bin/env python3
"""Generate painted chapter art with the OpenAI image API (run from GitHub Actions).

Reads art-gen/job.json, writes PNGs + log.json to art-gen/out/.
The API key comes from the OPENAI_API_KEY env var and is never printed.

job.json:
{
  "model": ["gpt-image-2.5-sunburst", "gpt-image-2", ...],   # first one the account has
  "budget_usd": 1.5,                                          # stop before going over
  "price": {"text_in": 5, "image_in": 10, "image_out": 40},   # USD per 1M tokens (estimate)
  "list_models": true,
  "steps": [
    {"id": "ch11_closed", "op": "edit" | "generate", "prompt": "...",
     "images": ["art-gen/refs/style_jars.png", "@ch11_open"],  # @id = output of an earlier step
     "size": "1024x1536", "quality": "high", "background": "transparent"}
  ]
}
"""
import base64, json, os, sys, time
import requests

API = "https://api.openai.com/v1"
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art-gen", "out")
KEY = os.environ.get("OPENAI_API_KEY", "")
H = {"Authorization": "Bearer " + KEY}


def log(*a):
    print(*a, flush=True)


def scrub(text):
    return text.replace(KEY, "***") if KEY else text


def list_models():
    r = requests.get(API + "/models", headers=H, timeout=60)
    if r.status_code != 200:
        log("models list failed", r.status_code, scrub(r.text[:300]))
        return []
    ids = sorted(m["id"] for m in r.json().get("data", []))
    return ids


def call(step, model, inputs):
    data = {"model": model, "prompt": step["prompt"], "n": 1,
            "size": step.get("size", "1024x1024"), "quality": step.get("quality", "medium"),
            "background": step.get("background", "transparent"), "output_format": "png"}
    if step.get("input_fidelity"):
        data["input_fidelity"] = step["input_fidelity"]
    if step.get("moderation"):
        data["moderation"] = step["moderation"]
    for attempt in range(6):
        try:
            if step.get("op", "generate") == "edit":
                files = [("image[]", (os.path.basename(p), open(p, "rb"), "image/png")) for p in inputs]
                if step.get("mask"):
                    mp = os.path.join(ROOT, step["mask"])
                    files.append(("mask", (os.path.basename(mp), open(mp, "rb"), "image/png")))
                r = requests.post(API + "/images/edits", headers=H, data=data, files=files, timeout=600)
            else:
                r = requests.post(API + "/images/generations", headers=H, json=data, timeout=600)
        except requests.RequestException as e:
            log("  network error, retry", type(e).__name__)
            time.sleep(10 * (attempt + 1))
            continue
        if r.status_code == 200:
            return r.json(), data
        msg = scrub(r.text[:600])
        log("  HTTP", r.status_code, msg)
        if r.status_code == 400:
            dropped = False
            for p in ("input_fidelity", "moderation", "output_format", "background", "quality"):
                if p in data and p in msg:
                    log("  dropping unsupported param", p)
                    data.pop(p)
                    dropped = True
                    break
            if dropped:
                continue
            return None, data
        if r.status_code in (429, 500, 502, 503, 504):
            if "insufficient_quota" in msg or "billing" in msg:
                return None, data
            time.sleep(20 * (attempt + 1))
            continue
        return None, data
    return None, data


def cost_of(usage, price):
    if not usage:
        return 0.0
    det = usage.get("input_tokens_details") or {}
    t_in = det.get("text_tokens", 0)
    i_in = det.get("image_tokens", 0)
    if not det:
        t_in = usage.get("input_tokens", 0)
    out = usage.get("output_tokens", 0)
    return (t_in * price["text_in"] + i_in * price["image_in"] + out * price["image_out"]) / 1e6


def main():
    if not KEY:
        sys.exit("OPENAI_API_KEY is missing")
    jobp = os.environ.get("JOB") or os.path.join("art-gen", "job.json")
    if not os.path.exists(os.path.join(ROOT, jobp)):
        log("no job file", jobp)
        return
    job = json.load(open(os.path.join(ROOT, jobp)))
    os.makedirs(OUT, exist_ok=True)
    report = {"steps": [], "spent_usd_est": 0.0}
    tag = os.path.splitext(os.path.basename(jobp))[0]
    logp = os.path.join(OUT, "log.json" if tag == "job" else "log_" + tag + ".json")
    total_before = json.load(open(logp)).get("all_runs_usd_est", 0.0) if os.path.exists(logp) else 0.0
    models = list_models()
    image_models = [m for m in models if "image" in m or "dall" in m]
    report["image_models"] = image_models
    log("image models on this key:", ", ".join(image_models) or "(none listed)")
    wanted = job.get("model", ["gpt-image-1"])
    if isinstance(wanted, str):
        wanted = [wanted]
    model = next((m for m in wanted if m in models), wanted[0])
    report["model"] = model
    log("using model:", model)
    price = job.get("price", {"text_in": 5, "image_in": 10, "image_out": 40})
    budget = float(job.get("budget_usd", 1.0))
    done = {}
    for step in job.get("steps", []):
        sid = step["id"]
        est_next = step.get("est_usd", 0.3)
        if report["spent_usd_est"] + est_next > budget:
            log(f"skip {sid}: budget ({report['spent_usd_est']:.3f} spent of {budget})")
            report["steps"].append({"id": sid, "status": "skipped_budget"})
            continue
        if os.path.exists(os.path.join(OUT, sid + ".png")) and not step.get("force"):
            log(f"skip {sid}: already made")
            done[sid] = os.path.join(OUT, sid + ".png")
            continue
        inputs = []
        missing = False
        for p in step.get("images", []):
            if p.startswith("@"):
                q = done.get(p[1:]) or os.path.join(OUT, p[1:] + ".png")
                if not os.path.exists(q):
                    missing = True
                inputs.append(q)
            else:
                inputs.append(os.path.join(ROOT, p))
        if missing:
            log(f"skip {sid}: an input image is missing")
            report["steps"].append({"id": sid, "status": "skipped_missing_input"})
            continue
        log(f"step {sid} ({step.get('op','generate')}, {step.get('size')}, {step.get('quality')})")
        t0 = time.time()
        res, sent = call(step, step.get("model", model), inputs)
        entry = {"id": sid, "params": {k: v for k, v in sent.items() if k != "prompt"}}
        if not res:
            entry["status"] = "failed"
            report["steps"].append(entry)
            if job.get("stop_on_fail"):
                break
            continue
        usage = res.get("usage")
        c = cost_of(usage, price)
        report["spent_usd_est"] += c
        path = os.path.join(OUT, sid + ".png")
        with open(path, "wb") as f:
            f.write(base64.b64decode(res["data"][0]["b64_json"]))
        done[sid] = path
        entry.update(status="ok", usage=usage, cost_usd_est=round(c, 4), seconds=round(time.time() - t0, 1))
        report["steps"].append(entry)
        log(f"  ok, est ${c:.3f}, total ${report['spent_usd_est']:.3f}, usage {json.dumps(usage)}")
    report["all_runs_usd_est"] = round(total_before + report["spent_usd_est"], 4)
    json.dump(report, open(logp, "w"), indent=1)
    log(f"DONE est spend ${report['spent_usd_est']:.3f}")


if __name__ == "__main__":
    main()
