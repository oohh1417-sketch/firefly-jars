"""Cut chapters 15-30 from art-gen/out into game/art and write their settings into the game scripts.
usage: python3 tools/artpipe/wire.py ch15 [ch16 ...]   (optional cut row: ch15:1200)"""
import sys, os, re, json, subprocess
import numpy as np
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from jobgen import C
WORLD = {"ch15": "toy", "ch16": "music", "ch17": "knight", "ch18": "wizard", "ch19": "alpine", "ch20": "ember", "ch21": "kite", "ch22": "paper",
         "ch23": "sweets", "ch24": "thunder", "ch25": "whale", "ch26": "night", "ch27": "rocket", "ch28": "crater", "ch29": "stars", "ch30": "blackhole"}
RM = os.path.join(ROOT, "game/scripts/regions_more.gd")
RP = os.path.join(ROOT, "game/scripts/regions_paint.gd")
NOPREP = "--noprep" in sys.argv
for arg in [a for a in sys.argv[1:] if not a.startswith("--")]:
    ch, *cut = arg.split(":")
    w = WORLD[ch]
    spec = next(c for c in C if c["id"] == ch)
    parts = ",".join(p.split(":")[0] for p in spec["names"].split(","))
    if NOPREP:
        log = log2 = subprocess.CompletedProcess([], 0, "", "")
    else:
      log = subprocess.run([sys.executable, os.path.join(HERE, "prep.py"), ch, w] + cut, capture_output=True, text=True)
      log2 = subprocess.run([sys.executable, os.path.join(HERE, "prep2.py"), ch, w, parts], capture_output=True, text=True)
    if not NOPREP: open("/tmp/claude-0/prep/l_%s.txt" % ch, "w").write(log.stdout + log.stderr + log2.stdout + log2.stderr)
    if log.returncode or log2.returncode:
        print(ch, "FAILED", (log.stderr + log2.stderr)[-600:])
        continue
    P = json.load(open(os.path.join(ROOT, "art-gen", w + "_paint.json")))
    rb = P.pop("ribbon")
    body = ", ".join('"%s": %s' % (k, json.dumps(v)) for k, v in P.items())
    entry = '\t"%s": {%s,\n\t\t"ribbon": Rect2(%s, %s, %s, %s)},\n' % (w, body, *rb)
    s = open(RM).read()
    s = re.sub(r'\t"%s": \{[^\n]*\n\t\t"ribbon"[^\n]*\n' % w, "", s)
    k = s.index("}\nstatic func paint()")
    s = s[:k] + entry + s[k:]
    open(RM, "w").write(s)
    a = np.array(Image.open(os.path.join(ROOT, "game/art", w, "shelf.png")))[:, :, 3] > 128
    rows = np.where(a[:, 440:660].mean(1) > 0.6)[0]
    top = int(rows.min() + 0.13 * (rows.max() - rows.min())) if len(rows) else 40
    s = open(RP).read()
    s = re.sub(r'"%s": \{"top": \d+, "end": (\d+)\}' % w, lambda m: '"%s": {"top": %d, "end": %s}' % (w, top, m.group(1)), s)
    open(RP, "w").write(s)
    print(ch, w, "ok", "shelf top", top, "floor", P.get("floor"), "pad", P.get("pad"))
