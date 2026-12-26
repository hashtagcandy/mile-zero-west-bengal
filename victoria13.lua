   -- Long axis measured against the marble plinth in pack 3e4c.
   t=SOLID.frame(x,y,z,-.175)
   local pi,cos,sin=math.pi,math.cos,math.sin
   local function arch(f,X,Y,Z,R,H,trim)
     local function point(a,r) return {X+r*cos(a),Y,Z+H+r*sin(a)} end
     box(m,f,0,X,Y,Z,2*R,.14,H)
     for j=0,9 do
       local a,b=j*pi/10,(j+1)*pi/10
       SOLID.face(m,paint,0,f,{{X,Y,Z+H},point(a,R),point(b,R)})
       beam(m,f,trim,point(a,R),point(b,R),R*.22)
     end
     for _,i in ipairs({-1,1}) do box(m,f,trim,X+i*R,Y,Z,R*.22,.42,H) end
   end
   local function cap(X,Y,Z,R)
     ring(X,Y,Z,R,R*.88,R*.35,6,16)
     dome(X,Y,Z+R*.35,R*.88,R,14,16)
     ring(X,Y,Z+R*1.35,R*.14,0,R*.55,4,8)
   end
   brick(14,0,0,h-.4,36,55,24-h+.4)
   brick(6,0,0,24,37,55,1)
   for _,side in ipairs({-1,1}) do
     local f=function(u,v,w,a,b) return t(-side*u,-side*v,w,a,b) end
     local function block(c,X,Y,Z,W,D,H) box(m,f,c,X,-Y,Z,W,D,H) end
     -- Main galleries and a deep entrance with a tall round arch.
     block(14,0,22,.05,94,20,18.95)
     block(6,0,22,18.5,95,21,1)
     block(14,0,22,19.5,96,22,.7)
     block(6,0,32.15,10,94,.65,.55)
     block(14,0,34,.05,27,12,23.95)
     block(6,0,34,23.6,28,13,.9)
     block(14,0,34,24.5,29,14,.8)
     arch(f,0,-40.18,.4,5,12,6)
     block(14,0,40.45,18.8,25,.9,.6)
     for j=-3,3 do arch(f,j*3.25,-40.15,19.7,.87,2.2,6) end
     for _,i in ipairs({-1,1}) do
       for j=0,4 do
        local u=i*(16.5+5.7*j)
        for _,v in ipairs({1.2,6.4,11.8}) do arch(f,u,-32.14,v,1.25,3.1,6) end
        block(14,u+i*2.25,32.44,6,.75,.9,12.5)
       end
       for _,u in ipairs({6.8,11.4}) do
         local X,Y=-side*i*u,side*40.55
         ring(X,Y,.2,.97,.72,17.6,14,10)
         brick(6,X,Y,17.7,2,2,.8)
       end
       for _,v in ipairs({4,11}) do arch(f,i*9,-40.18,v,1.1,3.6,6) end
       local X,Y=i*47,side*30.5
       brick(14,X,Y,.05,10,10,22.95)
       for _,v in ipairs({10,20,23}) do brick(6,X,Y,v,10.8,10.8,.65) end
       for j=0,3 do
         local a=j*pi/2
         local g=function(u,v,w,l,k)return t(X+u*cos(a)-v*sin(a),Y+u*sin(a)+v*cos(a),w,l,k) end
         for _,v in ipairs({1,6.5,13}) do arch(g,0,-5.12,v,1.18,2.6,6) end
       end
       ring(X,Y,23.6,4.5,4.1,5.1,15,12)
       for j=0,7 do local a=j*pi/4;brick(14,X+4.25*cos(a),Y+4.25*sin(a),23.5,1.15,1.15,5.3) end
       cap(X,Y,28.6,5.1)
       cap(i*11,side*36,25.3,2.3)
     end
     -- Curved east and west colonnades.
     for j=-6,6 do
       local a=j*.18
       local X,Y=side*(39+14*cos(a)),15*sin(a)
       ring(X,Y,.1,.85,.66,13,14,8)
       brick(6,X,Y,13,3.2,3.2,.9)
       brick(14,X,Y,13.9,3,3,1)
     end
   end
   ring(0,0,24.8,17,16,5,14,36)
   ring(0,0,29.8,16.8,16.8,1.2,6,36)
   ring(0,0,31,14.3,14.3,8.5,15,36)
   for j=0,31 do
     local a=j*pi/16
     ring(15*cos(a),15*sin(a),31,.72,.58,8.5,14,8)
   end
   ring(0,0,39.5,16.5,16.5,1.2,14,36)
   ring(0,0,40.7,16,15,1,6,36)
   dome(0,0,41.7,15,14.2,14,36)
   ring(0,0,55.8,2.45,1.65,3,14,12)
   cap(0,0,58.8,1.9)
   -- Bronze winged figure and trumpet.
   ring(0,0,61,1,.36,2.8,0,8)
   dome(0,0,63.8,.42,.62,0,8)
   for _,j in ipairs({-1,1}) do
    beam(m,t,0,{0,0,63},{-2.2,j*1.2,65},.44)
    beam(m,t,0,{0,0,62.6},{-2,j*1.1,64},.42)
   end
   beam(m,t,0,{0,0,64},{2.5,0,64.35},.22)
   beam(m,t,0,{2.2,0,64.32},{2.6,0,64.4},.65)

