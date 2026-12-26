function W.garden13(o,m,s,free,take,ground)
 local g=o.geo
 if not g or math.abs(g[3]-88.56318549)>.000001 or math.abs(g[4]-22.08010823)>.000001 then return end
 local r=s.rect
 if r[1]>-22980 or r[3]<-23470 or r[2]>51510 or r[4]<50990 then return end
 local root=SOLID.frame(-23224.295,51247.565,0,-.175)
 local function place(k,u,v,rad,draw,monument)
   local p=root(u,v,0)
   local x,y=p[1],p[2]
   if x<r[1] or x>=r[3] or y<r[2] or y>=r[4] then return end
   local z=free(x,y,rad)
   
   if not z then return end
   take(k,x,y,rad)
   draw(SOLID.frame(x,y,z,-.175))
 end
 local function topiary(t)
   SOLID.prism(m,paint,5,t,7,-.25,1.85,.22,.14)
   SOLID.prism(m,paint,7,t,10,1.4,2.8,.85,1.95,7)
   SOLID.prism(m,paint,7,t,10,2.8,4.2,1.95,1.45)
   SOLID.prism(m,paint,8,t,10,4.2,4.9,1.45,.35)
 end
 local function hedge(t)
   box(m,t,6,0,0,-.3,1.45,4.3,.65)
   box(m,t,7,0,0,.35,1.3,4.2,.85)
   box(m,t,8,0,0,1.2,1.12,4.15,.12)
 end
 local function lamp(t)
   SOLID.prism(m,paint,0,t,8,-.15,.6,.28,.19)
   SOLID.prism(m,paint,0,t,8,.6,3.4,.09,.07)
   SOLID.prism(m,paint,1,t,8,3.4,4,.18,.33)
   SOLID.prism(m,paint,0,t,8,4,4.38,.41,0)
 end
 for _,side in ipairs({-1,1}) do
  for i=0,8 do
    place('vmTree',side*84,-49+i*12,2.1,topiary)
    place('vmTree',side*22,69+i*6,2.1,topiary)
    place('vmTree',side*22,-104-i*10,2.1,topiary)
    place('vmLamp',side*17,65+i*18,.5,lamp)
    place('vmLamp',side*12,-94-i*15,.5,lamp)
  end
  for i=0,14 do
   place('vmHedge',side*61,-35+i*5,2.3,hedge)
   place('vmHedge',side*16,149+i*5,2.3,hedge)
  end
 end
 local function statue(t)
  for i=0,3 do local w=6-i;box(m,t,i==2 and 6 or 14,0,0,-.2+i*.55,w,w,.57) end
  box(m,t,14,0,0,2,2.65,2.65,2.8)
  box(m,t,6,0,0,4.8,3.3,3.3,.45)
  SOLID.prism(m,paint,0,t,10,5.25,7.5,1.25,.65)
  SOLID.prism(m,paint,0,t,10,7.5,8.2,.42,.31)
  box(m,t,0,0,-.65,6.2,2.15,.55,2.1)
  for _,i in ipairs({-1,1}) do box(m,t,0,i*.93,.24,5.3,.32,1.35,1.36) end
 end
 place('vmQueen',.35,130.1,4,statue,true)
 place('vmCurzon',.75,-73,2,function(t)
   box(m,t,6,0,0,-.2,3.6,3.6,.75)
   box(m,t,14,0,0,.55,2.1,2.1,3)
   SOLID.prism(m,paint,0,t,8,3.55,6.6,.69,.38)
   SOLID.prism(m,paint,0,t,8,6.6,7.3,.32,.26)
 end,true)
end


