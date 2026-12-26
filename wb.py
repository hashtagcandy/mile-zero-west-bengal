from pathlib import Path
import zipfile,json,hashlib
mods=Path.home()/'AppData/Local/BeamNG/BeamNG.drive/current/mods'
planet=mods/'earthng_planet.zip'
key='lua/ge/extensions/e2r/generator.lua'
source=zipfile.ZipFile('original.zip' if Path('original.zip').exists() else planet).read(key).decode()
def patch():
    s=source
    def change(a,b):
        nonlocal s
        assert s.count(a)==1,a
        s=s.replace(a,b)
    a='local function build(cells, i, j, options)'
    change(a,Path('guard.lua').read_text()+'\n'+a+'\n  options = M.mzProfile(options,i,j)')
    a='local off = hit.strip.hw + walk + 1.4'
    change(a,a+' + (options.mzWB and 1 or 0)')
    a='    shelters[#shelters + 1] = p'
    change(a,'''    if options.mzWB and M.mzShelter(asphaltBins,x,y,hit.dx/hit.len,hit.dy/hit.len) then return end
'''+a)
    change('hit.z + lift + tune.cross(x, y) + (walk > 0 and ROADS.CURB.height or 0), 1.4)', 'hit.z + lift + tune.cross(x, y) + (walk > 0 and ROADS.CURB.height or 0), options.mzWB and 2.4 or 1.4)')
    for a,check in [
      ('if shape then x, y, z = OFFROAD.offCarriageway(point, p) end',"if x and point.kind == 'tree' and options.mzWB and M.mzBlocked(asphaltBins,x,y,1.6) then x=nil end"),
      ('local function treeAt(x, y)','if options.mzWB and M.mzBlocked(asphaltBins,x,y,1.6) then return nil end'),
      ('bio.accept = function(candidate)','if options.mzWB and M.mzBlocked(asphaltBins,candidate.x,candidate.y,1.6) then candidate.seen=true return false end')]:
        change(a,a+'\n      '+check)
    a='and not blocked(x, y, .5, 2, true) then'
    change(a,'and not (options.mzWB and M.mzBlocked(asphaltBins,x,y,1.6)) '+a)
    a='    if options.experimentalDetail then\n      -- 3.6 m along the road'
    change(a,a.replace('experimentalDetail then','experimentalDetail and not options.mzWB then'))
    a='if BLD.signNow and seed % 2 == 0 and builtAt(x, y) > .14 then'
    change(a,a.replace('if BLD','if not options.mzWB and BLD'))
    s=s.replace('M.mzBlocked(asphaltBins,','tune.mzBlocked(tune.mzBins,').replace('M.mzShelter(asphaltBins,','tune.mzShelter(tune.mzBins,')
    a='local strips, asphalt, asphaltBins = {}, {}, {}'
    change(a,a+'\n  tune.mzBins,tune.mzBlocked,tune.mzShelter=asphaltBins,ROADS.mzBlocked,ROADS.mzShelter')
    return s.replace('M.mz','ROADS.mz')
