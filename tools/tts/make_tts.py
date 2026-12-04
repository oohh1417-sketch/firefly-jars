# Makes voice lines with OpenAI text-to-speech (run by .github/workflows/tts.yml; key comes from the OPENAI_API_KEY secret)
import json, os, sys, urllib.request
cfg = json.load(open("tools/tts/lines.json"))
os.makedirs("tools/tts/out", exist_ok=True)
key = os.environ["OPENAI_API_KEY"]
runs = cfg.get("runs") or [{"tag": cfg.get("tag", ""), "voices": cfg["voices"], "instructions": cfg["instructions"]}]
for run in runs:
  for v in run["voices"]:
    for k, text in cfg["lines"].items():
        path = f"tools/tts/out/{run['tag']}{v}_{k}.wav"
        if os.path.exists(path):
            continue
        body = json.dumps({"model": "gpt-4o-mini-tts", "voice": v, "input": text, "instructions": run["instructions"], "response_format": "wav"}).encode()
        req = urllib.request.Request("https://api.openai.com/v1/audio/speech", data=body, headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"})
        try:
            with urllib.request.urlopen(req, timeout=120) as r:
                open(path, "wb").write(r.read())
            print("ok", path)
        except urllib.error.HTTPError as e:
            print("FAIL", path, e.code, e.read()[:300]); sys.exit(1)
