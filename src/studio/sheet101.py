"""EPISODE=101 python sheet101.py OUT.png 1:0.5 1:1.8 ...   stills of scene101 shots (shot:seconds), side by side in one picture"""
import os,subprocess,sys
from pathlib import Path
R=Path(__file__).resolve().parents[2]; L=Path.home()/"AppData"; PY=L/"Local/Programs/Python/Python313/python.exe"
V=L/"Roaming/VoiceStudio/runtime/project/.venv/Scripts/python.exe"
if len(sys.argv)>2 and sys.argv[1]!="--join":
    out,picks=sys.argv[1],sys.argv[2:]
    r=subprocess.run([PY,"src/studio/play.py","still",*picks],cwd=R,env={**os.environ,"EPISODE":"101","PYTHONUTF8":"1"},capture_output=True,text=True,encoding="utf-8")
    bad=[l for l in (r.stdout+r.stderr).splitlines() if not l.startswith(("STUDIO","Captured","IMAGE","WARN"))]
    print("\n".join(bad)[:1500])
    sys.exit(subprocess.run([V,__file__,"--join",out,*picks]).returncode or r.returncode)
from PIL import Image,ImageDraw,ImageFont
out,picks=sys.argv[2],sys.argv[3:]; W,H=400,711; n=min(6,len(picks)); rows=-(-len(picks)//n)
S=Image.new("RGB",(n*(W+6),rows*(H+6)),"white"); d=ImageDraw.Draw(S); f=ImageFont.truetype("C:/Windows/Fonts/segoeuib.ttf",26)
for i,p in enumerate(picks):
    a,_,t=p.partition(":"); q=R/f"renders/101-shot{int(a):02d}_{t}-1.jpeg"
    if q.exists():
        x,y=(i%n)*(W+6),(i//n)*(H+6); S.paste(Image.open(q).resize((W,H)),(x,y)); d.text((x+8,y+6),p,fill="white",font=f,stroke_width=3,stroke_fill="black")
S.save(out); print(out)
