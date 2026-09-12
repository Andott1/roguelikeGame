local Game=require("src.game")
local Save=require("src.save")
local D=require("src.data")
local F=require("src.formula")
local Materials=require("src.materials")
local U=require("src.util")
local T={}
local cases={}
local function test(name,fn) cases[#cases+1]={name,fn} end
local function near(a,b) assert(math.abs(a-b)<0.0001,tostring(a).." ~= "..tostring(b)) end
local function game(weaver)
  local _,wi=U.contains(D.weaverOrder,weaver or "mara")
  local g=setmetatable({profile=Save.defaults(),setup={weaver=wi,arena=2,temper=0,mode="standard",contract=1,blueprint="storm"},audio={play=function() end,update=function() end},scale=1,offsetX=0,offsetY=0,worldScale=2,worldOffsetX=0,worldOffsetY=0},Game)
  g:newRun();g.combat.materials=Materials.new();g.combat.enemies={}
  g.run.player.invuln=0;g.run.player.ward=0;g.run.player.aimX=g.run.player.x+200;g.run.player.aimY=g.run.player.y
  return g
end
local function equip(g,id,entries)
  local runes={};for _,e in ipairs(entries) do runes[#runes+1]=type(e)=="table" and U.copy(e) or {id=e,rank=1} end
  g.run.foci={{id=id,runes=runes,mana=D.foci[id].reservoir,strain=0,cooldown=0}}
  g.combat:refreshFoci();assert(g.run.foci[1].compiled.valid,table.concat(g.run.foci[1].compiled.errors,"; "));return g.run.foci[1]
end
local function enemy(g,offset)
  local p=g.run.player;local e=g.combat:spawnEnemy("ashling",p.x+(offset or 60),p.y,false);e.hp=10000;e.maxHp=10000;e.speed=0;return e
end
local function step(g,seconds)
  local c=g.combat
  for _=1,math.floor(seconds*60) do c.elapsed=c.elapsed+1/60;c:updateSpells(1/60);c:updateProjectiles(1/60) end
end
local function castHit(g,element,e)
  local c=F.compileProgram({element,"needle"},D.foci.surveyor,g.run.player.stats).program[1].cast
  c.ledger={remaining=64,total=1};c.eventUsed={}
  g.combat:damageEnemy(e,c.damage,1,c.element,g.run.player.x,g.run.player.y,c)
end

test("basic owned fields safe; enemy Acid cannot be relabeled by player Fire or Water",function()
  for _,material in ipairs({"fire","acid"}) do
    local g=game();local p=g.run.player;g.combat.materials:deposit(p.x,p.y,material,1,"player",0)
    for _=1,30 do g.combat.materials:update(0.1,function(...) g.combat:fieldDamage(...) end) end
    near(p.hp,p.maxHp)
    g.combat.materials:deposit(p.x,p.y,"acid",1,"enemy",0)
    g.combat.materials:deposit(p.x,p.y,"fire",1,"player",0)
    g.combat.materials:deposit(p.x,p.y,"water",1,"player",0)
    for _=1,20 do p.invuln=0;g.combat.materials:update(0.1,function(...) g.combat:fieldDamage(...) end) end
    assert(p.hp<p.maxHp,"Enemy Acid was incorrectly made safe")
  end
end)

test("all seven ordinary hits work without automatic deposits",function()
  for _,id in ipairs({"ember","brine","force","wind","frost","storm","acid"}) do
    local g=game();local e=enemy(g);castHit(g,id,e)
    assert(e.hp<e.maxHp,id.." did not deal damage")
    assert(next(g.combat.materials.cells)==nil,id.." secretly created a pool")
  end
end)

test("Field is explicit and Dangerous is opt-in",function()
  for _,risk in ipairs({false,true}) do
    local g=game();local f=equip(g,"mortar_reliquary",risk and {"dangerous","acid","field"} or {"acid","field"});local e=enemy(g,10)
    g.combat:castFocus(f,1,e);step(g,0.6)
    assert(e.hp<e.maxHp);assert((g.run.player.hp<g.run.player.maxHp)==risk)
    assert(#g.combat.spellFields==1)
  end
end)

test("Water extinguishes, Lightning arcs twice, Ice requires buildup and Earth consumes freeze",function()
  local g=game();local e=enemy(g);local others={enemy(g,80),enemy(g,100),enemy(g,120)}
  castHit(g,"ember",e);assert(e.burning>0);castHit(g,"brine",e);near(e.burning,0)
  castHit(g,"storm",e);local hits=0;for _,o in ipairs(others) do if o.hp<o.maxHp then hits=hits+1 end end;near(hits,2)
  castHit(g,"frost",e);near(e.frozen,0);castHit(g,"frost",e);assert(e.frozen>0)
  castHit(g,"force",e);near(e.frozen,0)
end)

test("multicast scopes differ and discrete counts do not scale with rank",function()
  local a=F.compileProgram({"ember","double_cast","needle","pulse"},D.foci.surveyor,{})
  local b=F.compileProgram({"double_cast","ember","needle","frost","pulse"},D.foci.surveyor,{})
  assert(a.valid and b.valid);assert(a.program[1].children[2].cast.element=="ember");assert(b.program[1].children[2].cast.element=="frost")
  local c=F.compileProgram({{id="split",rank=4},"needle"},D.foci.surveyor,{})
  near(c.projectileCount,3)
end)

test("nested hit handlers execute once and preserve kill rewards",function()
  local g=game();local f=equip(g,"surveyor",{"needle","on_hit","pulse","on_hit","force","pulse"});local e=enemy(g,35)
  e.hp=20;g.combat:castFocus(f,1,e);step(g,1)
  near(g.combat.stats.kills,1);near(#g.combat.pickups,1)
  assert(#g.combat.spellTrace>=3)
end)

test("End Group permits independent hit and expiry handlers",function()
  local c=F.compileProgram({"needle","on_hit","ember","pulse","end_group","on_expire","frost","pulse"},D.foci.surveyor,{})
  assert(c.valid,table.concat(c.errors,";"));near(#c.program[1].cast.handlers,2)
  assert(c.program[1].cast.handlers[1].child.cast.element=="ember")
  assert(c.program[1].cast.handlers[2].child.cast.element=="frost")
end)

test("Delay and Echo schedule bounded paid casts; pause and wave exit do not advance them",function()
  local g=game();local f=equip(g,"mirror",{"delay","needle"});local e=enemy(g)
  assert(f.compiled.mana>=12)
  g.combat:castFocus(f,1,e);near(#g.combat.projectiles,0)
  g.state="pause";g:update(0.5);near(g.combat.elapsed,0)
  step(g,1.5);assert(e.hp<e.maxHp);assert(#g.combat.spellQueue==0)
  g.combat:castFocus(f,1,e);g.combat:startWave(2);near(#g.combat.spellQueue,0)
end)

test("Summon executes from helper location and Totem supplies two additional casts",function()
  for _,id in ipairs({"surveyor","choir"}) do
    local g=game("pell");local f=equip(g,id,{"familiar","needle"});local e=enemy(g,60)
    g.combat:castFocus(f,1,e);near(#g.combat.helpers,1);step(g,6)
    near(e.maxHp-e.hp,12*1.25*(id=="choir" and 6 or 4));near(#g.combat.helpers,0)
  end
end)

test("depth and execution budgets reject runaway programs",function()
  local fd=U.copy(D.foci.choir);fd.capacity=48
  assert(not F.compileProgram({"familiar","familiar","familiar","needle"},fd,{}).valid)
  assert(not F.compileProgram({"needle","on_hit","needle","on_hit","needle","on_hit","needle","on_hit","needle"},fd,{}).valid)
  assert(not F.compileProgram({"double_cast","needle"},fd,{}).valid)
  assert(not F.compileProgram({"dangerous","needle"},fd,{}).valid)
end)

test("all Weaver starters work and persistent rules survive a different Focus",function()
  for _,id in ipairs(D.weaverOrder) do
    local g=game(id);local w=D.weavers[id];assert(g.run.foci[1].compiled.valid,id)
    local other=w.focus=="surveyor" and "mortar_reliquary" or "surveyor"
    equip(g,other,w.runes)
  end
  local g=game("mara");local a=equip(g,"surveyor",{"seek","needle"}).compiled
  local b=F.compileProgram({"seek","needle"},D.foci.surveyor,{})
  assert(a.mana<b.mana)
  local v=game("vey");v.run.player.ward=v.run.player.maxWard
  local f=equip(v,"surveyor",{"ward","needle"});local e=enemy(v);v.combat:castFocus(f,1,e);assert(v.run.player.spellCharge>0)
end)

test("Masterwork affects executed damage as well as the summary",function()
  local g=game();local f=equip(g,"surveyor",{{id="storm",rank=4},{id="needle",rank=4}})
  f.masterwork="storm_needle";g.combat:refreshFoci();local e=enemy(g)
  local expected=f.compiled.damage;g.combat:castFocus(f,1,e);step(g,0.5);near(e.maxHp-e.hp,expected)
end)

test("new namespace preserves old saves; delayed work is not replayed across checkpoint rollback",function()
  local store={['run.lua']='return {legacy=true}'};local old=Save.useMemory(store)
  local g=game();equip(g,"mirror",{"delay","needle"});g:captureCheckpoint("combat_start");g:saveCheckpoint()
  g.combat:castFocus(g.run.foci[1],1,enemy(g));g:continueRun()
  near(#g.combat.spellQueue,0);assert(store['run.lua']=='return {legacy=true}');assert(store['arena-v2.lua'])
  Save.useMemory(old)
end)

test("group copy is transactional; free boundaries do not become sellable Runes",function()
  local g=game();g:openForge(g.combat);local f=g.forge;f.selectedSlot=1
  local n=#g.run.foci[1].runes;f:copySpell();near(#g.run.foci[1].runes,n)
  f:editBoundary();local satchel=#g.run.inventory;f:removeRune(2);near(#g.run.inventory,satchel)
end)

test("shop prices, held content exclusion and lab preview isolation",function()
  local g=game();g:openForge(g.combat);local f=g.forge
  assert(g.run.shopOffers[1].id=="needle" and g.run.shopOffers[1].price<=g.run.bank)
  for _=1,40 do local o=f:makeOffer(2,"focus");assert(o.id~="coil" and o.id~="maw" and o.id~="orrery") end
  local bank=g.run.bank;local saved=Save.loadRun();local rng=love.math.getRandomState();f:runSpellTest()
  near(g.run.bank,bank);assert(love.math.getRandomState()==rng);near(Save.loadRun().run.bank,saved.run.bank)
  f.buttons={test_cast={x=0,y=0,w=40,h=30,enabled=true}};f:gamepadpressed("a");assert(f.labTrace)
end)

test("each Focus has a measurable role on two compatible programs",function()
  local roles={
    needle_engine={{"ember","needle"},{"frost","needle"}},
    surveyor={{"force","needle"},{"storm","beam"}},
    bell={{"wind","pulse"},{"frost","pulse"}},
    mortar_reliquary={{"acid","field"},{"ember","mortar"}},
    shield={{"ward"},{"ward","pulse"}},
    choir={{"familiar","needle"},{"familiar","frost","pulse"}},
    mirror={{"ember","needle"},{"brine","needle","on_hit","storm","pulse"}},
  }
  for _,id in ipairs(D.focusOrder) do
    for pattern,spell in ipairs(roles[id]) do
      local results={}
      local original=D.foci[id]
      for variant=1,2 do
        local fd=U.copy(original)
        if variant==2 then
          if id=="needle_engine" then fd.interval=1.1 end
          fd.reachMultiplier=1;fd.areaMultiplier=1;fd.remoteArea=1;fd.wardMultiplier=1;fd.summonCasts=4;fd.echoCount=1
        end
        D.foci[id]=fd
        local g=game();local f=equip(g,id,spell)
        local offset=id=="surveyor" and 530 or id=="bell" and 102 or id=="mortar_reliquary" and 150 or 60
        local target=enemy(g,offset)
        if id=="mortar_reliquary" then enemy(g,pattern==1 and 235 or 205) end
        if id=="shield" then g.run.player.ward=0 end
        g.run.player.aimX=target.x;g.run.player.aimY=target.y
        if id=="needle_engine" then
          for _=1,120 do g.combat.elapsed=g.combat.elapsed+1/60;g.combat:updateFoci(1/60);g.combat:updateSpells(1/60);g.combat:updateProjectiles(1/60) end
        else g.combat:castFocus(f,1,target);step(g,6) end
        results[variant]=id=="shield" and g.run.player.ward or g.combat.stats.damage
      end
      D.foci[id]=original
      assert(results[1]>results[2],id.." has no measurable role on program "..pattern)
      print(string.format("ROLE_COMPARISON %s program=%d active=%.2f passive-disabled=%.2f",original.name,pattern,results[1],results[2]))
    end
  end
end)

test("six active Foci keep projectiles, queues, helpers and fields within global budgets",function()
  local g=game();local programs={{"ember","needle"},{"brine","needle","on_hit","storm","pulse"},{"wind","pulse"},{"acid","field"},{"familiar","needle"},{"delay","needle"}}
  g.run.foci={}
  for i,id in ipairs({"needle_engine","surveyor","bell","mortar_reliquary","choir","mirror"}) do
    local runes={};for _,r in ipairs(programs[i]) do runes[#runes+1]={id=r,rank=1} end
    g.run.foci[i]={id=id,runes=runes,mana=D.foci[id].reservoir,strain=0,cooldown=0}
  end
  g.combat:refreshFoci();enemy(g,70);enemy(g,100);enemy(g,130)
  for _=1,1200 do
    local c=g.combat;c.elapsed=c.elapsed+1/60;c:updateFoci(1/60);c:updateSpells(1/60);c:updateProjectiles(1/60);c:updateTelegraphs(1/60)
    assert(#c.projectiles<=720 and #c.spellQueue<=256 and #c.helpers<=24 and #c.spellFields<=96)
    for _,f in ipairs(g.run.foci) do assert(f.mana>=0 and f.mana<=D.foci[f.id].reservoir) end
  end
  assert(g.combat.stats.damage>0)
  g:endRun(false,"test");near(#g.combat.spellQueue,0);near(#g.combat.helpers,0);near(#g.combat.spellFields,0)
end)

test("existing future work counts toward the queue cap and expiry is not a collision event",function()
  local g=game();local f=equip(g,"surveyor",{"delay","needle"});local e=enemy(g)
  local ctx={x=g.run.player.x,y=g.run.player.y,tx=e.x,ty=e.y,index=1,target=e,ledger={remaining=64,total=1}}
  for _=1,256 do g.combat:scheduleSpell(f.compiled.program[1],ctx,2) end
  g.combat:scheduleSpell(f.compiled.program[1],ctx,1);near(#g.combat.spellQueue,256)
  g.combat.elapsed=2;g.combat:updateSpells(0);assert(#g.combat.spellQueue<=256)
  local other=game();local carrier=equip(other,"surveyor",{"needle","on_expire","pulse"});local target=enemy(other,40)
  other.combat:castFocus(carrier,1,target);step(other,1)
  near(target.maxHp-target.hp,12)
end)

test("unsupported scopes fail visibly and free boundaries cannot mint currency",function()
  for _,spell in ipairs({{"split","field"},{"ember","familiar","needle"},{"delay","needle","on_overload","pulse"},{"pulse","on_expire","needle"}}) do
    assert(not F.compileProgram(spell,D.foci.mortar_reliquary,{}).valid)
  end
  local g=game();equip(g,"surveyor",{"needle","end_group"});g:openForge(g.combat)
  g.run.inventory={{id="ember",rank=1}};g.forge:installRune(1,2)
  near(#g.run.inventory,0);near(g.forge:sellValue({id="end_group",rank=4}),0)
  g.forge:addRune("end_group",1);near(#g.run.inventory,0)
end)

test("Vey charge is spent on one hit and personal elemental rules affect combat",function()
  local g=game("vey");local f=equip(g,"surveyor",{"pulse"});local e=enemy(g,35);local e2=enemy(g,40)
  g.run.player.spellCharge=20;g.combat:castFocus(f,1,e)
  near(g.combat.stats.damage,2*f.compiled.damage+20)
  local i=game("ivo");local a=enemy(i,50);castHit(i,"wind",a);near(a.maxHp-a.hp,15*1.25)
  local o=game("orra");local b=enemy(o);b.burning=2;castHit(o,"ember",b);near(b.maxHp-b.hp,17*1.25)
  local n=game("nera");local c=enemy(n);castHit(n,"frost",c);castHit(n,"frost",c);assert(c.frozen>0)
  local before=c.hp;castHit(n,"force",c);near(before-c.hp,16*2.05)
  local k=F.compileProgram({"repeat_cast","needle"},D.foci.surveyor,{weaver="kest"})
  local normal=F.compileProgram({"repeat_cast","needle"},D.foci.surveyor,{})
  assert(k.mana<normal.mana and k.strain<normal.strain)
end)

test("Shatter and unlabeled reaction events render valid floating text",function()
  local g=game("nera");equip(g,"surveyor",{"force","needle"});local e=enemy(g);e.frozen=2
  castHit(g,"force",e)
  assert(g.combat.floaters[1].text=="SHATTER")
  g.combat:recordReaction({id="shatter",x=e.x,y=e.y})
  assert(g.combat.floaters[2].text=="SHATTER")
  g.combat:drawParticles()
end)

test("every Weaver starter updates and renders effect records through sustained casting",function()
  for _,id in ipairs(D.weaverOrder) do
    local g=game(id);enemy(g,65);enemy(g,95)
    for frame=1,720 do
      local c=g.combat;c.elapsed=c.elapsed+1/60
      c:updateFoci(1/60);c:updateSpells(1/60);c:updateProjectiles(1/60);c:updateEnemies(1/60);c:updateTelegraphs(1/60);c:updateEffects(1/60)
      if frame%30==0 then c:drawParticles() end
    end
  end
end)

test("named Rune pages clamp after filtering and retain inventory hit targets",function()
  local g=game();g:openForge(g.combat);local font=love.graphics.getFont()
  g.fonts={small=font,normal=font,medium=font,large=font};g.run.inventory={}
  for _,id in ipairs(D.runeOrder) do g.run.inventory[#g.run.inventory+1]={id=id,rank=1} end
  g.forge.inventoryPage=3;g.forge.runeFilter="element";g.forge.buttons={}
  g.forge:drawRuneInventory();near(g.forge.inventoryPage,0);near(g.forge.inventoryFilteredCount,7)
  local count=0;for id,r in pairs(g.forge.buttons) do if id:match("^inventory:") then
    count=count+1;assert(r.w>=48 and r.h>=48 and r.y+r.h<656)
    g.forge:mousepressed(r.x+r.w/2,r.y+r.h/2,1)
    near(g.forge.selectedRune,tonumber(id:match("(%d+)$")))
  end end
  near(count,7)
end)

test("satchel copies stay separate and socket merge previews, undo and tier cap agree",function()
  local g=game();equip(g,"surveyor",{{id="needle",rank=2}});g:openForge(g.combat)
  local forge=g.forge;g.run.inventory={};forge:addRune("needle",2);forge:addRune("needle",2)
  near(#g.run.inventory,2);near(g.run.inventory[1].rank,2)
  local before=g.run.foci[1].compiled.damage
  local preview,_,_,merging=forge:previewPlacement(g.run.foci[1],1,1)
  assert(merging and preview.damage>before);near(g.run.foci[1].runes[1].rank,2)
  forge:installRune(1,1);near(g.run.foci[1].runes[1].rank,3);near(#g.run.inventory,1)
  near(g.run.foci[1].compiled.damage,preview.damage)
  forge:restore(table.remove(forge.undo),forge.redo);near(g.run.foci[1].runes[1].rank,2);near(#g.run.inventory,2)
  forge:restore(table.remove(forge.redo),forge.undo);near(g.run.foci[1].runes[1].rank,3)
  g.run.foci[1].runes[1].rank=4;g.run.inventory={{id="needle",rank=4}};forge:installRune(1,1)
  near(#g.run.inventory,1);near(g.run.foci[1].runes[1].rank,4)
end)

test("payload cards preserve tiers, event relationships and subtree costs",function()
  local g=game();local f=equip(g,"surveyor",{{id="needle",rank=2},"on_hit","double_cast","ember","pulse","frost","pulse"});g:openForge(g.combat)
  local rows=g.forge.payloadRows(f.compiled)
  near(#rows,4);assert(rows[1].title:find("Bolt II",1,true));assert(rows[2].event:find("ON HIT",1,true))
  near(rows[2].depth,1);near(rows[3].depth,2);near(rows[4].depth,2)
  near(rows[1].node.mana,f.compiled.mana)
end)

test("nine-slice atlas covers every state and preserves corners when resized",function()
  local N=require("src.ui_nine_slice");local atlas=assert(N.load("game_assets/ui/forge-nine-slice-v1.png"))
  for _,style in ipairs({"panel","button","socket","selected"}) do
    near(#atlas.styles[style],9)
    for _,size in ipairs({{24,24},{137,57},{620,455}}) do assert(N.draw(atlas,style,0,0,size[1],size[2],10)) end
  end
  assert(not N.draw(nil,"panel",0,0,20,20,5))
  local function render(width)
    love.graphics.push("all");local canvas=love.graphics.newCanvas(width,60);love.graphics.setCanvas(canvas);love.graphics.clear(0,0,0,0)
    N.draw(atlas,"selected",0,0,width,60,10);love.graphics.setCanvas();love.graphics.pop()
    return canvas:newImageData()
  end
  local a,b=render(60),render(180)
  for y=0,9 do for x=0,9 do
    local ar,ag,ab,aa=a:getPixel(x,y);local br,bg,bb,ba=b:getPixel(x,y)
    near(ar,br);near(ag,bg);near(ab,bb);near(aa,ba)
  end end
end)

local function forgeUI(g)
  local font=love.graphics.getFont();g.fonts={small=font,normal=font,medium=font,large=font}
  require("src.ui").beginFrame(-100,-100);g.forge:draw();return g.forge
end
local function clickForge(f,id,button)
  local r=assert(f.buttons[id],id);assert(r.enabled,id.." disabled")
  f:mousepressed(r.x+r.w/2,r.y+r.h/2,button or 1)
end

test("Forge views isolate hidden shop shortcuts and preserve the current build",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g)
  g.run.bank=100;g.run.shopOffers={{kind="rune",id="needle",rank=1,price=12}}
  local count=#g.run.inventory;local selected=f.selectedFocus;local runes=#g.run.foci[selected].runes
  f:keypressed("1");f:keypressed("r");near(g.run.bank,100);near(#g.run.inventory,count)
  clickForge(f,"shop_ui");assert(next(f.buttons)==nil);forgeUI(g)
  assert(not f.buttons["inventory:1"] and not f.buttons["socket:1:1"])
  clickForge(f,"lock:1");assert(g.run.shopOffers[1].locked);near(g.run.bank,100)
  f:keypressed("1");near(g.run.bank,88);near(#g.run.inventory,count+1);near(f.selectedFocus,selected)
  near(#g.run.foci[selected].runes,runes);forgeUI(g);clickForge(f,"build_ui");forgeUI(g)
  assert(not f.buttons["shop:1"]);near(f.selectedFocus,selected)
end)

test("Forge compact pages keep original Rune indices and apply socket merges transactionally",function()
  local g=game();equip(g,"surveyor",{{id="needle",rank=1}});g:openForge(g.combat)
  g.run.inventory={};for i=1,24 do g.run.inventory[i]={id="ember",rank=1} end;g.run.inventory[25]={id="needle",rank=1}
  local f=forgeUI(g);clickForge(f,"inventory_next");forgeUI(g)
  assert(f.buttons["inventory:25"] and not f.buttons["inventory:1"])
  clickForge(f,"inventory:25");f:mousereleased(0,0,1);near(f.selectedRune,25)
  f.selectedSlot=1;forgeUI(g);assert(f.previewMerge);local cost=f.previewCompiled.mana
  clickForge(f,"apply_ui");near(g.run.foci[1].runes[1].rank,2);near(#g.run.inventory,24);near(g.run.foci[1].compiled.mana,cost)
  forgeUI(g);near(f.inventoryPage,0);clickForge(f,"undo_ui");near(g.run.foci[1].runes[1].rank,1);near(#g.run.inventory,25)
  forgeUI(g);clickForge(f,"redo_ui");near(g.run.foci[1].runes[1].rank,2)
end)

test("Forge controller selection previews sockets and cancels before leaving",function()
  local g=game();equip(g,"surveyor",{"needle"});g:openForge(g.combat);g.run.inventory={{id="needle",rank=1}}
  local f=forgeUI(g);f.padId="inventory:1";f.padActive=true;f:gamepadpressed("x")
  near(f.selectedRune,1);assert(not f.dragRune);f.padId="socket:1:1";forgeUI(g);assert(f.previewMerge)
  f:gamepadpressed("a");near(g.run.foci[1].runes[1].rank,2)
  forgeUI(g);f.padId="socket:1:1";f:gamepadpressed("x");near(#g.run.foci[1].runes,0)
  forgeUI(g);f.padId="inventory:1";f:gamepadpressed("x");f:gamepadpressed("b");assert(not f.selectedRune and g.state=="forge")
  f:navigateForge("right");assert(f.padId and f.buttons[f.padId])
end)

test("Forge twelve sockets, structural continuation and invalid payloads remain reachable",function()
  local g=game();equip(g,"mortar_reliquary",{"needle"});g:openForge(g.combat);local f=forgeUI(g)
  assert(f.buttons["socket:1:12"]);assert(f.buttons["socket:1:12"].x+f.buttons["socket:1:12"].w<=932)
  local focus=g.run.foci[1];focus.runes={};for i=1,12 do focus.runes[#focus.runes+1]={id="needle",rank=1};focus.runes[#focus.runes+1]={id="end_group",rank=1} end
  g.combat:refreshFoci();forgeUI(g);clickForge(f,"page_next");forgeUI(g);assert(f.buttons["socket:1:13"])
  focus.runes={{id="on_hit",rank=1}};g.combat:refreshFoci();f.inspectorMode="payload";f.payloadPage=99;forgeUI(g);near(f.payloadPage,0)
  assert(not f.buttons.test_cast.enabled);assert(f.buttons["payload_ui"])
end)

test("Forge Masterwork placement preview matches the applied spell",function()
  local g=game();local focus=equip(g,"surveyor",{{id="needle",rank=3}})
  focus.masterwork="storm_needle";g.combat:refreshFoci();g:openForge(g.combat)
  g.run.inventory={{id="needle",rank=3}};local c=g.forge:previewPlacement(focus,1,1)
  g.forge:installRune(1,1);near(focus.compiled.damage,c.damage);near(focus.compiled.strain,c.strain);near(focus.compiled.mana,c.mana)
end)

local function setupUI(g)
  g.state="setup";local font=love.graphics.getFont()
  g.fonts={small=font,normal=font,medium=font,large=font};g:drawSetup();return g
end
test("setup dropdown items win over overlapping background buttons",function()
  local g=setupUI(game());local starts=0;g.newRun=function() starts=starts+1 end
  g:openSetupMenu("arena");setupUI(g)
  local row=g.setupPopupTargets[2];g.buttons.start={x=row.x,y=row.y,w=row.w,h=row.h,enabled=true}
  g:mousepressed(row.x+15,row.y+15,1);near(g.setup.arena,2);near(starts,0);assert(not g.setup.dropdown)
  setupUI(g);g:openSetupMenu("contract");setupUI(g)
  local r=g.buttons.start;g:mousepressed(r.x+10,r.y+10,1);near(starts,0);assert(not g.setup.dropdown)
  setupUI(g);r=g.buttons.start;g:mousepressed(r.x+10,r.y+10,1);near(starts,1)
end)
test("every setup dropdown option exposes its own hover description",function()
  local g=setupUI(game());local ui=require("src.ui")
  for _,kind in ipairs({"arena","contract","blueprint","mode"}) do
    g:openSetupMenu(kind)
    local options=g:setupOptions(kind)
    for index,o in ipairs(options) do
      g.setup.menuPage=math.floor((index-1)/6);g.setupKeyboard=false;ui.beginFrame(-10,-10);setupUI(g)
      local row=g.setupPopupTargets[(index-1)%6+1]
      ui.beginFrame(row.x+44,row.y+18);setupUI(g)
      assert(g.setupTooltip and g.setupTooltip.title==o.name and g.setupTooltip.body==o.desc)
      local p=g.setupPopupRect;assert(p.y>=94 and p.y+p.h<=644)
      local t=g.setupTooltipRect;assert(t.x>=24 and t.x+t.w<=1256 and t.y+t.h<=644)
      assert(t.x+t.w<=p.x or t.x>=p.x+p.w,"Tooltip covers its dropdown")
    end
    g:closeSetupMenu();setupUI(g)
  end
  ui.beginFrame(-10,-10)
end)
test("setup Blueprint paging and keyboard confirmation reach the whole roster",function()
  local g=setupUI(game());local starts=0;g.newRun=function() starts=starts+1 end
  g:openSetupMenu("blueprint");g:keypressed("end");setupUI(g)
  near(g.setup.menuIndex,#D.runeOrder);assert(g.setup.menuPage>0)
  g:keypressed("return");assert(g.setup.blueprint==D.runeOrder[#D.runeOrder]);near(starts,0)
  setupUI(g);g:openSetupMenu("blueprint");g:keypressed("home");g:keypressed("return");assert(g.setup.blueprint==D.runeOrder[1])
  setupUI(g);g:openSetupMenu("blueprint");setupUI(g)
  local nextPage=g.setupPopupTargets[#g.setupPopupTargets];g:mousepressed(nextPage.x+10,nextPage.y+10,1);near(g.setup.menuPage,1)
  setupUI(g);local row=g.setupPopupTargets[1];g:mousepressed(row.x+40,row.y+10,1);assert(g.setup.blueprint==D.runeOrder[7])
end)
test("setup controller focus previews choices and Escape cancels without applying",function()
  local g=setupUI(game());g:openSetupMenu("mode");g:gamepadpressed(nil,"dpdown");setupUI(g)
  assert(g.setupTooltip.title=="Daily");g:gamepadpressed(nil,"a");assert(g.setup.mode=="daily" and not g.setup.dropdown)
  setupUI(g);local arena=g.setup.arena;g:openSetupMenu("arena");g:keypressed("down");g:keypressed("escape");near(g.setup.arena,arena);assert(g.state=="setup")
  setupUI(g);g.setupFocus="temper_up";g.setup.temper=5;setupUI(g);g:keypressed("return");near(g.setup.temper,5)
end)

test("Forge primary equip appends in one input and keeps satchel focus",function()
  local g=game();equip(g,"needle_engine",{"needle"});g:openForge(g.combat)
  g.run.inventory={{id="ember",rank=1},{id="frost",rank=1},{id="needle",rank=1}}
  local f=forgeUI(g);f.padActive=true;f.padId="inventory:1";f:keypressed("return")
  near(#g.run.foci[1].runes,2);assert(g.run.foci[1].runes[2].id=="ember" and f.padId=="inventory:1");assert(not f.selectedRune)
  forgeUI(g);f:gamepadpressed("a");near(#g.run.foci[1].runes,3);assert(g.run.foci[1].runes[3].id=="frost")
  forgeUI(g);f:gamepadpressed("x");near(f.selectedRune,1);assert(f.padId:match("^socket:"));near(#g.run.foci[1].runes,3)
  f:gamepadpressed("b");while #g.run.foci[1].runes<6 do g.run.foci[1].runes[#g.run.foci[1].runes+1]={id="needle",rank=1} end
  g.combat:refreshFoci();local history=#f.undo;assert(not f:quickEquip(1));near(#f.undo,history);near(#g.run.inventory,1)
end)

test("Forge upgrade consumes lower-tier donors without staging or moving installed Runes",function()
  local g=game();local focus=equip(g,"surveyor",{{id="needle",rank=2},{id="needle",rank=2}});g:openForge(g.combat)
  g.run.inventory={{id="needle",rank=1},{id="ember",rank=4},{id="needle",rank=1}}
  local f=forgeUI(g);local plan=f:socketUpgradePlan(1);near(#plan.indices,2);assert(plan.ingredients=="2 x Bolt I")
  near(focus.runes[1].rank,2);near(#g.run.inventory,3)
  f.padActive=true;f.padId="socket:1:1";f:gamepadpressed("a")
  near(focus.runes[1].rank,3);near(focus.runes[2].rank,2);near(#focus.runes,2);near(#g.run.inventory,1)
  assert(g.run.inventory[1].id=="ember");near(focus.compiled.mana,plan.compiled.mana);near(#f.undo,1)
  f:restore(table.remove(f.undo),f.redo);near(g.run.foci[1].runes[1].rank,2);near(#g.run.inventory,3)
  f:restore(table.remove(f.redo),f.undo);near(g.run.foci[1].runes[1].rank,3);near(#g.run.inventory,1)
end)

test("Forge recursive donors conserve tiers and refuse incomplete recipes atomically",function()
  local g=game();local focus=equip(g,"surveyor",{{id="needle",rank=3}});g:openForge(g.combat);local f=forgeUI(g)
  g.run.inventory={{id="needle",rank=2},{id="needle",rank=1},{id="needle",rank=4}}
  assert(not f:socketUpgradePlan(1));assert(not f:upgradeSocket(1));near(#g.run.inventory,3);near(#f.undo,0);near(focus.runes[1].rank,3)
  g.run.inventory[#g.run.inventory+1]={id="needle",rank=1};local plan=f:socketUpgradePlan(1);near(#plan.indices,3)
  assert(f:upgradeSocket(1));near(focus.runes[1].rank,4);near(#g.run.inventory,1);near(g.run.inventory[1].rank,4)
  assert(not f:upgradeSocket(1));near(#g.run.inventory,1)
  focus.runes[1].rank=2;g.run.inventory={{id="needle",rank=1},{id="needle",rank=1},{id="needle",rank=2}}
  plan=f:socketUpgradePlan(1);near(#plan.indices,1);near(plan.indices[1],3)
end)

test("Focus purchases fill reserves, refuse full capacity and retain price through save",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g)
  for i=2,6 do g.run.foci[i]=U.copy(g.run.foci[1]) end
  g.run.bank=500
  for i=1,2 do g.run.shopOffers[1]={kind="focus",id="mirror",price=30};f:buy(1) end
  near(#g.run.foci,6);near(#g.run.reserveFoci,2);near(g.run.bank,440)
  g.run.shopOffers[1]={kind="focus",id="bell",price=40};local n=#f.undo;f:buy(1)
  near(#f.undo,n);near(g.run.bank,440);assert(g.run.shopOffers[1].id=="bell")
  g:captureCheckpoint("forge");g:saveCheckpoint();g:continueRun()
  near(#g.run.reserveFoci,2);near(g.run.reserveFoci[1].purchasePrice,30)
  assert(not g.forge:canBuyFocus())
end)

test("Focus swapping preserves both builds and reserves never participate in casting",function()
  local g=game();equip(g,"surveyor",{"needle"});g:openForge(g.combat);local f=forgeUI(g)
  g.run.reserveFoci={{id="mirror",runes={{id="storm",rank=3},{id="needle",rank=2}},mana=77,strain=3,cooldown=0,castCount=0,purchasePrice=32}}
  local original=g.run.foci[1];local reserve=g.run.reserveFoci[1];enemy(g);step(g,1)
  near(reserve.castCount,0);near(reserve.mana,77);assert(not reserve.compiled)
  f:setForgeView("foci");forgeUI(g);f.padId="storage:reserve:1";f.padActive=true;f:gamepadpressed("a")
  forgeUI(g);f.padId="storage:equipped:1";f:gamepadpressed("a")
  assert(g.run.foci[1]==reserve and g.run.reserveFoci[1]==original);near(g.run.foci[1].runes[1].rank,3)
  near(#f.undo,1);f:restore(table.remove(f.undo),f.redo);assert(g.run.foci[1].id=="surveyor");near(g.run.reserveFoci[1].purchasePrice,32)
  assert(f:swapFocus(1,2));near(#g.run.foci,2);near(#g.run.reserveFoci,0)
  assert(f:storeFocus(2));near(#g.run.foci,1);near(#g.run.reserveFoci,1);assert(not f:storeFocus(1))
end)

test("Focus sale returns only real Runes and undo restores equipment currency and purchase",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g);g.run.inventory={};g.run.bank=100
  g.run.reserveFoci={{id="mirror",purchasePrice=30,runes={{id="needle",rank=3},{id="end_group",rank=1}}}}
  f:setForgeView("foci");forgeUI(g);clickForge(f,"storage:reserve:1");forgeUI(g)
  assert(f.buttons.storage_sell.enabled);clickForge(f,"storage_sell")
  near(g.run.bank,115);near(#g.run.inventory,1);near(g.run.inventory[1].rank,3);near(#g.run.reserveFoci,0)
  f:restore(table.remove(f.undo),f.redo);near(g.run.bank,100);near(#g.run.inventory,0);near(#g.run.reserveFoci[1].runes,2)
  f:restore(table.remove(f.redo),f.undo);near(g.run.bank,115);near(#g.run.reserveFoci,0)
  local n=#f.undo;assert(not f:sellFocus("equipped",1));near(#f.undo,n)
  g.run.foci[2]=U.copy(g.run.foci[1]);assert(f:sellFocus("equipped",2));near(#g.run.foci,1)
  g.run.shopOffers[1]={kind="focus",id="bell",price=30};f:buy(1);near(#g.run.foci,2)
  f:restore(table.remove(f.undo),f.redo);near(#g.run.foci,1);assert(g.run.shopOffers[1].id=="bell")
end)

test("Delete and Backspace remove focused sockets and do not act in other Forge views",function()
  local g=game();equip(g,"surveyor",{"ember","needle"});g:openForge(g.combat);local f=forgeUI(g)
  g.run.inventory={};f.padActive=true;f.padId="socket:1:1";f:keypressed("delete")
  near(#g.run.foci[1].runes,1);assert(f.padId=="socket:1:1");near(#g.run.inventory,1)
  forgeUI(g);f:keypressed("backspace");near(#g.run.foci[1].runes,0);near(#g.run.inventory,2)
  f:restore(table.remove(f.undo),f.redo);f:setForgeView("shop");f:keypressed("delete");near(#g.run.foci[1].runes,1)
  f:setForgeView("foci");f:keypressed("backspace");f:keypressed("m");near(#g.run.foci[1].runes,1)
end)

test("Satchel merge all cascades by Rune identity to IV with atomic undo and no installed changes",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g);g.run.inventory={}
  for _=1,4 do g.run.inventory[#g.run.inventory+1]={id="needle",rank=1} end
  for _=1,10 do g.run.inventory[#g.run.inventory+1]={id="ember",rank=1} end
  g.run.inventory[#g.run.inventory+1]={id="frost",rank=4}
  g.run.reserveFoci={U.copy(g.run.foci[1])};local installed=U.copy(g.run.foci[1].runes)
  local plan=f:satchelMergePlan();near(plan.after,4);near(#g.run.inventory,15)
  f.runeFilter="form";f.inventoryPage=4;f.selectedRune=2;f.dragRune={index=2}
  f:keypressed("g");near(#g.run.inventory,4);near(g.run.inventory[1].rank,3)
  assert(g.run.inventory[2].id=="ember");near(g.run.inventory[2].rank,4);near(g.run.inventory[3].rank,2)
  near(#g.run.foci[1].runes,#installed);near(g.run.foci[1].runes[1].rank,installed[1].rank)
  near(g.run.reserveFoci[1].runes[1].rank,installed[1].rank);near(#f.undo,1)
  assert(not f.selectedRune and not f.dragRune);near(f.inventoryPage,0)
  assert(not f:mergeSatchel());near(#f.undo,1)
  f:restore(table.remove(f.undo),f.redo);near(#g.run.inventory,15)
  f:restore(table.remove(f.redo),f.undo);near(#g.run.inventory,4)
end)

test("Individual satchel upgrades preserve separate higher-tier copies and use one undo",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g)
  g.run.inventory={{id="needle",rank=2},{id="needle",rank=1},{id="needle",rank=1},{id="needle",rank=2}}
  f.padActive=true;f.padId="inventory:2";forgeUI(g);f:keypressed("u")
  near(#g.run.inventory,3);for _,e in ipairs(g.run.inventory) do near(e.rank,2) end
  near(#f.undo,1);near(f.satchelInspectIndex,2)
  forgeUI(g);f.padId="upgrade_satchel";f:gamepadpressed("a")
  near(#g.run.inventory,2);near(g.run.inventory[1].rank,3);near(g.run.inventory[2].rank,2)
  near(f.satchelInspectIndex,1);assert(not f:upgradeSatchel(1));near(#f.undo,2)
  f:restore(table.remove(f.undo),f.redo);near(#g.run.inventory,3);for _,e in ipairs(g.run.inventory) do near(e.rank,2) end
  g.run.inventory={{id="needle",rank=3},{id="needle",rank=2},{id="needle",rank=1},{id="needle",rank=1},{id="frost",rank=4}}
  assert(f:upgradeSatchel(1));near(g.run.inventory[1].rank,4);near(#g.run.inventory,2);assert(not f:upgradeSatchel(1))
end)

test("Satchel merge preview pages every family and shortcuts stay in Build",function()
  local g=game();g:openForge(g.combat);local f=forgeUI(g);g.run.inventory={}
  for _,id in ipairs({"needle","ember","frost","storm","acid","brine","wind"}) do
    g.run.inventory[#g.run.inventory+1]={id=id,rank=1};g.run.inventory[#g.run.inventory+1]={id=id,rank=1}
  end
  f.padActive=true;f.padId="merge_satchel";forgeUI(g);assert(f.inspectorMode=="merge")
  clickForge(f,"merge_next");forgeUI(g);near(f.mergePreviewPage,1);clickForge(f,"merge_next");forgeUI(g);near(f.mergePreviewPage,2)
  assert(not f.buttons.merge_next.enabled);f.padId="merge_satchel";f:gamepadpressed("a");near(#g.run.inventory,7)
  f:restore(table.remove(f.undo),f.redo)
  for _,view in ipairs({"shop","foci"}) do f:setForgeView(view);f:keypressed("g");f:keypressed("u");near(#g.run.inventory,14) end
end)

test("Every gameplay Rune has a transparent 48px icon with native rendering and structural fallback",function()
  local Icons=require("src.rune_icons");local UI=require("src.ui")
  for _,id in ipairs(D.runeOrder) do
    local path="game_assets/ui/runes-v1/"..id..".png"
    local data=love.image.newImageData(path);near(data:getWidth(),48);near(data:getHeight(),48)
    local visible,clear=0,0
    for y=0,47 do for x=0,47 do local _,_,_,a=data:getPixel(x,y);if a>0 then visible=visible+1 else clear=clear+1 end end end
    assert(visible>0 and clear>0,id.." requires visible art and transparency")
    local icon=assert(Icons.get(D.runes[id]),id);assert(icon:getFilter()=="nearest")
    UI.runeGlyph(D.runes[id],0,0,24);UI.runeGlyph(D.runes[id],30,0,48)
    UI.iconRune(D.runes[id],90,0,48,4,true)
  end
  assert(not Icons.get(D.runes.end_group));UI.runeGlyph(D.runes.end_group,0,0,32)
end)

test("Foundry follows the player over an open plate with consistent sprite size",function()
  local g=game();g.setup.arena=1;g:newRun();local c=g.combat;local p=g.run.player
  local x,y,scale=c:worldCameraTransform();near(x,-320);near(y,-180);near(scale,1)
  p.x=800;p.y=440;local nx,ny=c:worldCameraTransform();near(nx,-480);near(ny,-260)
  near(c:spriteScale()*scale,0.5)
  local left,top,right,bottom=c:arenaBounds()
  assert(left<176 and right>1104 and top<100 and bottom>620)
  for _,yy in ipairs({148,340,560}) do
    local xx=left+12
    while xx<right-16 do local nextX=c.map:resolveMovement(xx,yy,xx+4,yy,12);near(nextX,xx+4);xx=nextX end
  end
  c.materials=Materials.new();p.x=520;p.y=340;p.invuln=0;p.ward=0
  local hp=p.hp;for _=1,120 do c.map:updateInteractive(1/60,c) end;near(p.hp,hp)
  local plate
  g.assets=setmetatable({drawArena=function(_,id) plate=id;return true end},{__index=function() return function() return false end end})
  local drawn={}
  g.assets.specialistBossIndex={}
  g.assets.drawWeaver=function(_,id,x,y,size) drawn.weaver=size;return true end
  g.assets.drawFocus=function(_,id,x,y,size) drawn.focus=size;return true end
  g.assets.drawEnemy=function(_,id,x,y,size) drawn.enemy=size;return true end
  c:spawnEnemy("ashling",800,440,false)
  c:drawWorld();assert(plate=="foundry","Use the original Foundry plate")
  local foundrySizes=U.copy(drawn)
  local other=game();near(other.combat:spriteScale(),0.5)
  other.assets=g.assets;other.combat:spawnEnemy("ashling",800,440,false)
  other.combat:drawWorld()
  for _,kind in ipairs({"weaver","focus","enemy"}) do near(foundrySizes[kind],drawn[kind]) end
end)

test("All arena cameras follow, clamp at world edges and preserve sprite scale",function()
  for arena=1,3 do
    local g=game();g.setup.arena=arena;g:newRun();local c=g.combat;local p=g.run.player
    p.x=640;p.y=360
    local x,y,scale=c:worldCameraTransform();near(x,-320);near(y,-180);near(scale,1)
    p.x=800;p.y=440;x,y=c:worldCameraTransform();near(x,-480);near(y,-260)
    -- The player's projected position stays centered away from world edges.
    near(x+p.x*scale,320);near(y+p.y*scale,180)
    p.x=30;p.y=30;x,y=c:worldCameraTransform();near(x,0);near(y,0)
    p.x=1250;p.y=690;x,y=c:worldCameraTransform();near(x,-640);near(y,-360)
    near(c:spriteScale()*scale,0.5)
    local vx,vy=g:toWorldViewport(640,360)
    near((vx-x)/scale,960);near((vy-y)/scale,540)
  end
end)

test("Pixel health and armor slices preserve caps and add one column per percent",function()
  local HUD=require("src.health_armor_hud")
  assert(HUD.ready());near(HUD.percent(0,100),0);near(HUD.percent(0.1,100),1)
  near(HUD.percent(200,100),100);near(HUD.percent(5,0),0)
  for _,name in ipairs({"HealthBar","ArmorBar"}) do
    local source=love.image.newImageData("game_assets/sprites/UI/"..name..".png")
    for _,percent in ipairs({0,1,2,50,99,100}) do
      love.graphics.push("all")
      local canvas=love.graphics.newCanvas(114,12);love.graphics.setCanvas(canvas)
      love.graphics.origin();love.graphics.clear(0,0,0,0);HUD.drawBar(name,0,0,percent,100)
      love.graphics.pop();local result=canvas:newImageData()
      for y=0,11 do for x=0,113 do
        local r,g,b,a=result:getPixel(x,y)
        if percent==0 or x>=12+percent then near(a,0)
        else
          local sx=x<6 and x or x<6+percent and 6 or x-percent+1
          local sr,sg,sb,sa=source:getPixel(sx,y)
          assert(math.abs(a-sa)<0.005)
          if sa>0 then assert(math.abs(r-sr)<0.005 and math.abs(g-sg)<0.005 and math.abs(b-sb)<0.005) end
        end
      end end
    end
  end
  local frame=love.image.newImageData("game_assets/sprites/UI/HealthArmorFrame.png")
  love.graphics.push("all");local canvas=love.graphics.newCanvas(640,360)
  love.graphics.setCanvas(canvas);love.graphics.origin();love.graphics.clear(0,0,0,0)
  HUD.draw({hp=100,maxHp=100,ward=100,maxWard=100});love.graphics.pop()
  local result=canvas:newImageData()
  for y=0,63 do for x=0,159 do
    local r,g,b,a=frame:getPixel(x,y)
    if a==1 then local rr,gg,bb,aa=result:getPixel(x+16,y+16);near(aa,1);assert(math.abs(r-rr)<0.005 and math.abs(g-gg)<0.005 and math.abs(b-bb)<0.005) end
  end end
  near(select(4,result:getPixel(7,8)),0)
end)

test("Native resource values center on integer-scaled fill at every window size",function()
  local HUD=require("src.health_armor_hud")
  local font=love.graphics.newFont("game_assets/fonts/PixelCode.ttf",14)
  for _,size in ipairs({{1280,720},{1920,1080},{1600,900},{1280,1024}}) do
    local w,h=size[1],size[2];local scale=math.min(w/1280,h/720);local ws=math.floor(math.min(w/640,h/360))
    local g={scale=scale,offsetX=(w-1280*scale)/2,offsetY=(h-720*scale)/2,worldScale=ws,worldOffsetX=(w-640*ws)/2,worldOffsetY=(h-360*ws)/2}
    for _,value in ipairs({0,1,25,50,99,100}) do for _,top in ipairs({16,36}) do
      local text,x,y=HUD.valueLayout(g,value,100,top,font)
      assert(text==tostring(value))
      local width=value==0 and 13 or 12+value
      local cx=g.worldOffsetX+(56+width/2)*ws
      local cy=g.worldOffsetY+(16+top+6)*ws
      assert(math.abs(g.offsetX+(x+font:getWidth(text)/2)*scale-cx)<=0.51)
      assert(math.abs(g.offsetY+(y+font:getHeight()/2)*scale-cy)<=0.51)
    end end
  end
end)

function T.run()
  local previous=Save.useMemory({});local rng=love.math.getRandomState()
  local ok,err=xpcall(function()
    for _,case in ipairs(cases) do love.math.setRandomSeed(91);local passed,reason=xpcall(case[2],debug.traceback);assert(passed,case[1].."\n"..tostring(reason));print("FOUNDATION_PASS "..case[1]) end
    for _,id in ipairs(D.focusOrder) do
      for _,spell in ipairs({{"ember","needle"},{"brine","needle","on_hit","storm","pulse"}}) do
        local g=game();local f=equip(g,id,spell);local e=enemy(g);g.combat:castFocus(f,1,e);step(g,2)
        print(string.format("FOCUS_COMPARISON %s Mana=%.1f Heat=%.1f damage=%.1f",D.foci[id].name,f.compiled.mana,f.compiled.strain,e.maxHp-e.hp))
      end
    end
  end,debug.traceback)
  Save.useMemory(previous);love.math.setRandomState(rng);assert(ok,err)
  print("CINDERWEAVE_FOUNDATION_PASS "..#cases.." cases")
end
return T
