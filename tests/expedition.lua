local E=require("src.expedition")
local Map=require("src.expedition_map")
local D=require("src.data").expedition
local Save=require("src.save")
local U=require("src.util")
local T={}
local cases={}
local function test(name,fn) cases[#cases+1]={name,fn} end
local function eq(a,b) assert(a==b,tostring(a).." ~= "..tostring(b)) end
local function near(a,b) assert(math.abs(a-b)<0.001,tostring(a).." ~= "..tostring(b)) end
local function new(seed)
  local e=E.new({state="expedition"})
  assert(e:start(seed or 1729)); return e
end
local function boss(e)
  e:beginBoss(); e:update(2.1,{x=0,y=0}); eq(e.phase,"boss")
end

test("full three-front run through real timers and auto-shot boss kills",function()
  local e=new()
  for front=1,3 do
    eq(e.run.front,front)
    local ox=Map.offset(front)
    -- Walk the direct route under the real 180-second clock; no skip/debug kill.
    while e.phase=="field" do
      e:update(1/60,{x=e.run.player.x<ox+D.map.entry.x and 1 or 0,y=0})
    end
    eq(e.phase,"evacuation"); assert(e.run.player.x>ox+5600)
    local hp=e.run.player.hp
    while e.phase=="evacuation" or e.phase=="intro" do e:update(1/60,{x=0,y=0}) end
    near(e.run.player.hp,hp)
    local elapsed=0
    while e.phase=="boss" and elapsed<120 do
      elapsed=elapsed+1/60
      local b,p=e.run.boss,e.run.player
      -- Follow a circular route inside the arena, staying in Needle range.
      local angle=elapsed*1.05
      local tx,ty=b.x+170*math.cos(angle),b.y+170*math.sin(angle)
      local mx,my=U.normalize(tx-p.x,ty-p.y)
      e:update(1/60,{x=mx,y=my})
    end
    assert(e.phase~="boss","Boss did not finish within 120 seconds")
    assert(e.run.player.hp>0,"Route bot died")
    eq(e.run.cleared[front],true)
    if front<3 then eq(e.phase,"shelter"); assert(e:depart()) else eq(e.phase,"result"); eq(e.run.result.won,true) end
  end
  assert(e.run.activeTime>700 and e.run.activeTime<950)
  print("EXPEDITION_FULL_RUN_SECONDS "..string.format("%.2f",e.run.activeTime))
  assert(not E.valid(Save.loadExpedition()),"Victory left a resumable save")
end)

test("authored main and both branches are walkable in every sector",function()
  for front=1,3 do
    for _,route in ipairs({{{5712,1800}},{{1120,1800},{1120,352},{4384,352},{4384,1800},{5712,1800}},
      {{2016,1800},{2016,3336},{5088,3336},{5088,1800},{5712,1800}}}) do
      local p={x=Map.offset(front)+256,y=1800}
      for _,point in ipairs(route) do
        local tx,ty=Map.offset(front)+point[1],point[2]
        local steps=math.ceil(U.length(tx-p.x,ty-p.y)/3)
        local dx,dy=(tx-p.x)/steps,(ty-p.y)/steps
        for _=1,steps do Map.move(front,p,dx,dy); assert(Map.walkable(front,p.x,p.y)) end
        near(p.x,tx); near(p.y,ty)
      end
    end
  end
  local p={x=256,y=1800}; Map.move(1,p,0,-2000)
  assert(p.y>=1716,"Movement tunnelled through the corridor wall")
  assert(not Map.walkable(2,256,1800),"Prior sector accessible after departure")
end)

test("death beats evacuation boundary and lethal simultaneous boss hit",function()
  local e=new(); e.run.fieldTime=180; e.run.player.hp=0; e:update(1/60,{})
  eq(e.phase,"result"); eq(e.run.result.won,false)
  e=new(); boss(e)
  local r=e.run
  r.player.hp=1; r.player.ward=0; r.boss.hp=1
  r.telegraphs={{kind="circle",x=r.player.x,y=r.player.y,radius=66,time=0}}
  r.projectiles={{x=r.boss.x,y=r.boss.y,vx=0,vy=0,life=1}}
  e:update(1/60,{})
  eq(e.phase,"result"); eq(r.cleared[1],nil); eq(r.result.won,false)
  e:finish(true,"duplicate"); eq(r.result.won,false)
end)

test("pause and shelter freeze every clock and recovery",function()
  local e=new(); boss(e)
  e.paused=true
  local elapsed,hp,ward,attack=e.run.activeTime,e.run.player.hp,e.run.player.ward,e.run.boss.clock
  e:update(30,{x=1}); near(e.run.activeTime,elapsed); near(e.run.boss.clock,attack)
  e:damage(100); near(e.run.player.hp,hp)
  e.paused=false; e.run.player.hp=50; e.run.player.ward=3
  e:clearBoss(); near(e.run.player.hp,65); e:clearBoss(); near(e.run.player.hp,65)
  elapsed=e.run.activeTime; e:update(30,{x=1}); near(e.run.activeTime,elapsed); near(e.run.player.ward,3)
  assert(e:depart()); near(e.run.player.hp,65); near(e.run.player.ward,3)
end)

test("front rollback and serialized shelter restore preserve isolation",function()
  Save.writeRun({sentinel="legacy"}); local profile=Save.defaults(); profile.emberThread=777; Save.writeProfile(profile)
  local e=new(); e:update(10,{x=1}); e.run.aether=99; e.run.siteState.used=true
  assert(e:leave()); local restored=E.new({}); assert(restored:continue())
  eq(restored.phase,"field"); eq(restored.run.fieldTime,0); eq(restored.run.aether,0); eq(restored.run.siteState.used,nil)
  near(restored.run.player.x,256)
  boss(restored); restored.run.aether=35; restored.run.siteState.used=true; restored.run.player.hp=60
  restored:clearBoss()
  local copy=E.new({}); assert(copy:continue()); eq(copy.phase,"shelter")
  near(copy.run.player.hp,75); eq(copy.run.aether,35); eq(copy.run.siteState.used,true)
  eq(copy.run.weatherRng,restored.run.weatherRng)
  copy:finish(false,"test"); eq(Save.loadRun().sentinel,"legacy"); eq(Save.loadProfile().emberThread,777)
end)

test("failed checkpoint writes retain setup, shelter and terminal state",function()
  local e=new(); boss(e); e:clearBoss()
  local write=Save.writeExpedition
  Save.writeExpedition=function() return false,"disk full" end
  local ok,err=pcall(function()
    assert(not e:depart()); eq(e.phase,"shelter"); eq(e.run.front,1); eq(e.run.closed[1],nil)
    assert(not e:leave()); assert(e.error)
    local fresh=E.new({}); assert(not fresh:start(1)); eq(fresh.phase,"setup")
    e:finish(false,"test"); eq(e.phase,"result"); assert(not e:leave())
    local Game=require("src.game")
    local game=setmetatable({state="expedition",expedition=e},Game)
    eq(game:shutdown(),true); eq(e.paused,true)
  end)
  Save.writeExpedition=write
  assert(ok,err)
  assert(e:saveCheckpoint()); assert(not E.valid(Save.loadExpedition()))
end)

test("bad and incompatible saves reject without changing current state",function()
  local e=new(); local good=Save.loadExpedition()
  local edits={function(s) s.rulesVersion="future" end,function(s) s.run.player.hp=-1 end,
    function(s) s.run.front=9 end,function(s) s.run.weather={"Rainstorm","Rainstorm","Heatwave"} end,
    function(s) s.run.player.x=-999 end,function(s) s.run.fieldTime=12 end,
    function(s) s.run.phase="shelter"; s.phase="shelter" end}
  for _,edit in ipairs(edits) do
    local changed=U.copy(good); edit(changed); Save.writeExpedition(changed)
    assert(not e:continue()); eq(e.run.front,1); eq(e.phase,"field")
  end
end)

test("seed corpus and global cosmetic RNG leave forecasts reproducible",function()
  local orders={}
  for seed=0,99 do
    local a=new(seed)
    for _=1,10 do love.math.random() end
    local b=new(seed)
    eq(table.concat(a.run.weather,"/"),table.concat(b.run.weather,"/"))
    eq(a.run.weatherRng,b.run.weatherRng)
    orders[table.concat(a.run.weather,"/")]=true
  end
  local count=0; for _ in pairs(orders) do count=count+1 end; eq(count,6)
end)

test("controller menus, departure confirmation and stale clicks",function()
  local e=E.new({state="expedition"}); e:gamepadpressed("a"); eq(e.phase,"field")
  e:gamepadpressed("start"); eq(e.paused,true)
  e:gamepadpressed("a"); eq(e.paused,false)
  boss(e); e:clearBoss()
  e:gamepadpressed("a"); eq(e.departConfirm,true); eq(e.run.front,1)
  e:gamepadpressed("b"); eq(e.departConfirm,false)
  e:action("confirm"); eq(e.run.front,1)
  e:gamepadpressed("a"); e:gamepadpressed("a"); eq(e.run.front,2)
  e:action("confirm"); eq(e.run.front,2)
  local setup=E.new({}); setup.focus=3
  setup:keypressed("4"); setup:keypressed("2"); eq(setup.seed,42)
  setup:keypressed("backspace"); eq(setup.seed,4)
end)

test("fixed-step grouping and evacuation cleanup",function()
  local a,b=new(),new()
  for _=1,600 do a:update(1/60,{x=1}) end
  for _=1,100 do b:update(0.1,{x=1}) end
  near(a.run.player.x,b.run.player.x); near(a.run.fieldTime,b.run.fieldTime)
  a.run.phase="evacuation"; a.phase="evacuation"; a.run.phaseTime=14.99
  a.run.projectiles={{x=0}}; a.run.telegraphs={{time=0}}
  local hp=a.run.player.hp
  a:update(1/60,{})
  eq(a.phase,"intro"); eq(#a.run.projectiles,0); eq(#a.run.telegraphs,0)
  near(a.run.player.hp,hp); near(a.run.player.x,D.map.entry.x)
end)

function T.run()
  local previous=Save.useMemory({})
  local ok,err=pcall(function()
    for _,case in ipairs(cases) do case[2](); print("EXPEDITION_PASS "..case[1]) end
  end)
  Save.useMemory(previous)
  assert(ok,err)
  print("CINDERWEAVE_EXPEDITION_PASS "..#cases.." cases")
end
return T
