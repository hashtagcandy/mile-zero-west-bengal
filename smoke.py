"""Smoke tests for a checkout without game files or downloaded map packs."""
import subprocess
import sys
from pathlib import Path
from lupa.luajit21 import LuaRuntime
import patch13

for script in ('compose11.py', 'interlocks11.py'):
    subprocess.run([sys.executable, '-X', 'utf8', script], check=True)

lua = LuaRuntime()
for file in ['motion11.lua', 'garden13.lua', 'icons12.lua']:
    lua.compile(Path(file).read_text(encoding='utf8'))
model = patch13.patched(Path('icons12.lua').read_text() + '\nfunction W.balcony() end')
lua.execute("W={}\n" + model)
lua.execute("""
local count=0
local function check(m,f,k,x,y,z,w,d,h)
  assert(w>0 and d>0 and h>0)
  count=count+1
end
box=check
beam=function() end
paint='test'
SOLID={frame=function() return function(x,y,z,u,v) return {x,y,z,u,v} end end,
       face=function() end,prism=function() end}
ringBounds=function() return {-50,-40,50,40} end
local m={polygon=function(k,vertices)
  for _,p in ipairs(vertices) do
    for i=1,3 do assert(math.abs(p[i])<100) end
  end
end}
local s={counts={},rect={-250,-250,250,250}}
local opts={wb4=s}
local function visit() W.icon12(opts,m,{id='72330588:0'}, {},0,6) end
visit()
assert(count>100 and s.counts['Victoria Memorial']==1)
s.rect={250,-250,750,250}
visit()
assert(s.counts['Victoria Memorial']==1)
local function fail() error('occupied site received a prop') end
W.garden13({geo={0,0,88.56318549,22.08010823}},m,
  {rect={-23500,51000,-23000,51500}},function() return nil end,fail,fail)
print('PASS: memorial geometry, adjacent tile exclusion, occupied garden')
""")
