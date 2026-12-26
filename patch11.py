from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
motion='lua/ge/extensions/e2r/mzmotion.lua'

def patched(source):
    return source
def launch(source):
    s=source
    mark="if arg=='-mzKolkataBench02'"
    assert s.count(mark)==1
    for flag,lat,lon in [('SouthCity',22.50229,88.36179),('Stadium',22.56891,88.41113),('Chiriya',22.61796,88.37929)]:
        s=s.replace(mark,f"if arg=='-mz{flag}11' then LIMIT.mzRequested=true; LIMIT.mzCity={{{lat},{lon}}} end\n      "+mark)
    return s.replace('pcall(M.devLand,LIMIT.mz8b','pcall(M.devLand,LIMIT.mzCity and LIMIT.mzCity[1] or LIMIT.mz8b').replace(',LIMIT.mz8b and 88.',',LIMIT.mzCity and LIMIT.mzCity[2] or LIMIT.mz8b and 88.')
