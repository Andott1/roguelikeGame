local D=require("src.data").expedition
local C=require("src.config")
local U=require("src.util")
local UI=require("src.ui")
local Map=require("src.expedition_map")
local View={}

function View.world(e)
  if not e.run then return end
  local r,p=e.run,e.run.player
  local cx,cy=Map.camera(r.front,p)
  local ox=Map.offset(r.front)
  local snow=D.sectors[r.front].biome=="snow" or (r.front==3 and p.x-ox>3200)
  love.graphics.clear(snow and 0.07 or 0.035,snow and 0.11 or 0.08,snow and 0.14 or 0.07,1)
  love.graphics.translate(-cx,-cy)
  for _,floor in ipairs(D.map.floors) do
    local x,y=ox+floor.x,floor.y
    if x<cx+640 and x+floor.w>cx and y<cy+360 and y+floor.h>cy then
      love.graphics.setColor(snow and 0.26 or 0.14,snow and 0.33 or 0.23,snow and 0.36 or 0.17,1)
      love.graphics.rectangle("fill",x,y,floor.w,floor.h)
      local minX,maxX=math.max(x,math.floor(cx/32)*32),math.min(x+floor.w-32,cx+640)
      local minY,maxY=math.max(y,math.floor(cy/32)*32),math.min(y+floor.h-32,cy+360)
      for tx=minX,maxX,32 do for ty=minY,maxY,32 do
        if e.game.assets then e.game.assets:drawFoundryTile("floor",tx,ty,32,0.2) end
      end end
      love.graphics.setColor(0.32,0.42,0.36,1); love.graphics.setLineWidth(2)
      love.graphics.rectangle("line",x,y,floor.w,floor.h)
    end
  end
  -- Sparse path marks point toward the gate; the overview shows both loops.
  love.graphics.setColor(0.44,0.52,0.38,0.5)
  for x=math.max(ox+256,math.floor((cx-ox)/128)*128+ox),math.min(ox+5664,cx+640),128 do
    love.graphics.line(x,1793,x+12,1800,x,1807)
  end
  for _,site in ipairs(D.map.sites) do
    local sx,sy=Map.point(r.front,site)
    UI.setColor(C.colors.brassLight)
    love.graphics.rectangle("line",sx-24,sy-24,48,48)
    love.graphics.line(sx-12,sy,sx+12,sy)
  end
  local a=D.map.arena
  UI.setColor(C.colors.brassLight,0.6); love.graphics.rectangle("line",ox+a.x,a.y,a.w,a.h)
  local gx,gy=Map.point(r.front,D.map.entry)
  UI.setColor(C.colors.teal); love.graphics.rectangle("line",gx-20,gy-32,40,64)
  for _,t in ipairs(r.telegraphs) do
    UI.setColor(C.colors.danger,0.18)
    if t.kind=="lane" then love.graphics.rectangle("fill",ox+a.x,t.y-t.radius,a.w,t.radius*2)
    else love.graphics.circle("fill",t.x,t.y,t.radius) end
    UI.setColor(C.colors.danger); love.graphics.setLineWidth(3)
    if t.kind=="lane" then
      love.graphics.rectangle("line",ox+a.x,t.y-t.radius,a.w,t.radius*2)
      for x=ox+a.x,ox+a.x+a.w,32 do love.graphics.line(x,t.y-t.radius,x+20,t.y+t.radius) end
    else
      love.graphics.circle("line",t.x,t.y,t.radius)
      love.graphics.line(t.x-10,t.y-10,t.x+10,t.y+10)
      love.graphics.line(t.x-10,t.y+10,t.x+10,t.y-10)
    end
  end
  if r.boss then
    UI.setColor(C.colors.danger)
    love.graphics.circle("line",r.boss.x,r.boss.y,32)
    local drawn=e.game.assets and e.game.assets:drawSpecialistBoss("kilnheart",r.boss.x,r.boss.y,96,1)
    if not drawn then love.graphics.rectangle("fill",r.boss.x-22,r.boss.y-22,44,44) end
  end
  UI.setColor(C.colors.teal)
  for _,shot in ipairs(r.projectiles) do love.graphics.rectangle("fill",math.floor(shot.x)-3,math.floor(shot.y)-2,6,4) end
  love.graphics.setLineWidth(2); love.graphics.circle("line",math.floor(p.x),math.floor(p.y),D.radius+2)
  local drawn=e.game.assets and e.game.assets:drawWeaverAligned("mara",math.floor(p.x),math.floor(p.y)+12,64,1,p.facing<0)
  if not drawn then love.graphics.rectangle("fill",p.x-8,p.y-12,16,24) end
end

local function text(game,value,x,y,w,font,color)
  love.graphics.setFont(game.fonts[font or "normal"])
  UI.setColor(color or C.colors.text)
  love.graphics.printf(value,x,y,w,"left")
end

