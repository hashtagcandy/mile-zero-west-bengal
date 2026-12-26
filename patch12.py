from patch03 import digest,key
import patch04,zipfile
from pathlib import Path
def patched(source):
    s=source
    a='function W.balcony(m,t,h)'
    b='      span.hiddenWalls = nil'
    assert s.count(a)==s.count(b)==1
    return s.replace(a,Path('icons12.lua').read_text()+'\n'+a).replace(b,b+'\n      if options.wb4 then BLD.mz4.icon12(options,scene,building,rings,span.base,span.height) end')
