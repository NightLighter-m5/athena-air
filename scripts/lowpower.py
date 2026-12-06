# Low-power graphics for World of Warplanes: apply for one launch, restore afterwards.
# Usage: lowpower.py apply <preferences.xml> <backup.json> [Power settings.txt]
#        lowpower.py restore <preferences.xml> <backup.json>
# Graphics levels come from the player's "Power settings.txt" (0 = highest, bigger = lower;
# "keep" = leave as is). Only ever LOWERS a setting: if yours is already lower, it stays.
import json, os, re, sys
# name in Power settings.txt -> (game setting, default, highest allowed number)
SETTINGS = {
    "render_quality": ("BACKBUFER_QUALITY", 1, 2),
    "shadows":        ("SHADOWS_QUALITY",   4, 4),
    "foliage":        ("TREES",             4, 4),
    "clouds":         ("VOLUMETRICCLOUDS",  2, 2),
    "water":          ("WATER_QUALITY",     3, 3),
    "post_effects":   ("POSTFX",            4, 4),
    "particles":      ("PARTICLES_QUALITY", 1, 1),
    "motion_blur":    ("MOTIONBLUR",        3, 3),
    "draw_distance":  ("OBJECT_CLIP",       2, 3),
    "detail_level":   ("OBJECT_LOD",        2, 2),
}
def wanted(path):
    """game setting -> level (missing file or bad value = default; 'keep' = skip)"""
    user = {}
    if path and os.path.exists(path):
        for line in open(path, encoding="utf-8", errors="replace"):
            line = line.split("#", 1)[0]
            if "=" in line:
                k, v = line.split("=", 1)
                user[k.strip().lower()] = v.strip().lower()
    out = {}
    for name, (label, default, top) in SETTINGS.items():
        v = user.get(name)
        if v == "keep":
            continue
        out[label] = min(int(v), top) if v is not None and v.isdigit() else default
    return out
def pat(label):
    return re.compile(r"(<label>\s*" + re.escape(label) + r"\s*</label>\s*<activeOption>\s*)(-?\d+)(\s*</activeOption>)")
def read(p):
    return open(p, "rb").read().decode("latin-1")
def write(p, t):
    open(p + ".tmp", "wb").write(t.encode("latin-1")); os.replace(p + ".tmp", p)
cmd, prefs, backup = sys.argv[1:4]
text = read(prefs)
if cmd == "apply":
    saved = {}
    for label, low in wanted(sys.argv[4] if len(sys.argv) > 4 else None).items():
        m = pat(label).search(text)
        if m and int(m.group(2)) < low:
            saved[label] = int(m.group(2))
            text = pat(label).sub(lambda m: m.group(1) + str(low) + m.group(3), text, count=1)
    json.dump(saved, open(backup, "w"))
    write(prefs, text)
elif cmd == "restore" and os.path.exists(backup):
    for label, value in json.load(open(backup)).items():
        text = pat(label).sub(lambda m: m.group(1) + str(value) + m.group(3), text, count=1)
    write(prefs, text)
    os.remove(backup)