function View.overview(e,x,y,w,h)
  local r=e.run
  UI.panel(x,y,w,h,"SECTOR "..r.front.." / 3   -   ROUTES")
  local sx,sy=(w-24)/D.map.width,(h-50)/D.map.height
  for _,f in ipairs(D.map.floors) do
    UI.setColor(C.colors.muted,0.7)
    love.graphics.rectangle("fill",x+12+f.x*sx,y+34+f.y*sy,math.max(2,f.w*sx),math.max(2,f.h*sy))
  end
  for i,site in ipairs(D.map.sites) do
    UI.setColor(r.visited[r.front..":"..i] and C.colors.teal or C.colors.brassLight)
    love.graphics.rectangle("line",x+12+site.x*sx-3,y+34+site.y*sy-3,6,6)
  end
  UI.setColor(C.colors.danger)
  love.graphics.rectangle("fill",x+12+D.map.boss.x*sx-3,y+34+D.map.boss.y*sy-3,6,6)
  UI.setColor(C.colors.teal)
  love.graphics.circle("fill",x+12+(r.player.x-Map.offset(r.front))*sx,y+34+r.player.y*sy,4)
end

function View.ui(e)
  local g,r=e.game,e.run
  if e.phase=="setup" then
    g:drawMenuBackground(0.7)
  elseif r then
    UI.panel(16,12,944,92)
    text(g,"FRONT "..r.front.." / 3   |   "..D.sectors[r.front].name,32,23,700,"medium",C.colors.teal)
    local state=e.phase=="field" and (e:weatherStage().."  "..math.ceil(D.fieldDuration-r.fieldTime).."s") or e.phase:upper()
    if e.phase=="evacuation" then state="EVACUATE  "..math.ceil(D.transitionDuration-r.phaseTime).."s - follow gate / automatic transfer" end
    text(g,state,32,54,890)
    text(g,"Vitality "..math.ceil(r.player.hp).." / "..r.player.maxHP.."     Ward "..math.ceil(r.player.ward).." / "..r.player.maxWard.."     Forecast: "..r.weather[r.front],32,78,890,"small",C.colors.brassLight)
    if r.boss then
      UI.panel(984,12,280,92,"GATE ARENA")
      text(g,"Dodge the outlined attacks.\nNo field timer during bosses.",1000,50,248,"small")
    else View.overview(e,984,12,280,176) end
    UI.panel(16,642,1248,64)
    text(g,"WASD / arrows / left stick: move     Esc / Start: pause     Automatic Needle fires within range of the warden",32,654,1200)
    text(g,"STAGE A: traversal and boss gates. Weather effects, branch rewards, shops and build progression arrive in later stages.",32,679,1200,"small",C.colors.muted)
    if r.boss then
      text(g,D.sectors[r.front].boss.."  "..math.ceil(r.boss.hp).." / "..r.boss.maxHP,370,117,580,"medium",C.colors.danger)
      text(g,e.phase=="intro" and "Get ready - safe entry" or r.boss.elapsed>=90 and "WARDEN ENRAGED - attacks 25% sooner" or "Keep moving. Dodge the marked areas.",370,148,570)
    elseif e.phase=="field" then
      text(g,"Gate to the east. Explore either loop and return before evacuation.",32,117,840)
    end
  end
  local actions=e:actions()
  if #actions==0 then return end
  UI.setColor(C.colors.background,0.70); love.graphics.rectangle("fill",0,0,1280,720)
  UI.panel(310,118,660,520,nil,true)
  local title,body
  if e.phase=="setup" then
    title="WEATHERBOUND - EXPEDITION"
    body="Authored skeleton / Stage A\nThree 180-second fronts, two shelters and three placeholder wardens.\nFollow the main path or explore the two loops in each sector.\n\nContinue restarts the current front or restores a shelter.\nStarting replaces only the expedition checkpoint; legacy runs stay separate."
  elseif e.phase=="shelter" then
    title=e.departConfirm and "LEAVE THIS SECTOR?" or "SHELTER "..r.front.." - GATE CLEARED"
    body=e.departConfirm and "The previous sector closes when you depart.\nIts branches cannot be revisited.\n\nNo landmark rewards are implemented in this skeleton.\nHealth and Ward carry into the next front." or
      "The expedition is paused. Waiting grants no recovery.\nGate recovery: 15% maximum Vitality, applied once.\n\nNext forecast: "..r.weather[r.front+1].."\nShops and weapon rewards are not yet available."
  elseif e.phase=="result" then
    title=r.result.won and "EXPEDITION COMPLETE" or "EXPEDITION ENDED"
    body=r.result.cause.."\nActive time: "..string.format("%.1f",r.activeTime/60).." minutes\nSeed: "..r.seed.."\n\nThis skeleton grants no account power or legacy rewards."
  else
    title="EXPEDITION PAUSED"
    body="All simulation is stopped.\nContinue rolls back to the original start of this front.\nProgress made after that checkpoint is not retained.\n\nThe expedition uses its own save file."
  end
  text(g,title,342,145,596,"medium",C.colors.teal)
  text(g,body,342,195,596)
  local labels={start="START EXPEDITION",continue="CONTINUE EXPEDITION",seed="SEED: "..e.seed.."  (type digits / confirm +1)",title="RETURN TO TITLE",resume="RESUME",save="SAVE CHECKPOINT",depart="DEPART SHELTER",confirm="CLOSE SECTOR AND DEPART",cancel="STAY IN SHELTER"}
  for i,id in ipairs(actions) do
    local y=388+(i-1)*52
    UI.button("exp_"..id,350,y,580,42,labels[id],true,g.buttons,i==e.focus and C.colors.teal or C.colors.brass)
    if i==e.focus then text(g,">",328,y+10,20,"normal",C.colors.teal) end
  end
  if e.error then text(g,e.error,342,320,596,"small",C.colors.danger)
  elseif e.notice then text(g,e.notice,342,346,596,"small",C.colors.teal) end
end

return View
