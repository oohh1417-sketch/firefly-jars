"""Wire the 2026-12-04 redo jar pieces (chNN_*_r.png) of chapters 11-30 into the game: jar art, lid,
closed-jar picture, cracked, ribbon and the PAINT settings. Items, helpers, shelves, backgrounds stay.
usage: python3 tools/artpipe/wire_r.py ch11 [ch12 ...]   (lid variant: ch15=lid_r2)"""
import sys, os, re, json, subprocess, shutil
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = os.path.dirname(os.path.dirname(HERE))
WORLD = {"ch11": "treetop", "ch12": "jungle", "ch13": "dino", "ch14": "pumpkin", "ch15": "toy", "ch16": "music", "ch17": "knight", "ch18": "wizard",
         "ch19": "alpine", "ch20": "ember", "ch21": "kite", "ch22": "paper", "ch23": "sweets", "ch24": "thunder", "ch25": "whale", "ch26": "night",
         "ch27": "rocket", "ch28": "crater", "ch29": "stars", "ch30": "blackhole"}
RM = os.path.join(ROOT, "game/scripts/regions_more.gd")
OUT = os.path.join(ROOT, "art-gen/out/")
for arg in sys.argv[1:]:
    ch, _, lidv = arg.partition("=")
    w = WORLD[ch]
    if lidv:   # use a retried lid picture as the lid
        shutil.copy(OUT + ch + "_" + lidv + ".png", OUT + ch + "_lid_r.png")
    env = dict(os.environ, SUFFIX="_r")
    if "--noprep" in os.environ.get("WIRE", ""):
        log = subprocess.CompletedProcess([], 0, open("/tmp/claude-0/prep/r_%s.txt" % ch).read(), "")
    else:
      log = subprocess.run([sys.executable, os.path.join(HERE, "prep.py"), ch, w], capture_output=True, text=True, env=env)
    os.makedirs("/tmp/claude-0/prep", exist_ok=True)
    open("/tmp/claude-0/prep/r_%s.txt" % ch, "w").write(log.stdout + log.stderr)
    if log.returncode:
        print(ch, "FAILED", log.stderr[-600:]); continue
    P = json.load(open(os.path.join(ROOT, "art-gen", w + "_paint.json")))
    rb = P.pop("ribbon")
    body = ", ".join('"%s": %s' % (k, json.dumps(v)) for k, v in P.items())
    entry = '\t"%s": {%s,\n\t\t"ribbon": Rect2(%s, %s, %s, %s)},\n' % (w, body, *rb)
    s = open(RM).read()
    s, n = re.subn(r'\t"%s": \{[^\n]*\n\t\t"ribbon"[^\n]*\n' % w, lambda m: entry, s)
    assert n == 1, w
    open(RM, "w").write(s)
    print(ch, w, "ok", [l for l in log.stdout.splitlines() if "iou" in l or "inside" in l])
