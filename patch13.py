from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
world='lua/ge/extensions/e2r/world.lua'
def launch(source):
    s=source
    a="if arg=='-mzSouthCity11'"
    assert s.count(a)==1
    return s.replace(a,"if arg=='-mzVictoria13' then LIMIT.mzRequested=true; LIMIT.mzCity={22.54727,88.34302} end\n      "+a)
def patched(source):
    s=source
    a=s.index(" if name=='Victoria Memorial' then")
    b=s.index(" elseif name=='Science City'",a)
    s=s[:s.index('\n',a)+1]+Path('victoria13.lua').read_text()+'\n'+s[b:]
    return s.replace('function W.balcony(',Path('garden13.lua').read_text()+'\nfunction W.balcony(').replace('    BLD.mz4.jadavpur(options','    BLD.mz4.garden13(options,sceneDecor,s,free,register,ground)\n    BLD.mz4.jadavpur(options')
