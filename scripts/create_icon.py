"""Original app icon; deterministic, high-resolution, opaque PNG."""
from PIL import Image, ImageDraw
from pathlib import Path
import json, math, random
size=1024
S=size*2
im=Image.new("RGB",(S,S))
px=im.load()
for y in range(S):
    for x in range(S):
        r=math.hypot((x-S*.47)/S,(y-S*.36)/S)
        t=max(0,1-r*1.55)
        px[x,y]=(int(40+58*t),int(15+29*t),int(28+27*t))
d=ImageDraw.Draw(im)
def scale(p): return tuple(int(v*2) for v in p)
def ellipse(box,fill=None,outline=None,width=1):d.ellipse(scale(box),fill=fill,outline=outline,width=width*2)
def line(points,fill,width):d.line([scale(p) for p in points],fill=fill,width=width*2,joint="curve")
def rect(box, radius, fill):d.rounded_rectangle(scale(box),radius=radius*2,fill=fill)
gold=(234,199,123); paler=(255,225,159); matte=(172,119,73)
# Ring and delicate radial rays suggest the light of the Spirit.
ellipse((134,134,890,890),outline=(125,74,61),width=2)
ellipse((170,170,854,854),outline=matte,width=3)
for i in range(24):
    a=i*math.tau/24
    lo=358 if i%3==0 else 371
    hi=405 if i%3==0 else 391
    line([(512+lo*math.cos(a),512+lo*math.sin(a)),(512+hi*math.cos(a),512+hi*math.sin(a))],(172,119,73),2)
# Stylized gold cross
rect((484,251,540,759),25,(28,13,24))
rect((300,407,724,469),24,(28,13,24))
rect((481,235,537,744),24,gold)
rect((299,394,719,450),24,gold)
rect((495,245,510,388),7,paler)
rect((311,407,475,420),7,paler)
rect((542,407,705,420),7,paler)
# A small detached flame above the rounded cross, drawn with sampled cubic Bézier curves.
def curve(p0,p1,p2,p3):
    return [((1-t)**3*p0[0]+3*(1-t)**2*t*p1[0]+3*(1-t)*t*t*p2[0]+t**3*p3[0],
             (1-t)**3*p0[1]+3*(1-t)**2*t*p1[1]+3*(1-t)*t*t*p2[1]+t**3*p3[1])
            for t in [i/30 for i in range(31)]]
# A subtle flame is drawn inside the halo above the cross.
flame=curve((512,174),(520,185),(536,202),(528,215))+curve((528,215),(521,228),(500,228),(494,215))+curve((494,215),(486,200),(507,188),(512,174))
d.polygon([scale(p) for p in flame],fill=paler)
# Thin gold underline under the cross to ground the seal.
line([(446,787),(578,787)],matte,3)
out=Path(__file__).resolve().parents[1]/"Sealed"/"Assets.xcassets"
(out/"AppIcon.appiconset").mkdir(parents=True,exist_ok=True)
im.resize((size,size),Image.Resampling.LANCZOS).save(out/"AppIcon.appiconset"/"AppIcon.png")
(out/"Contents.json").write_text(json.dumps({"info":{"author":"xcode","version":1}},indent=2)+"\n")
(out/"AppIcon.appiconset"/"Contents.json").write_text(json.dumps({"images":[{"filename":"AppIcon.png","idiom":"universal","platform":"ios","size":"1024x1024"}],"info":{"author":"xcode","version":1}},indent=2)+"\n")
print("App icon generated.")
