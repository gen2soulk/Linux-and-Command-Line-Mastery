#!/usr/bin/env python3
"""render_screenshots.py - turn artifacts/sessions/*.txt transcripts into terminal-style PNGs.

Usage (from the repo root):  python3 scripts/render_screenshots.py artifacts/sessions screenshots
Needs Pillow and DejaVu Sans Mono:  sudo apt install python3-pil fonts-dejavu-core
"""
import sys, os, re, socket
HOST = socket.gethostname()   # prompt shows the machine the transcripts came from
from PIL import Image, ImageDraw, ImageFont
src_dir, out_dir = sys.argv[1], sys.argv[2]
os.makedirs(out_dir, exist_ok=True)
F = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf", 15)
FB = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf", 15)
BG, FG, GREEN, BLUE, GREY, RED, BAR = "#1e1f29", "#e6e6e6", "#50fa7b", "#8be9fd", "#7f849c", "#ff6e6e", "#2b2d3a"
LH, PAD, MAXL, MAXC = 21, 18, 38, 112
WCH = MAXC + 20
CW = F.getlength("M")
TITLES = {"01":"Task 1 - File management","02":"Task 2 - Directory navigation","03":"Task 3 - System monitoring",
          "03b":"Task 3 - Users, groups & permissions","04":"Task 4 - Networking basics","05":"Task 5 - Pipes & redirection","06":"Task 6 - Shell scripting"}
def blocks(text):
    out, cur = [], []
    for ln in text.rstrip("\n").split("\n"):
        if ln.startswith("lab$ ") and cur: out.append(cur); cur=[]
        cur.append(ln.replace("\t","    ")[:MAXC+5] if not ln.startswith("lab$ ") else ln)
    if cur: out.append(cur)
    return out
def pages(bl):
    pg, cur = [], []
    for b in bl:
        if cur and len(cur)+len(b) > MAXL: pg.append(cur); cur=[]
        cur += b
    if cur: pg.append(cur)
    return pg
def draw(lines, title, path):
    while lines and not lines[-1].strip(): lines.pop()
    w = PAD*2 + int(F.getlength("M")*(MAXC+20))
    rows = sum(1 + (max(0, len(l) - 5 + 29 - WCH) + WCH - 3) // (WCH - 2) if l.startswith("lab$ ") else 1 for l in lines)
    h = 40 + PAD*2 + LH*rows
    im = Image.new("RGB",(w,h),BG); d = ImageDraw.Draw(im)
    d.rectangle([0,0,w,32], fill=BAR)
    for i,c in enumerate(["#ff5f56","#ffbd2e","#27c93f"]): d.ellipse([14+i*22,10,26+i*22,22], fill=c)
    tw = F.getlength(title); d.text(((w-tw)/2,7), title, font=F, fill="#c0c0c0")
    y = 32+PAD
    for ln in lines:
        x = PAD
        if ln.startswith("lab$ "):
            P1, P2 = f"root@{HOST}", ":/tmp/cli-lab# "
            d.text((x,y),P1,font=FB,fill=GREEN); x+=FB.getlength(P1)
            d.text((x,y),P2,font=FB,fill=BLUE); x+=FB.getlength(P2)
            cmd = ln[5:]; m = re.search(r"\s{2,}#", cmd)
            cut = m.start() if m else len(cmd)
            width = WCH - len(P1) - len(P2)
            for i,ch in enumerate(cmd):
                if x + CW > w - PAD:           # wrap long commands onto an indented line
                    y += LH; x = PAD + CW*2
                d.text((x,y),ch,font=F,fill=GREY if i>=cut else FG); x += CW
        else:
            col = RED if re.search(r"Permission denied|cannot access|Error:|WARNING|Could not resolve|not found", ln) else FG
            d.text((x,y),ln,font=F,fill=col)
        y += LH
    im.save(path)
for f in sorted(os.listdir(src_dir)):
    key = f.split("-")[0]; name = f[:-4]
    pg = pages(blocks(open(os.path.join(src_dir,f)).read()))
    for i,p in enumerate(pg,1):
        suffix = f"-{i}" if len(pg)>1 else ""
        t = TITLES.get(key,name) + (f" ({i}/{len(pg)})" if len(pg)>1 else "")
        draw(p, t, os.path.join(out_dir, f"{name}{suffix}.png"))
        print(name+suffix)
