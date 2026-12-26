from check_base import *
import patch13 as p,check_base
art=zipfile.ZipFile('mz_bengal.zip')
assert art.testzip() is None
l.globals().pack=table(json.loads(art.read('earthng/styles/mzb.json')))
l.globals().mats=table(json.loads(art.read('earthng/styles/mzb.materials.json')))
l.execute(b"""
local style=require('ge/extensions/e2r/stylepack')
local h=require('ge/extensions/e2r/houses')
local edits=require('ge/extensions/e2r/edits')
local words,defs=style.materialWords(mats,'mzb')
assert(defs.e2rf_hw_mzb_signs and defs.e2rf_hw_mzb_kerb)
local checked,why=style.validate(pack,h,edits.ZONE_OPTIONS,words)
assert(checked,why)
assert(style.install(checked.styles,h)==6)
""")

art4=zipfile.ZipFile('mz_environment04.zip')
assert art4.testzip() is None
l.globals().p4=table(json.loads(art4.read('earthng/styles/mzstreet.json')))
l.execute(b'''
local style=require('ge/extensions/e2r/stylepack')
local h=require('ge/extensions/e2r/houses')
local checked,why=style.validate(p4,h,require('ge/extensions/e2r/edits').ZONE_OPTIONS)
assert(checked,why)
pack.styles.mzstreet_v04=p4.styles.mzstreet_v04
''')
l.globals().p5=table(json.loads(zipfile.ZipFile('mz_architecture05.zip').read('earthng/styles/mzarch.json')))
l.execute(b"""
local style=require('ge/extensions/e2r/stylepack')
local h=require('ge/extensions/e2r/houses')
local checked,why=style.validate(p5,h,require('ge/extensions/e2r/edits').ZONE_OPTIONS)
assert(checked,why)
assert(style.install(checked.styles,h)==4)
for k,v in pairs(p5.styles) do pack.styles[k]=v end
""")
art6=zipfile.ZipFile('mz_jadavpur06.zip')
l.globals().p6=table(json.loads(art6.read('earthng/styles/mzjadavpur.json')))
l.globals().m6=table(json.loads(art6.read('earthng/styles/mzjadavpur.materials.json')))
l.execute(b'''
local st=require('ge/extensions/e2r/stylepack')
local words,defs=st.materialWords(m6,'mzjadavpur')
assert(defs.e2rf_hw_mzjadavpur_board)
local checked,why=st.validate(p6,require('ge/extensions/e2r/houses'),require('ge/extensions/e2r/edits').ZONE_OPTIONS,words)
assert(checked,why)
pack.styles.mzjadavpur_v06=p6.styles.mzjadavpur_v06
''')
art7=zipfile.ZipFile('mz_forecourt07.zip')
l.globals().p7=table(json.loads(art7.read('earthng/styles/mzyard.json')))
l.globals().m7=table(json.loads(art7.read('earthng/styles/mzyard.materials.json')))
l.execute(b'''
local st=require('ge/extensions/e2r/stylepack')
local words,defs=st.materialWords(m7,'mzyard')
assert(defs.e2rf_hw_mzyard_colour and defs.e2rf_hw_mzyard_stone and defs.e2rf_hw_mzyard_brick)
local checked,why=st.validate(p7,require('ge/extensions/e2r/houses'),require('ge/extensions/e2r/edits').ZONE_OPTIONS,words)
assert(checked,why)
pack.styles.mzyard_v07=p7.styles.mzyard_v07
''')
frame=l.execute(open('inspect/coordinates.lua','rb').read()).frame(table(d['frame']))
X,Y=frame.localPoint(22.49566,88.37056)
assert abs(X+20293.95446)<.001 and abs(Y-45815.48963)<.001
code=zipfile.ZipFile('dist/earthng_planet.zip').read(wb.key).decode()
code=code.replace("local metro=((","mzowned=n; local metro=((")
code=code.replace('    BLD.mz4.jadavpur(options', '''    if options.check09 then
      local missed=0
      for j=0,math.floor(motion.length*2) do
        local x,y=motion.route(j*.5)
        if not ROADS.mzBlocked(asphaltBins,-20293.95446+x,45815.48963+y,.05) then missed=missed+1 end
      end
      print('Route samples outside road',missed)
      assert(missed==0)
    end
    BLD.mz4.jadavpur(options''')
l.compile(code.encode())
build=l.execute(code.replace('  BLD.bengal(options,lists,rect)','  BLD.bengal(options,lists,rect); mzactive=BLD.hsNow and BLD.hsNow.region.any; mzbld=BLD; mznum=#lists.buildings').encode())
opt.houseArt=True
opt.styles=l.globals().pack.styles
l.globals().current=build
def run(pack,lat=None,lon=None):
 z=zipfile.ZipFile(next(wb.mods.glob('earthng_eastern*'+pack+'*.zip')))
 d=json.loads(z.read(next(n for n in z.namelist() if n.endswith('manifest.json'))))
 check_base.z,check_base.d=z,d
 opt.geo=table(d['geo'])
 opt.look=table(d['look'])
 a,b,c0,d0,e,f,h,k=d['geo']
 if lat is None: lat,lon=d0,c0
 det=e*k-h*f
 i=math.floor((a+((lon-c0)*k-(lat-d0)*f)/det)/500)
 j=math.floor((b+((lat-d0)*e-(lon-c0)*h)/det)/500)
 x,y=frame.localPoint(lat,lon);i,j=math.floor(x/500),math.floor(y/500)
 placed=[]
 def audit(kind,x,y,radius,onroad):
  if kind.startswith(b"mz"): assert math.hypot(x-X,y-Y)<10
  assert not onroad and i*500+radius<x<(i+1)*500-radius and j*500+radius<y<(j+1)*500-radius
  assert all((x-a)**2+(y-b)**2>=(radius+w)**2 for other,a,b,w in placed if not (kind==other and (kind==b"mz8bFoot" or kind.startswith((b"bay",b"shop"))))), (kind,[(k,round(x-a,2),round(y-b,2)) for k,a,b,w in placed if k!=kind and (x-a)**2+(y-b)**2<(radius+w)**2])
  placed.append((kind,x,y,radius))
 opt.audit12=lambda *v:print(*v)
 opt.mzAudit=lambda kind,x,y,rad,onroad: (_ for _ in ()).throw(ValueError(kind)) if kind.startswith(b'vm') and onroad else None
 opt.check09=(pack,i,j)==('3e4c',-41,91)
 data=cells(i,j)
 r=build.build(data,i,j,opt)

 print(pack,i,j,l.globals().mznum,l.globals().mzactive,flush=True)
 counts=dict(l.globals().mzbld.mz4.last.items())

 print({k:v for k,v in counts.items() if k.startswith(b"vm")},flush=True)
 return counts
for lat,lon in [(22.54508,88.34264),(22.54838,88.34975),(22.53896,88.39594),(22.54552,88.34732),(22.5014,88.36175),(22.53905,88.36573),(22.51242,88.41176),(22.51063,88.41312)]:
 assert run('3e4c',lat,lon).keys() & {b'The 42',b'Victoria Memorial',b'Birla Planetarium',b'Urbana',b'Science City',b'South City Mall',b'Quest Mall'}



