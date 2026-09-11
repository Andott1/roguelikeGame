-- Four equal atlas cells: panel, button, socket, selected socket.
local N={}
function N.load(path)
  if not love.filesystem.getInfo(path) then return nil end
  local image=love.graphics.newImage(path)
  image:setFilter("nearest","nearest")
  local iw,ih=image:getDimensions()
  local regions={{0,0,0.501,0.473},{0.505,0,0.495,0.473},{0,0.476,0.501,0.52},{0.505,0.476,0.495,0.52}}
  local atlas={image=image,styles={}}
  for index,name in ipairs({"panel","button","socket","selected"}) do
    local r=regions[index]
    local ox,oy,cw,ch=math.floor(r[1]*iw),math.floor(r[2]*ih),math.floor(r[3]*iw),math.floor(r[4]*ih)
    local sx,sy=math.floor(cw*0.20),math.floor(ch*0.20)
    local xs,ys={0,sx,cw-sx},{0,sy,ch-sy}
    local widths,heights={sx,cw-2*sx,sx},{sy,ch-2*sy,sy}
    local parts={}
    for row=1,3 do for col=1,3 do
      parts[#parts+1]={quad=love.graphics.newQuad(ox+xs[col],oy+ys[row],widths[col],heights[row],iw,ih),w=widths[col],h=heights[row],col=col,row=row}
    end end
    atlas.styles[name]=parts
  end
  return atlas
end
function N.draw(atlas,style,x,y,w,h,border,alpha)
  if not atlas or w<=0 or h<=0 then return false end
  local b=math.max(1,math.min(border or 12,math.floor(w/2),math.floor(h/2)))
  local xs,ys={x,x+b,x+w-b},{y,y+b,y+h-b}
  local widths,heights={b,w-2*b,b},{b,h-2*b,b}
  love.graphics.setColor(1,1,1,alpha or 1)
  for _,p in ipairs(atlas.styles[style] or atlas.styles.panel) do
    if widths[p.col]>0 and heights[p.row]>0 then
      love.graphics.draw(atlas.image,p.quad,math.floor(xs[p.col]),math.floor(ys[p.row]),0,widths[p.col]/p.w,heights[p.row]/p.h)
    end
  end
  return true
end
return N
