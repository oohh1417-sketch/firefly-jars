"""Redo the jar pieces of chapters 11-30 Hatem's way (2026-12-04): per chapter the CLOSED jar first,
then the open jar, the lid alone, the cracked jar and the white-ribbon jar, all edits in one chain from
that closed jar on the same canvas. Outputs chNN_<piece>_r.png. Backgrounds, items, helpers stay."""
import json, glob, os, subprocess
ROOT = '/home/user/firefly-jars/'
PIECES = ('closed', 'open', 'lid', 'cracked', 'ribbon')
SRC = {'open': 'closed', 'lid': 'closed', 'cracked': 'open', 'ribbon': 'open'}
LOCK = ("\n\nVery important: do NOT move, resize, stretch or redraw the jar. The jar, its base and its decorations "
        "stay pixel for pixel in exactly the same place and size on the same canvas as in the attached image.")
LIDLOCK = ("\n\nVery important: the lid keeps EXACTLY its size, shape and position from the attached image. "
           "Do NOT make it bigger, do NOT move it, do NOT redraw it. Just erase everything that is not the lid.")

def old_steps():
    """ch11-14 prompts from the job files they were made with; ch15-30 from jobgen."""
    got = {}
    for c in ['a310e0f', '50d5e02', '41c680e', 'b826b31', '6aa615d']:   # oldest first: later versions win
        j = json.loads(subprocess.check_output(['git', '-C', ROOT, 'show', c + ':art-gen/job.json']))
        for s in j['steps']:
            got[s['id']] = s
    import sys; sys.path.insert(0, ROOT + 'tools/artpipe')
    import jobgen
    for c in jobgen.C:
        for s in jobgen.chapter(c):
            got[s['id']] = s
    return got

def chapter_steps(n, got):
    out = []
    for k in PIECES:
        s = dict(got['ch%d_%s' % (n, k)])
        s['id'] = 'ch%d_%s_r' % (n, k)
        if k != 'closed':
            s['images'] = ['@ch%d_%s_r' % (n, SRC[k])]
            s['input_fidelity'] = 'high'
            s['prompt'] = s['prompt'] + (LIDLOCK if k == 'lid' else LOCK)
        s['size'] = '1024x1536'; s['quality'] = 'high'
        s['est_usd'] = 0.09
        s.pop('force', None)
        out.append(s)
    return out

if __name__ == '__main__':
    got = old_steps()
    chs = list(range(11, 31))
    groups = [chs[0:3], chs[3:6], chs[6:9], chs[9:12], chs[12:14], chs[14:16], chs[16:18], chs[18:20]]
    for k, g in enumerate(groups):
        steps = [s for n in g for s in chapter_steps(n, got)]
        json.dump({"model": ["gpt-image-2.5-sunburst"], "budget_usd": 3.0, "price": {"text_in": 5, "image_in": 10, "image_out": 40}, "steps": steps},
                  open(ROOT + 'art-gen/job_%d.json' % (k + 1), 'w'), indent=1)
        print('job_%d' % (k + 1), g, len(steps))
