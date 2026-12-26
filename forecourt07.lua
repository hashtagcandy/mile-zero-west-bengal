-- Terminal forecourt, all distances in metres relative to the projected 8B node.
function W.forecourt(o,m,s,X,Y,free,take,ground,sign)
  if not (o.styles.mzyard_v07 and s.counts.jadavpur8B) then return end
  local mat='hw_mzyard_colour'
  local function block(t,c,x,y,z,w,d,h)
    SOLID.box(m,mat,c,t,x-w/2,y-d/2,z,x+w/2,y+d/2,z+h)
  end
  local function height(x,y) return ground(X+x,Y+y)+.085 end
  local function frame(x,y,a) return SOLID.frame(X+x,Y+y,height(x,y),a) end
  local function slab(x,y,w,d,tex)
    local function p(i,j)
      local a,b=x+i*w,y+j*d
      return {X+a,Y+b,height(a,b),i,j}
    end
    m.polygon(tex,{p(0,0),p(1,0),p(1,1),p(0,1)},true)
  end
  for i=-28,-2,2 do for j=-16,18,2 do
    if free(X+i+1,Y+j+1,1.17) then
      slab(i,j,2,2,i>=-8 and 'hw_mzyard_brick' or 'hw_mzyard_stone')
    end
  end end
  -- Circular footprint samples cover the long sides as well as both ends.
  local function site(x,y,a,kind,span,rad)
    local t=frame(x,y,a)
    local pts={}
    for i=-span,span,2 do
      local p=t(i,0,0)
      local z=free(p[1],p[2],rad)
      if not z or math.abs(z+.085-p[3])>.35 then return end
      pts[#pts+1]=p
    end
    for _,p in ipairs(pts) do take(kind,p[1],p[2],rad) end
    return t
  end
  local function bus(x,y,a,c,band,id)
    local t=site(x,y,a,'bay'..id,4,1.82)
    if not t then return end
    local function b(k,...) block(t,k,...) end
    -- Rounded upper corners, recessed dark window strip and split windscreens.
    SOLID.extrude(m,mat,t,{{-5,.45},{5,.45},{5,2.79},{4.7,3.07},{-4.74,3.07},{-5,2.82}},-1.22,1.22,c,function() return c end)
    b(2,0,0,3.07,9.3,2.38,.08)
    b(7,0,0,1.53,10.02,2.46,1.06)
    b(band,0,0,1.12,10.04,2.47,.39)
    b(band,0,0,2.62,10.03,2.46,.1)
    b(0,0,0,.43,10.14,2.5,.15)
    for _,side in ipairs({-1,1}) do
      for i=-4,4 do b(c,i*1.05,side*1.24,1.52,.075,.05,1.11) end
      for i=0,2 do b(1,0,side*1.251,1.67+i*.22,9.84,.026,.023) end
      for _,ax in ipairs({-3.28,3.27}) do
        for k,r in ipairs({.49,.295,.16}) do
          local ring={}
          for j=0,15 do local f=j*math.pi/8;ring[j+1]={ax+r*math.cos(f),.49+r*math.sin(f)} end
          local col=({0,1,c})[k]
          local offset=side*(1.23+k*.045)
          SOLID.extrude(m,mat,t,ring,offset-.065,offset+.065,col,function() return col end)
        end
      end
      b(2,side*5.03,0,1.5,.07,.07,1.22)
      b(0,side*5.04,0,.7,.06,.91,.35)
      b(4,side*5.085,0,.59,.04,.46,.12)
      for _,k in ipairs({-1,1}) do
        b(side==1 and 2 or 5,side*5.04,k*.93,.81,.07,.32,.18)
        b(4,side*5.04,k*.93,1.02,.07,.27,.075)
      end
      local p=t(side*5.06,0,0)
      sign(SOLID.frame(p[1],p[2],p[3],a+side*math.pi/2),2,0,-.01,2.33,2.02)
      b(0,4.68,side*1.39,2.42,.055,.43,.055)
      b(0,4.68,side*1.56,2.11,.15,.09,.34)
    end
    for _,i in ipairs({-2.14,4.13}) do
      b(0,i,1.27,.48,.94,.05,2.1)
      for _,k in ipairs({-1,1}) do b(7,i+k*.219,1.305,1.01,.36,.03,1.43) end
    end
    for _,i in ipairs({-2.8,0,2.8}) do b(1,i,0,3.15,1,.83,.095) end
    for _,k in ipairs({-1,1}) do b(2,0,k*1.95,.012,11,.09,.012) end
    mark(s.counts,'parkedBus')
  end
  bus(-10,10,-1.52,3,4,1)
  bus(-15,10,-1.52,2,3,2)
  bus(-23,-3,-1.47,3,4,3)
  local function shop(y,row,c)
    local t=site(-13,y,math.pi/2,'shop'..row,1,1.89)
    if not t then return end
    local function b(k,...) block(t,k,...) end
    b(9,0,0,-.15,4.44,2.9,.31)
    b(0,0,1.22,.16,4.38,.19,2.85)
    for _,k in ipairs({-1,1}) do
      b(c,k*2.11,0,.16,.15,2.65,2.84)
      b(1,k*2.08,-1.39,.16,.12,.14,2.82)
    end
    for j=0,2 do
      b(8,0,.89,.89+j*.55,4,.4,.068)
      for i=-6,6 do b(({4,5,2,11,6})[1+(i+j+row)%5],i*.29,.83,.96+j*.55,.22,.26,.21+.07*((i+j)%3)) end
    end
    b(c,0,-1.02,.15,3.9,.64,.85)
    b(2,0,-1.02,1,4.04,.75,.09)
    for i=-3,3 do b(i%2==0 and 4 or 8,i*.5,-.99,1.1,.42,.43,.19) end
    b(1,0,0,2.96,4.57,3,.16)
    b(c,0,-1.41,2.78,4.4,.16,1.08)
    panel(m,t,row,0,-1.51,2.79,4.24,1.04)
    for i=-5,5 do
      local k=i%2==0 and c or 2
      b(k,i*.4,-1.74,2.66,.401,1.25,.09)
      b(k,i*.4,-2.34,2.45,.401,.05,.24)
    end
    mark(s.counts,'stall')
  end
  shop(-12,0,5); shop(-6,1,6); shop(0,2,10)
  -- Elliptical profile rings for clothed figures. Facing local -Y.
  local function person(x,y,a,c,skirt,stride,bag,scale)
    local t=frame(x,y,a)
    local function shape(col,levels)
      local last
      for _,v in ipairs(levels) do
        local pts={}
        for i=1,8 do
          local f=i*math.pi/4
          pts[i]={scale*((v[4] or 0)+v[2]*math.cos(f)),scale*((v[5] or 0)+v[3]*math.sin(f)),scale*v[1]}
        end
        if last then for i=1,8 do local j=i%8+1;SOLID.face(m,mat,col,t,{last[i],last[j],pts[j],pts[i]}) end end
        last=pts
      end
      SOLID.face(m,mat,col,t,last,true)
    end
    local skin=bag and 12 or 13
    for _,k in ipairs({-1,1}) do
      local d=stride*k
      block(t,0,k*.096,d-.047,0,.117,.239,.085)
      shape(14,{{.075,.061,.07,k*.096,d},{.51,.078,.085,k*.095,d*.48-.034},{.94,.095,.115,k*.09,0}})
      local arm=-d*.85
      shape(skin,{{.81,.035,.047,k*.242,arm-.075},{1.08,.052,.052,k*.246,arm*.44},{1.27,.063,.064,k*.208,0}})
      shape(c,{{1.16,.073,.075,k*.231,arm*.28},{1.36,.077,.084,k*.195},{1.4,.049,.063,k*.164}})
    end
    if skirt then shape(c,{{.1,.234,.21},{.75,.184,.143},{1,.165,.12}}) end
    shape(c,{{.84,.196,.141},{1.07,.157,.124},{1.33,.222,.149},{1.4,.193,.119},{1.435,.082,.08}})
    shape(skin,{{1.41,.064,.063},{1.49,.068,.068,0,-.016},{1.55,.101,.099,0,-.024},{1.66,.108,.115},{1.713,.08,.088}})
    shape(0,{{1.602,.106,.081,0,.044},{1.666,.114,.124},{1.726,.089,.094},{1.751,.032,.037}})
    block(t,skin,0,-.125*scale,1.555*scale,.032,.037,.043)
    if bag then
      block(t,8,.06,.17,scale*1.0,.29,.153,.34)
      SOLID.beam(m,mat,8,t,{-.15,-.13,1.39*scale},{.17,-.13,.97*scale},.033)
    end
    mark(s.counts,'pedestrian')
  end
  for i,v in ipairs({
    {-1.45,2,-1.8,5,true,0,false,.94},{-1.6,4,-1.4,2,false,.04,true,1.02},
    {-1.2,-1,2.85,11,false,.13,false,1},{-6,-4,2.6,4,true,.09,true,.96},
    {-7,-3,2.9,6,false,.16,false,1.04},{-9.6,-12,-1.6,2,false,0,true,1},
    {-9.8,-6,-1.5,10,true,0,false,.95},{-8.8,-6.5,-2,4,false,.12,true,.98},
    {-9.6,.4,-1.45,11,false,0,false,1.03},{-7.1,6,-1.6,5,false,.06,true,1},
    {-7.4,8,-1.4,6,true,0,false,.97},{-15,2,3,2,false,.17,true,1}
  }) do
    if free(X+v[1],Y+v[2],.35) then person(unpack(v)) end
  end
  if log then log('I','mz07',string.format('8B forecourt %d buses %d shops %d pedestrians',s.counts.parkedBus or 0,s.counts.stall or 0,s.counts.pedestrian or 0)) end
end

