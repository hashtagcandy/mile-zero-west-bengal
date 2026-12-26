import math, json,collections,sys
from shapely import LineString,Point,STRtree,box,distance
from check_base import l,table,d
frame=l.execute(open('inspect/coordinates.lua','rb').read()).frame(table(d['frame']))
roads={};bounds=set(); stops={}
for pack in ['3e4c','e233']:
 for raw in open('map11-'+pack+'.txt',encoding='utf8'):
  f=raw.rstrip().split('|')
  if f[0]=='s':stops[tuple(map(float,f[-2:]))]=f[2]
  if f[0]=='b':bounds.add(tuple(map(float,f[-4:])))
  if f[0]!='r' or (pack,f[1]) in roads:continue
  pts=list(map(float,f[8:]))
  p=list(zip(pts[::2],pts[1::2]))
  if len(p)<2:continue
  roads[pack,f[1]]=(p,float(f[2]),f[3],f[4]=='yes',f[5],f[6])
print('roads, stops, obstacles',len(roads),len(stops),len(bounds),flush=True)
import numpy as np
bs=np.array(sorted(bounds));del bounds
bt=STRtree(box(*bs.T))
rows=list(roads.values());del roads
lines=[LineString(r[0]) for r in rows]
rt=STRtree(lines)
half=np.array([r[1]*.5 for r in rows])
def clear(seg,pad):
 if len(bt.query(seg,predicate='dwithin',distance=pad)):return False
 ids=rt.query(seg,predicate='dwithin',distance=19)
 return not np.any(distance(rt.geometries.take(ids),seg)<half[ids]+pad)
def unit(p,q):
 a,b=q[0]-p[0],q[1]-p[1];v=math.hypot(a,b)
 return (a/v,b/v) if v>.01 else (0,0)
def xy(p):return (p.x,p.y)
def offset(p,v,x,y):return (p[0]+x*v[0]-y*v[1],p[1]+x*v[1]+y*v[0])
def dot(a,b):return a[0]*b[0]+a[1]*b[1]
def key(p):return tuple(round(x,1) for x in p)
links=collections.defaultdict(list);allowed=[]
for i,(p,w,k,one,flag,name) in enumerate(rows):
 if flag not in ('','0','no') or k not in ('primary','secondary','tertiary','trunk','residential','unclassified') or lines[i].length<.5:continue
 if w>=6:allowed.append(i)
 if w<6.8 or k in ('residential','unclassified'):continue
 links[key(p[0])].append((i,1));links[key(p[-1])].append((i,-1))
def extend(i,sign,need):
 out=rows[i][0][::sign];seen={i};one=rows[i][3]
 while LineString(out).length<need:
  seg=LineString(out);v=unit(xy(seg.interpolate(max(0,seg.length-5))),out[-1])
  options=[]
  for j,s in links[key(out[-1])]:
   if j in seen or rows[j][3]!=one or (one and sign!=s) or abs(half[i]-half[j])>1.1:continue
   p=rows[j][0][::s];n=unit(p[0],xy(lines[j].interpolate(min(6,lines[j].length) if s==1 else max(0,lines[j].length-6))))
   if dot(n,v)>.87:options.append((dot(n,v),j,p))
  if not options: return None
  _,j,p=max(options);seen.add(j);out=out+p[1:]
 return out
def route(i,along):
 p,w,k,one,flag,name=rows[i]
 if not links.get(key(p[0])):return
 a=extend(i,-1,lines[i].length-along+78);b=extend(i,1,along+108)
 if not a or not b:return
 seg=LineString(a[::-1]+b[len(p):]);mid=LineString(a).length-lines[i].length+along
 def at(d):return xy(seg.interpolate(mid+d))
 way=[];turn=None
 for j in range(-72,105,4):
  v=unit(at(j-2),at(j+2))
  if turn and dot(v,turn)<.983:return
  turn=v
  way.append(offset(at(j),v,0,-w/2+1.9 if one else w/2-1.8))
 bus=LineString(way)
 if not bus.is_simple or len(bt.query(bus,predicate='dwithin',distance=1.65)):return
 v=unit(way[17],way[19]);o=way[18]
 # verify both sides of the lane against the source centreline
 if any(seg.distance(Point(q))>w/2-1.55 for q in way):return
 return way,v
def acceptable(p):
 x,y=p
 return ((x+20700)/10800)**2+((y-54200)/14500)**2<1.07 and math.dist(p,(-20294,45815))>220
def crowd(p,v,hw):
 for width in (18,12,8):
  for side in (1,-1):
   for extra in (1.6,2.6,3.8):
    a,b=[offset(p,v,k*width*.5,side*(hw+extra)) for k in (-1,1)]
    if clear(LineString([a,b]),.64):return (*a,*b)
walks=[];buses=[];wc=set();bc=set()
def rounded(p):return [round(x,2) for x in p]
def place(i,along,stop=None):
 p,w,k,one,flag,name=rows[i]
 seg=lines[i];o=xy(seg.interpolate(along))
 if not acceptable(o):return
 v=unit(xy(seg.interpolate(max(0,along-3))),xy(seg.interpolate(along+3)))
 x,y=o;wk=(int(x//85),int(y//85))
 if wk not in wc:
  pair=crowd(o,v,w/2)
  if pair:walks.append(rounded(pair));wc.add(wk)
 bk=(int(x//195),int(y//195))
 if bk in bc or k in ('residential','unclassified') or w<6.8:return
 res=route(i,along)
 if res is None:return
 way,v=res;c=way[18]
 board=one and clear(LineString([offset(c,v,k, -3.45) for k in (-5,7)]),.88)
 if any(math.dist(c,other[0])<110 for other in buses):return
 lon,lat=frame.geographic(*c)
 buses.append([rounded(c),int(board),stop or name or 'Kolkata',round(lat,7),round(lon,7),[rounded(q) for q in way]])
 bc.add(bk)
ids=set(allowed)
for o,label in sorted(stops.items()):
 p=Point(o); hits=[i for i in rt.query(p,predicate='dwithin',distance=24) if i in ids and rows[i][2] not in ('residential','unclassified')]
 for i in sorted(hits,key=lambda i:(lines[i].distance(p),i))[:2]:
  place(i,lines[i].project(p),label or 'Mapped stop')
print('mapped',len(buses),flush=True)
mapped=len(buses)
for i in sorted(allowed,key=lambda i:(rows[i][2]=='residential',not rows[i][3],-lines[i].length)):
 seg=lines[i]
 if seg.length<12:continue
 for j in range(max(1,math.ceil(seg.length/75))):
  place(i,min(seg.length*.5,37.5)+j*75)
print('corridors',len(buses),'boarding',sum(b[1] for b in buses),'footways',len(walks),flush=True)
json.dump(dict(walks=walks,buses=buses,mapped=mapped),open('city11.json','w'))
