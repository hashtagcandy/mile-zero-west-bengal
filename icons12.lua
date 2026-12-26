-- Additive skyline and facade details. The existing building owns the foundation and collision.
local landmarks={
 ['72330588:0']='Victoria Memorial',['1700476602:0']='The 42',
 ['1061077708:0']='Science City',['224050200:0']='Birla Planetarium',
 ['240360112:0']='South City Mall',['1274170648:0']='Quest Mall'}
for _,id in ipairs({851976558,851976562,851976566,851976568,851976572,851976574}) do landmarks[id..':0']='Urbana' end
function W.icon12(o,m,b,r,z,h)
 local name=landmarks[b.id]
 if not name or not o.wb4 then return end
 local bounds=ringBounds(r)
 local x,y=(bounds[1]+bounds[3])/2,(bounds[2]+bounds[4])/2
 local s=o.wb4
 local q=s.rect
 if x<q[1] or x>=q[3] or y<q[2] or y>=q[4] then return end
 s.counts[name]=(s.counts[name] or 0)+1
 if o.audit12 then o.audit12(name,x,y,z,h) end
 local t=SOLID.frame(x,y,z,0)
 local function brick(c,X,Y,Z,w,d,H) box(m,t,c,X,Y,Z,w,d,H) end
 local function ring(X,Y,Z,R,S,H,c,n)
   local u=(c+.5)/16
   local function pt(i,r,v)
     local a=i*math.pi*2/n
     return t(X+r*math.cos(a),Y+r*math.sin(a),Z+v,u,.5)
   end
   for i=0,n-1 do
    local face={pt(i,R,0),pt(i+1,R,0),pt(i+1,S,H)}
    if S>0 then face[4]=pt(i,S,H) end
    m.polygon(paint,face,false)
   end
 end
 local function dome(X,Y,Z,R,H,c,n)
   for i=0,5 do
    local a,b=i*math.pi/12,(i+1)*math.pi/12
    ring(X,Y,Z+H*math.sin(a),R*math.cos(a),i==5 and 0 or R*math.cos(b),H*(math.sin(b)-math.sin(a)),c,n)
   end
 end
 if name=='Victoria Memorial' then
   local top=math.max(20,h+2)
   brick(14,0,0,h-.3,88,47,top-h+.3)
   brick(6,0,0,top,90,49,1)
   for _,side in ipairs({-1,1}) do
    for i=-7,7 do
     brick(15,i*5,side*23.55,h,2.7,.25,top-h-1)
     brick(14,i*5+2,side*24,h,1,1,top-h)
    end
    brick(14,0,side*26,top-1,30,10,3)
    for j=-3,3 do ring(j*4,side*29,h,.85,.85,top-h,14,10) end
    for _,endcap in ipairs({-1,1}) do
     local X,Y=side*39,endcap*20
     ring(X,Y,top,5,5,8,14,12);ring(X,Y,top+8,5.6,5.6,1,6,12)
     dome(X,Y,top+9,5.4,6,14,12);brick(4,X,Y,top+15,.65,.65,3)
    end
   end
   ring(0,0,top+1,16,15,10,14,28)
   ring(0,0,top+11,15,15,7,15,28)
   for i=0,23 do local a=i*math.pi/12;brick(14,15*math.cos(a),15*math.sin(a),top+11,1,1,7) end
   ring(0,0,top+18,16,16,1.5,14,28)
   dome(0,0,top+19.5,15.8,15,14,28)
   ring(0,0,top+34,2,1,4,6,12)
   brick(0,0,0,top+38,.7,.7,4)
   for _,j in ipairs({-1,1}) do beam(m,t,0,{0,0,top+40},{j*2,0,top+42},.65) end
 elseif name=='Science City' or name=='Birla Planetarium' then
   local sci=name=='Science City'
   local R=sci and 19 or 22
   ring(0,0,h-.2,R,R,4,14,32)
   ring(0,0,h+3.8,R+1,R+1,1.5,sci and 11 or 3,32)
   dome(0,0,h+5.3,R,sci and 19 or 13,sci and 13 or 14,32)
   if sci then
    for i=0,15 do
     local a=i*math.pi/8
     local function pt(j) local v=j*math.pi/16;return {19.2*math.cos(v)*math.cos(a),19.2*math.cos(v)*math.sin(a),h+5.3+19.2*math.sin(v)} end
     for j=0,7 do beam(m,t,14,pt(j),pt(j+1),.35) end
    end
   else ring(0,0,h+18,2,0,4,4,12) end
 else
   local tall=name=='The 42' or name=='Urbana'
   local mall=name=='South City Mall'
   local roof=tall and math.max(h,name=='The 42' and 258 or 145) or h
   local raw=r[1]
   if roof>h then
    local cap={}
    for i,a in ipairs(raw) do cap[i]=t(a[1]-x,a[2]-y,roof,15.5/16,.5) end
    m.polygon(paint,cap,true)
   end
   for i,a in ipairs(raw) do
    local b=raw[i%#raw+1]
    local dx,dy=b[1]-a[1],b[2]-a[2]
    local L=math.sqrt(dx*dx+dy*dy)
    if L>.1 then
     local wall=SOLID.frame(a[1],a[2],z,math.atan2(dy,dx))
     if tall then
      box(m,wall,15,L/2,0,2,L,.45,roof-2)
      if L>3 then
       for j=1,math.floor(L/5) do box(m,wall,13,(j-.5)*L/math.floor(L/5),0,4,2,.6,roof-5) end
       for j=6,roof-1,name=='The 42' and 8 or 6 do box(m,wall,6,L/2,0,j,L,.95,.45) end
       box(m,wall,14,0,0,1,1,1,roof+1)
      end
     elseif L>6 and h>3 then
      box(m,wall,mall and 2 or 15,L/2,0,2,L,.5,h-2)
      box(m,wall,mall and 14 or 4,L/2,0,h-1,L,1.6,1.8)
      for j=2,L-1,4 do box(m,wall,mall and 6 or 12,j,0,2,.65,1,h-2) end
      box(m,wall,13,L/2,0,3,L,1.7,.45)
     end
    end
   end
   if tall then
    brick(15,0,0,roof-.1,17,13,5)
    brick(14,0,0,roof+4.9,18,14,1)
    if name=='The 42' then
     for _,i in ipairs({-1,1}) do brick(14,i*8,0,roof+5,1,14,5) end
    end
   else
    for i=-1,1 do brick(13,0,i*14,h,24,11,2) end
   end
 end
end
