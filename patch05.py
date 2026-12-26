from patch03 import style,digest,key
import patch04,zipfile,json
from pathlib import Path
styles={
'mzb_bari':style('h_stain_yellow 5 h_stain_pink 3 h_stain_cream 4 h_stain_green 2','flat 1',.88,windows='sa_arch 4 sa_shut 5 sa_grille 1'),
'mzb_walkup':style('h_stain_white 4 h_blockp_peach 3 h_stain_blue 3 h_cement 1','flat 1',.98,windows='sa_slide 6 sa_grille 3 sa_colour 2'),
'mzb_bangla':style('h_earth_tan 3 h_whitewash 4 h_brick_common 3','hipped 7 gabled 3',.04,'clay 6 tin 2 pantile 2',(27,36),'sa_shut 5 sa_grille 1'),
'mzb_tin':style('h_bamboo 3 h_whitewash 4 h_brick_common 2','hipped 3 gabled 5',.03,'h_corr_silver 7 tin 4',(22,30),'sa_shut 4 sa_grille 1')}
def patched(source):
    s=source
    def add(a,b):
        nonlocal s
        assert s.count(a)==1,a
        s=s.replace(a,b)
    a='function W.facade(o,m,a,b,len,z,height,tags,h,building,bins,asphalt)'
    add(a,Path('architecture05.lua').read_text()+'\n'+a+'\n  W.arch(o,m,a,b,len,z,height,tags,h,building,bins,asphalt)')
    a='  if not options.houseStyle and not options.houseCountry then BLD.hsNow.region={any=mix} end'
    add(a,"""  options.mz5=not options.houseStyle and not options.houseCountry and options.styles.mzb_bari and options.styles.mzb_walkup and options.styles.mzb_tin and options.styles.mzb_bangla
  if options.mz5 then
    if metro or n>=180 then mix=mix..' mzb_bari 7 mzb_walkup 9'
    elseif n>=55 then mix=mix..' mzb_bari 4 mzb_walkup 2 mzb_bangla 3'
    elseif lat<22.28 and lon>88.05 then mix=mix..' mzb_tin 8 mzb_bangla 3'
    else mix=mix..' mzb_bangla 8 mzb_tin 2' end
  end
"""+a)
    add('    W.last=o.wb4.counts','    if o.mz5 then o.wb4.arch={}; o.wb4.blocks={}; o.wb4.used=0 end\n    W.last=o.wb4.counts')
    return s
def art():
    with zipfile.ZipFile('mz_architecture05.zip','w',zipfile.ZIP_DEFLATED) as z:
        z.writestr(zipfile.ZipInfo('earthng/styles/mzarch.json'),json.dumps(dict(schema='earthng-styles-v1',title='Mile Zero Bengal architecture',styles=styles)))
