from pathlib import Path
import json,math
mesh=[]
def capture(poly):
 pts=[[round(p[1]+23224.295,2),round(p[2]-51247.565,2),round(p[3]-31.006,2)] for p in poly.values()]
 assert all(math.isfinite(n) for point in pts for n in point)
 mesh.append([int(poly[1][4]*16),*pts])
code=Path('test13.py').read_text().split('for lat,lon in')[0]
code=code.replace('l.compile(code.encode())','''l.globals().capture=capture
code=code.replace("   -- Long axis", "   m={polygon=function(k,v)capture(v)end}\\n   -- Long axis").replace(" local root=SOLID.frame(-23224", " m={polygon=function(k,v)capture(v)end}\\n local root=SOLID.frame(-23224")
l.compile(code.encode())''')
exec(code)
stats=run('3e4c',22.54508,88.34264)
assert [stats[k] for k in (b'vmTree',b'vmHedge',b'vmLamp',b'vmQueen',b'vmCurzon')]==[51,60,34,1,1]
print(len(mesh))
Path('Victoria13.html').write_text(Path('viewer13.template').read_text(encoding='utf8').replace('/*mesh*/',json.dumps(mesh,separators=(',',':'))),encoding='utf8')
