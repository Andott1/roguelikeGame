local Game=require("src.game")
local Save=require("src.save")
local Data=require("src.data")
local Formula=require("src.formula")
local Forge=require("src.forge")
local U=require("src.util")

local T={}
local function newGame()
  local g=setmetatable({profile=Save.defaults(),
    setup={weaver=1,arena=1,temper=0,mode="standard",contract=1,blueprint="storm"},
    audio={play=function() end},scale=1,offsetX=0,offsetY=0,worldScale=2,worldOffsetX=0,worldOffsetY=0},Game)
  g:newRun()
  return g
end
local function eq(actual,expected,message)
  assert(actual==expected,(message or "Mismatch")..": "..tostring(actual).." ~= "..tostring(expected))
end
local function near(actual,expected)
  assert(math.abs(actual-expected)<0.00001,"Numeric mismatch")
end
local cases={}
local function test(name,fn) cases[#cases+1]={name,fn} end

test("death wins over pickups, wave completion, and repeated endRun",function()
  local g=newGame(); local c=g.combat; local p=g.run.player
  p.hp=1; p.ward=0; p.wardDelay=10; p.invuln=0; p.xp=11
  c.timeLeft=0.001; g.run.foci[1].cooldown=99
  c:spawnEnemy("ashling",p.x,p.y,false)
  c.pickups={{x=p.x,y=p.y,value=100,life=30}}
  c:update(1/60)
  eq(g.state,"result"); eq(g.result.won,false); eq(g.levelChoices,nil)
  eq(g.run.player.level,1); eq(g.combat.active,false); eq(Save.loadRun(),nil)
  local reward=g.profile.emberThread
  g:endRun(true,"duplicate"); c:collectAether(100); c:checkWaveEnd(1)
  eq(g.profile.emberThread,reward); eq(g.profile.stats.wins,0); eq(g.state,"result")
end)

test("triggered kills grant one reward including boss Seals",function()
  for _,boss in ipairs({false,true}) do
    local g=newGame(); local c=g.combat; local e
    if boss then c:spawnBoss(); e=c.boss else e=c:spawnEnemy("ashling",640,360,false) end
    e.hp=15
    local f=Formula.compile({"pulse","on_hit","storm"},Data.foci.coil,{})
    c:damageEnemy(e,f.damage,1,nil,600,360,f)
    c:killEnemy(e,1,f)
    eq(c.stats.kills,1); eq(#c.pickups,boss and 35 or 1); eq(g.run.seals,boss and 1 or 0)
  end
end)

test("burn and corrosion expire without external reapplication",function()
  for _,element in ipairs({"ember","acid"}) do
    local g=newGame(); local c=g.combat
    local e=c:spawnEnemy("ashling",900,500,false)
    e.hp=10000; e.maxHp=10000; e.speed=0
    c:damageEnemy(e,1,1,element,640,360,{suppressElement=true,suppressTrigger=true})
    for _=1,360 do c:updateEnemies(1/60) end
    local health=e.hp
    for _=1,180 do c:updateEnemies(1/60) end
    eq(e.hp,health,"DoT continued after expiry")
    c:damageEnemy(e,1,1,element,640,360,{suppressElement=true,suppressTrigger=true})
    assert((element=="ember" and e.burning or e.acidTime)>0,"External hit must reapply status")
  end
end)

test("every earned Insight is chosen before Forge opens",function()
  local g=newGame(); local c=g.combat; local p=g.run.player
  p.xp=11; c.timeLeft=0
  c:collectAether(1); local first=g.levelChoices
  c:collectAether(p.xpNext)
  eq(p.level,3); eq(g.run.pendingInsights,2); eq(g.levelChoices,first)
  c:checkWaveEnd(0); eq(g.state,"levelup")
  g:chooseLevel(1); eq(g.state,"levelup"); eq(g.run.pendingInsights,1)
  g:chooseLevel(1); eq(g.state,"forge"); eq(g.run.pendingInsights,0)
  eq(Save.loadRun().phase,"forge")
end)

test("large XP pickups queue every threshold",function()
  local g=newGame(); local p=g.run.player
  g.combat:collectAether(200)
  assert(g.run.pendingInsights>1 and p.xp<p.xpNext)
  local earned=p.level-1; local choices=0
  while g.state=="levelup" do g:chooseLevel(1); choices=choices+1 end
  eq(choices,earned); eq(g.state,"combat")
end)

test("wave and result totals count each event once",function()
  local g=newGame(); local c=g.combat
  c.stats.kills=10; c.stats.damage=100
  g:openForge(c); g:openForge(c)
  eq(g.run.stats.kills,10)
  g:startNextWave(); eq(c.stats.kills,0)
  c.stats.kills=20; c.stats.damage=200; g:openForge(c)
  eq(g.run.stats.kills,30); eq(g.run.stats.damage,300)
  g:startNextWave(); c.stats.kills=4; c.stats.damage=40
  g:endRun(false,"test")
  eq(g.result.kills,34); eq(g.result.damage,340)
end)

test("combat checkpoint rolls back gains without skipping or healing",function()
  local g=newGame(); g.run.wave=4; g.run.player.hp=73; g.run.player.ward=3
  g:startNextWave()
  local initial=U.copy(g.checkpoint)
  local expectedRandom=love.math.random()
  g.run.bank=999; g.run.seals=8; g.run.player.hp=12; g.run.stats.kills=88
  g.combat.timeLeft=12
  g.combat.materials:deposit(600,360,"acid",1,"enemy",20)
  g.checkpoint.map={interactables={{type="door",open=false}},hazards={{x=480,y=324,w=96,h=32}}}
  g.state="pause"; g:saveAndReturnToTitle(); eq(g.state,"title")
  g:continueRun()
  eq(g.state,"combat"); eq(g.run.wave,5); eq(g.combat.timeLeft,60)
  eq(g.run.bank,initial.run.bank); eq(g.run.seals,initial.run.seals)
  eq(g.run.player.hp,73); eq(g.run.player.ward,initial.run.player.ward)
  eq(g.run.stats.kills,initial.run.stats.kills)
  eq(#g.combat.map.interactables,0,"Old checkpoint fixtures must not return")
  eq(#g.combat.map.hazards,0,"Old checkpoint hazards must not return")
  near(love.math.random(),expectedRandom)
  local restored=g.combat.materials:getCell(600,360,false)
  local old=initial.materials.cells[g.combat.materials:index(30,18)]
  eq(restored and restored.acid or 0,old and old.acid or 0)
  g:saveAndReturnToTitle(); g:continueRun()
  eq(g.run.player.ward,initial.run.player.ward,"Continue must not refill Ward")
end)

test("Forge edits and unlocked offers survive a round trip",function()
  local g=newGame(); g:openForge(g.combat); local f=g.forge
  g.run.bank=200
  f:buy(1); f:toggleLock(2); f:sellRune(1)
  local expected=U.copy(g.run); local rng=love.math.getRandomState()
  local nextRoll=love.math.random()
  g:continueRun()
  eq(g.state,"forge"); eq(g.run.bank,expected.bank); eq(#g.run.inventory,#expected.inventory)
  for i,offer in ipairs(expected.shopOffers) do
    eq(g.run.shopOffers[i].id,offer.id); eq(g.run.shopOffers[i].locked,offer.locked)
  end
  near(love.math.random(),nextRoll)
  local wave=g.run.wave; g:startNextWave(); eq(g.run.wave,wave+1)
  assert(rng~=nil)
end)

test("legacy untagged saves restart rather than skip their Surge",function()
  local g=newGame(); g.run.wave=5; Save.writeRun(g.run)
  g:continueRun(); eq(g.state,"combat"); eq(g.run.wave,5)
end)

test("failed checkpoint write leaves the player in pause",function()
  local g=newGame(); local write=Save.writeRun
  Save.writeRun=function() return false,"disk full" end
  g.state="pause"; g:saveAndReturnToTitle()
  Save.writeRun=write
  eq(g.state,"pause"); assert(g.saveError:find("disk full",1,true))
end)

test("Masterwork persists through edits, saves and next wave",function()
  local g=newGame(); local f=g.run.foci[1]
  f.runes={{id="storm",rank=4},{id="needle",rank=4}}
  g.run.principles.conduction=true; g.run.evidence.storm=true; g.run.seals=2
  g.combat:refreshFoci(); local base=f.compiled.damage; local heat=f.compiled.strain
  g:openForge(g.combat); g.forge:evolveSelected()
  near(f.compiled.damage,base*1.45); near(f.compiled.strain,heat*0.82)
  g.forge:evolveSelected(); eq(g.run.seals,1)
  g.combat:refreshFoci(); near(f.compiled.damage,base*1.45)
  g:continueRun(); near(g.run.foci[1].compiled.damage,base*1.45)
  g:startNextWave(); near(g.run.foci[1].compiled.damage,base*1.45)
end)

test("undo and redo include reroll cost, counter and RNG",function()
  local g=newGame(); g:openForge(g.combat); local f=g.forge; g.run.bank=100
  f:sellRune(1); local bank=g.run.bank; local rng=love.math.getRandomState()
  f:reroll(); local paid=g.run.bank; local offers=U.copy(g.run.shopOffers)
  f:restore(table.remove(f.undo),f.redo)
  eq(g.run.bank,bank); eq(g.run.rerolls,0); eq(love.math.getRandomState(),rng)
  f:restore(table.remove(f.redo),f.undo)
  eq(g.run.bank,paid); eq(g.run.rerolls,1)
  for i,offer in ipairs(offers) do eq(g.run.shopOffers[i].id,offer.id) end
  f:restore(table.remove(f.undo),f.redo); f:restore(table.remove(f.undo),f.redo)
  eq(g.run.bank,100); eq(#g.run.inventory,3)
end)

test("Forge preview and nested lock buttons do not leave or buy",function()
  local g=newGame(); g:openForge(g.combat); local f=g.forge
  f.buttons={preview={x=0,y=0,w=30,h=30,enabled=true}}
  f:mousepressed(10,10,1); eq(g.state,"forge"); eq(f.testOn,false)
  g.run.bank=100
  f.buttons={["shop:1"]={x=0,y=0,w=100,h=100,enabled=true},["lock:1"]={x=20,y=20,w=30,h=30,enabled=true}}
  f:mousepressed(25,25,1); eq(g.run.bank,100); eq(g.run.shopOffers[1].locked,true)
end)

test("Test Chamber leaves progression and the real checkpoint alone",function()
  local g=newGame(); local profile=U.copy(g.profile); local saved=Save.loadRun()
  g:openTestChamber()
  eq(g.profile.stats.runs,profile.stats.runs)
  local focus=g.run.foci[1]; focus.runes={{id="storm",rank=4},{id="needle",rank=4}}
  g.combat:refreshFoci(); g.forge:evolveSelected()
  eq(g.profile.codex.masterworks.storm_needle,nil)
  eq(Save.loadRun().run.bank,saved.run.bank)
  eq(Save.loadRun().phase,saved.phase)
end)

function T.run()
  local previous=Save.useMemory({})
  local rng=love.math.getRandomState()
  local keyboard,joystick,mouse=love.keyboard.isDown,love.joystick.getJoysticks,love.mouse.getPosition
  love.keyboard.isDown=function() return false end
  love.joystick.getJoysticks=function() return {} end
  love.mouse.getPosition=function() return 640,360 end
  local ok,err=xpcall(function()
    for _,case in ipairs(cases) do
      love.math.setRandomSeed(12345)
      local passed,reason=xpcall(case[2],debug.traceback)
      assert(passed,case[1].."\n"..tostring(reason))
      print("INTEGRITY_PASS "..case[1])
    end
  end,debug.traceback)
  Save.useMemory(previous); love.math.setRandomState(rng)
  love.keyboard.isDown=keyboard; love.joystick.getJoysticks=joystick; love.mouse.getPosition=mouse
  assert(ok,err)
  print("CINDERWEAVE_INTEGRITY_PASS "..#cases.." cases")
end
return T
