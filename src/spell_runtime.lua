local D=require("src.data")
local U=require("src.util")
local Formula=require("src.formula")

return function(Combat)
  function Combat:traceSpell(text)
    self.spellTrace=self.spellTrace or {};self.spellTrace[#self.spellTrace+1]=text
    while #self.spellTrace>16 do table.remove(self.spellTrace,1) end
  end

  function Combat:scheduleSpell(node,ctx,delay)
    self.spellQueue=self.spellQueue or {}
    if #self.spellQueue>=256 then self:traceSpell("Stopped: scheduled action limit");return end
    self.spellQueue[#self.spellQueue+1]={node=node,ctx=ctx,due=self.elapsed+delay}
  end

  function Combat:runSpell(node,ctx)
    if not node or self.run.ended or self.run.player.hp<=0 then return end
    if ctx.ledger.remaining<=0 then self:traceSpell("Stopped: root action budget");return end
    if node.kind=="double_cast" or node.kind=="repeat_cast" then
      for _,child in ipairs(node.children) do for _=1,node.kind=="repeat_cast" and 2 or 1 do self:runSpell(child,ctx) end end
    elseif node.kind=="delay" then self:traceSpell("Delay: 1 second");self:scheduleSpell(node.children[1],ctx,1)
    elseif node.kind=="if_wet" then
      if ctx.target and (ctx.target.wet or 0)>0 then self:runSpell(node.children[1],ctx) else self:traceSpell("If Wet skipped: target is not Wet") end
    else
      ctx.ledger.remaining=ctx.ledger.remaining-1
      local c=U.copy(node.cast);c.ledger=ctx.ledger;c.eventUsed={};c.summoned=ctx.summoned;c.programV2=true
      local scale=ctx.scale or 1
      c.damage=c.damage*scale*(ctx.ledger.masterworkScale or 1)
      if c.summoned and self.run.weaver=="pell" then c.damage=c.damage*1.25 end
      local fd=D.foci[self.run.foci[ctx.index].id]
      if ctx.remote and fd.areaMultiplier and (c.form=="pulse" or c.form=="blade") then
        c.area=c.area/fd.areaMultiplier;c.range=c.range/fd.areaMultiplier
      end
      if fd.remoteArea and (ctx.remote or c.form=="field" or c.form=="mortar") then
        c.area=c.area*fd.remoteArea
        if c.form=="pulse" or c.form=="blade" or c.form=="field" then c.range=c.range*fd.remoteArea end
      end
      self:traceSpell(table.concat(c.steps," > "))
      if c.form=="familiar" then
        self.helpers=self.helpers or {}
        if #self.helpers>=24 then self:traceSpell("Stopped: helper limit");return end
        self.helpers[#self.helpers+1]={x=ctx.x,y=ctx.y,node=node.summon,ctx=ctx,cast=c,left=node.casts,next=self.elapsed+0.2}
      elseif c.form=="field" then
        self.spellFields=self.spellFields or {}
        if #self.spellFields>=96 then self:traceSpell("Stopped: field limit");return end
        local x,y=ctx.remote and ctx.x or ctx.tx,ctx.remote and ctx.y or ctx.ty
        self:applyUtilities(x,y,c.utilities,ctx.index,c)
        self.spellFields[#self.spellFields+1]={x=x,y=y,radius=c.range,cast=c,index=ctx.index,left=8,next=self.elapsed,expires=self.elapsed+4}
      else
        if c.form=="needle" or c.form=="mortar" then self:applyUtilities(ctx.x,ctx.y,c.utilities,ctx.index,c);c.utilities={} end
        self:executeAction(ctx.x,ctx.y,ctx.tx,ctx.ty,c,ctx.index,1)
      end
    end
  end

  function Combat:spellEvent(c,event,x,y,index,target)
    if not c or not c.programV2 or not c.ledger or c.ledger.remaining<=0 then return end
    for i,h in ipairs(c.handlers or {}) do
      if h.event==event and not c.eventUsed[i] then
        c.eventUsed[i]=true
        self:traceSpell(D.runes[event].name)
        self:runSpell(h.child,{x=x,y=y,tx=target and target.x or x+1,ty=target and target.y or y,target=target,index=index,ledger=c.ledger,remote=true,summoned=c.summoned})
      end
    end
  end

  function Combat:updateSpells(dt)
    if self.run.ended then self.spellQueue={};self.helpers={};self.spellFields={};return end
    local queue=self.spellQueue or {};self.spellQueue={};local ready={}
    for _,job in ipairs(queue) do
      if job.due<=self.elapsed then ready[#ready+1]=job else self.spellQueue[#self.spellQueue+1]=job end
    end
    for _,job in ipairs(ready) do self:runSpell(job.node,job.ctx) end
    self.helpers=self.helpers or {}
    for i=#self.helpers,1,-1 do
      local h=self.helpers[i]
      if h and h.left>0 and self.elapsed>=h.next then
        local t=self:nearestEnemy(h.x,h.y,760)
        local ctx={x=h.x,y=h.y,tx=t and t.x or h.x+1,ty=t and t.y or h.y,target=t,index=h.ctx.index,ledger=h.ctx.ledger,summoned=true,remote=true}
        self:runSpell(h.node,ctx);h.left=h.left-1;h.next=self.elapsed+0.7
      end
      if h and h.left<=0 then table.remove(self.helpers,i);self:spellEvent(h.cast,"on_expire",h.x,h.y,h.ctx.index) end
    end
    self.spellFields=self.spellFields or {}
    for i=#self.spellFields,1,-1 do
      local f=self.spellFields[i]
      if f and self.elapsed<f.expires then
        if f.left>0 and self.elapsed>=f.next then
          local damage=f.cast.damage*(f.cast.vectors.dangerous and 1.5 or 1)
          for _,e in ipairs(self.enemies) do if e.hp>0 and U.distance2(e.x,e.y,f.x,f.y)<(f.radius+e.radius)^2 then self:damageEnemy(e,damage,f.index,f.cast.element,f.x,f.y,f.cast) end end
          if f.cast.vectors.dangerous and U.distance2(self.run.player.x,self.run.player.y,f.x,f.y)<(f.radius+self.run.player.radius)^2 then self:damagePlayer(damage*0.20,"Dangerous spell field","player_risk") end
          f.left=f.left-1;f.next=self.elapsed+0.5
        end
      elseif f then
        table.remove(self.spellFields,i)
        self:spellEvent(f.cast,"on_expire",f.x,f.y,f.index)
      end
    end
  end

  local castFocus=Combat.castFocus
  function Combat:castFocus(focus,index,target)
    local c=focus.compiled
    if c.version~=2 then return castFocus(self,focus,index,target) end
    local p=self.run.player;local ledger={remaining=64,total=math.max(1,c.actions),bonus=p.spellCharge or 0,masterworkScale=focus.masterwork and 1.45 or 1}
    if c.hasDamage then p.spellCharge=0 else ledger.bonus=0 end
    self:traceSpell(string.format("Cast: %.1f Mana / %.1f Heat paid up front",c.mana,c.strain))
    self:beginFocusCastAnimation(focus,c.form);focus.castPulse=1;self.game.audio:play("cast",1)
    local ctx={x=p.x,y=p.y,tx=target and target.x or p.aimX or p.x+1,ty=target and target.y or p.aimY or p.y,target=target,index=index,ledger=ledger}
    self.lastSpellContexts=self.lastSpellContexts or {};self.lastSpellContexts[index]=ctx
    for _,node in ipairs(c.program) do
      self:runSpell(node,ctx)
      if c.repeatCount==2 then self:scheduleSpell(node,ctx,0.18) end
    end
  end

  local damageEnemy=Combat.damageEnemy
  function Combat:damageEnemy(e,damage,index,element,x,y,c)
    if not c or not c.programV2 then return damageEnemy(self,e,damage,index,element,x,y,c) end
    if self.run.ended or e.hp<=0 then return end
    local player=self.run.player;local who=self.run.weaver
    if damage>0 and c.ledger and (c.ledger.bonus or 0)>0 then
      damage=damage+c.ledger.bonus;c.ledger.bonus=0
    end
    if who=="ivo" and U.distance2(e.x,e.y,player.x,player.y)<130^2 then damage=damage*1.25 end
    if who=="orra" and (e.burning or 0)>0 then damage=damage*1.25 end
    if who=="sen" and element and e.lastElement and e.lastElement~=element and self.elapsed>=(e.nextReaction or 0) then damage=damage*1.20;e.nextReaction=self.elapsed+0.5 end
    if element then e.lastElement=element;self.run.evidence[element]=true end
    if element=="force" and e.frozen>0 then damage=damage*(who=="nera" and 2.05 or 1.65);e.frozen=0;e.freezeBuild=0;self:recordReaction({id="shatter",label="SHATTER",x=e.x,y=e.y}) end
    local safe={suppressElement=true,suppressStatus=true,suppressTrigger=true}
    damageEnemy(self,e,damage,index,element,x,y,safe)
    if element=="ember" then e.burning=3.2;e.burnPower=2.4
    elseif element=="brine" then e.wet=4;e.burning=0
    elseif element=="acid" then e.acid=math.min(0.30,(e.acid or 0)+0.10);e.acidTime=0
    elseif element=="frost" then
      e.freezeBuild=(e.freezeBuild or 0)+(e.wet>0 and 2 or 1)*(who=="nera" and 1.5 or 1)
      e.chilled=2
      if e.freezeBuild>=3 then e.frozen=e.isBoss and 0.6 or 2.5;e.freezeBuild=0 end
    elseif element=="wind" then local nx,ny=U.normalize(e.x-(x or player.x),e.y-(y or player.y));e.x=e.x+nx*(e.isBoss and 4 or 24);e.y=e.y+ny*(e.isBoss and 4 or 24) end
    if element=="storm" and e.wet>0 and not c.arc then
      local count=0
      for _,other in ipairs(self.enemies) do
        if other~=e and other.hp>0 and U.distance2(e.x,e.y,other.x,other.y)<175^2 and count<2 then
          count=count+1;damageEnemy(self,other,6,index,"storm",e.x,e.y,{suppressElement=true,suppressStatus=true,suppressTrigger=true})
          self.particles[#self.particles+1]={kind="line",x=e.x,y=e.y,x2=other.x,y2=other.y,life=0.18,maxLife=0.18,color=self:elementColor("storm"),width=3}
        end
      end
    end
    if element=="ember" then
      local cell=self.materials:getCell(e.x,e.y,false)
      if cell and (cell.oil or 0)>0.08 then self.materials:deposit(e.x,e.y,"fire",0.35,c.vectors and c.vectors.dangerous and "player_risk" or "player",12);cell.oil=math.max(0,cell.oil-0.2) end
    end
    if (c.chainCount or 0)>0 and not c.arc then
      local count=0
      for _,other in ipairs(self.enemies) do
        if other~=e and other.hp>0 and U.distance2(e.x,e.y,other.x,other.y)<165^2 and count<c.chainCount then
          count=count+1;local arc=U.copy(c);arc.arc=true;arc.handlers={};arc.chainCount=0
          self:damageEnemy(other,damage*0.6,index,element,e.x,e.y,arc)
        end
      end
    end
    self:spellEvent(c,"on_hit",e.x,e.y,index,e)
    if e.hp<=0 then self:spellEvent(c,"on_kill",e.x,e.y,index,e) end
  end

  local applyUtilities=Combat.applyUtilities
  function Combat:applyUtilities(x,y,utilities,index,c)
    local p=self.run.player
    if c and c.programV2 then
      if utilities.ward and self.run.weaver=="vey" then p.spellCharge=math.min(20,(p.spellCharge or 0)+math.max(0,p.ward+utilities.ward-p.maxWard)) end
      if utilities.transmute then self.materials:clearDanger(x,y,90*(c.utilityRadius or 1)) end
    end
    return applyUtilities(self,x,y,utilities,index,c)
  end

  local applyElement=Combat.applyElement
  function Combat:applyElement(x,y,element,power,index,radius,allow,exclude)
    if self.run.rulesVersion==2 then return end
    return applyElement(self,x,y,element,power,index,radius,allow,exclude)
  end

  local fieldDamage=Combat.fieldDamage
  function Combat:fieldDamage(x,y,radius,damage,owner,cause)
    if owner=="player" or owner=="player_risk" then
      for _,e in ipairs(self.enemies) do if e.hp>0 and U.distance2(x,y,e.x,e.y)<(radius+e.radius)^2 then self:damageEnemy(e,damage,nil,nil,x,y,{suppressElement=true,suppressTrigger=true}) end end
      if owner=="player_risk" and U.distance2(x,y,self.run.player.x,self.run.player.y)<(radius+self.run.player.radius)^2 then self:damagePlayer(damage*0.20,cause,owner) end
      return
    end
    return fieldDamage(self,x,y,radius,damage,owner,cause)
  end

  local startWave=Combat.startWave
  function Combat:startWave(wave)
    self.spellQueue={};self.spellFields={};self.helpers={};self.spellTrace={};self.lastSpellContexts={}
    return startWave(self,wave)
  end

  function Combat:programOverload(focus,index,x,y)
    local c=Formula.compileProgram({"wind","pulse"},D.foci[focus.id],self.run.player.stats)
    if focus.id=="shield" or focus.id=="choir" then
      local p=self.run.player;p.ward=math.min(p.maxWard,p.ward+(focus.id=="shield" and 22 or 12))
    else
      local spell=focus.id=="needle_engine" and {"needle"} or focus.id=="surveyor" and {"beam"} or focus.id=="mortar_reliquary" and {"pulse"} or {"wind","pulse"}
      c=Formula.compileProgram(spell,D.foci[focus.id],self.run.player.stats)
      local context={x=x,y=y,tx=x+200,ty=y,index=index,ledger={remaining=64,total=1}}
      for _=1,focus.id=="mirror" and 2 or 1 do self:runSpell(c.program[1],context) end
    end
    local ctx=self.lastSpellContexts and self.lastSpellContexts[index]
    if ctx then
      for _,n in ipairs(focus.compiled.program) do
        if n.cast then
          for _,h in ipairs(n.cast.handlers) do if h.event=="on_overload" then self:runSpell(h.child,ctx) end end
        end
      end
    end
  end

  local drawWorld=Combat.drawWorld
  function Combat:drawWorld()
    drawWorld(self)
    local x,y,scale=self:worldCameraTransform()
    love.graphics.push();love.graphics.translate(x,y);love.graphics.scale(scale)
    for _,f in ipairs(self.spellFields or {}) do
      local color=self:elementColor(f.cast.element);love.graphics.setColor(color[1],color[2],color[3],0.16);love.graphics.circle("fill",f.x,f.y,f.radius)
      if f.cast.vectors.dangerous then love.graphics.setColor(1,0.25,0.12,0.9) else love.graphics.setColor(0.2,0.85,0.8,0.7) end
      love.graphics.circle("line",f.x,f.y,f.radius)
    end
    for _,h in ipairs(self.helpers or {}) do love.graphics.setColor(0.2,0.9,0.8,1);love.graphics.polygon("line",h.x,h.y-9,h.x+7,h.y,h.x,h.y+9,h.x-7,h.y) end
    love.graphics.pop()
  end
end
