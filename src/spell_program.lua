local D=require("src.data")
local U=require("src.util")
local P={}

function P.compile(entries,focus,stats,legacy)
  stats=stats or {}; focus=focus or {capacity=12}
  local pos,slots=1,0
  local errors,ids,ranks,lines={},{},{},{}
  local function idAt(i) local e=entries[i];return type(e)=="table" and e.id or e end
  for _,entry in ipairs(entries) do
    local id=type(entry)=="table" and entry.id or entry;local rune=D.runes[id]
    if not rune then errors[#errors+1]="Unknown Rune: "..tostring(id)
    elseif not rune.structural then slots=slots+1;ids[#ids+1]=id;ranks[id]=math.max(ranks[id] or 0,type(entry)=="table" and entry.rank or 1) end
  end
  if slots>focus.capacity then errors[#errors+1]="This Focus has no free sockets." end
  if #entries>48 then errors[#errors+1]="Too many group boundaries." end
  local groups={}
  local parse
  parse=function(depth,inherited)
    if depth>6 then errors[#errors+1]="At most six nested groups.";pos=#entries+1;return nil end
    local start=pos
    local prefix=U.copy(inherited or {})
    while pos<=#entries do
      local id=idAt(pos);local r=D.runes[id]
      if not r then pos=pos+1;return nil end
      if r.class=="element" or r.class=="vector" or r.class=="utility" then prefix[#prefix+1]=entries[pos];pos=pos+1 else break end
    end
    local id=idAt(pos);local r=D.runes[id]
    local node
    if id=="double_cast" or id=="repeat_cast" or id=="delay" or id=="if_wet" then
      local operator=entries[pos];pos=pos+1;node={kind=id,rank=type(operator)=="table" and operator.rank or 1,children={},depth=depth}
      local amount=id=="double_cast" and 2 or 1
      for _=1,amount do local child=parse(depth+1,prefix);if child then node.children[#node.children+1]=child end end
      if #node.children~=amount then errors[#errors+1]=r.name.." needs "..amount.." complete spell(s)." end
      node.mana=r.mana or 0;node.heat=r.strain or 0;node.actions=0
      for _,child in ipairs(node.children) do
        local n=id=="repeat_cast" and 2 or 1
        local cost=n==2 and stats.weaver=="kest" and 1.75 or n
        node.mana=node.mana+child.mana*cost;node.heat=node.heat+child.heat*cost;node.actions=node.actions+child.actions*n
      end
    else
      if r and r.class=="form" then prefix[#prefix+1]=entries[pos];pos=pos+1
      elseif #prefix==0 or not (D.runes[type(prefix[#prefix])=="table" and prefix[#prefix].id or prefix[#prefix]].class=="utility") then
        errors[#errors+1]="Add an Attack or Support to this group.";if pos<=#entries then pos=pos+1 end;return nil
      end
      local simple={};local mana,heat,damage=0,0,0
      for _,e in ipairs(prefix) do
        local rid=type(e)=="table" and e.id or e;local rr=D.runes[rid];local rank=type(e)=="table" and e.rank or 1
        simple[#simple+1]={id=rid,rank=1}
        local discount=stats.weaver=="mara" and rr.class=="vector" and 0.75 or 1
        mana=mana+(rr.mana or 0)*(1+(rank-1)*0.10)*discount
        heat=heat+(rr.strain or 0)*(1+(rank-1)*0.10)
        damage=damage+(rr.damage or 0)*(1+(rank-1)*0.25)
      end
      local chain=0
      for i=#simple,1,-1 do if simple[i].id=="chain" then chain=chain+3;table.remove(simple,i) end end
      local leafFocus=U.copy(focus);leafFocus.areaMultiplier=nil
      local c=legacy(simple,leafFocus,stats)
      c.chainCount=math.min(6,chain)
      if (c.form=="pulse" or c.form=="blade") and focus.areaMultiplier then c.area=c.area*focus.areaMultiplier;c.range=c.range*focus.areaMultiplier end
      if c.vectors.dangerous and c.form~="field" then errors[#errors+1]="Dangerous works with Field." end
      -- Field and child-program Summon are native v2 actions.
      if c.form=="field" then c.range=70 end
      if c.form=="familiar" and #prefix>1 then errors[#errors+1]="Put effects, modifiers and supports inside the Summon child spell." end
      for _,err in ipairs(c.errors) do errors[#errors+1]=err end
      c.damage=damage*(1+(stats.power or 0));c.programV2=true;c.handlers={}
      c.range=c.form=="field" and 70*c.area or c.range
      for _,e in ipairs(prefix) do local rid=type(e)=="table" and e.id or e;local rr=D.runes[rid];local rank=type(e)=="table" and e.rank or 1
        if rr.class=="utility" then c.utilities[rr.utility]=(c.utilities[rr.utility] or 0)*(1+(rank-1)*0.25) end
      end
      node={kind="action",entries=U.copy(prefix),cast=c,mana=mana,heat=heat,actions=1,depth=depth}
      if c.form=="familiar" then
        node.summon=parse(depth+1,{})
        if not node.summon then errors[#errors+1]="Summon needs a child spell." else
          node.casts=focus.summonCasts or 4;node.mana=node.mana+node.summon.mana*node.casts;node.heat=node.heat+node.summon.heat*node.casts;node.actions=node.actions+node.summon.actions*node.casts
        end
      end
      while idAt(pos)=="on_hit" or idAt(pos)=="on_kill" or idAt(pos)=="on_expire" or idAt(pos)=="on_overload" do
        local event=idAt(pos);local eventEntry=entries[pos];pos=pos+1
        if event=="on_overload" and depth>0 then errors[#errors+1]="On Overload must attach to a top-level Attack or Support." end
        if event=="on_expire" and c.form~="needle" and c.form~="mortar" and c.form~="field" and c.form~="familiar" then errors[#errors+1]="On Expire needs Bolt, Bomb, Field or Summon." end
        if (event=="on_hit" or event=="on_kill") and (c.form=="utility" or c.form=="familiar") then errors[#errors+1]="Put hit and kill events on a damaging child Attack." end
        local child=parse(depth+1,{})
        if child then
          node.cast.handlers[#node.cast.handlers+1]={event=event,rank=type(eventEntry)=="table" and eventEntry.rank or 1,child=child}
          node.mana=node.mana+child.mana+(D.runes[event].mana or 0)
          node.heat=node.heat+child.heat+(D.runes[event].strain or 0);node.actions=node.actions+child.actions
        end
      end
    end
    if idAt(pos)=="end_group" then pos=pos+1 end
    groups[#groups+1]={first=start,last=pos-1}
    return node
  end
  local roots={}
  if #errors==0 then
    while pos<=#entries do local before=pos;local n=parse(0,{});if n then roots[#roots+1]=n end;if pos<=before then break end end
  end
  local first
  local damaging=false
  local function visit(n,indent,eventDepth)
    if not n then return end
    if eventDepth>3 then errors[#errors+1]="At most three nested event levels." end
    local label=n.kind=="action" and table.concat(n.cast.steps," > ") or D.runes[n.kind].name
    lines[#lines+1]=string.rep("  ",indent)..label
    if n.cast then
      first=first or n.cast
      damaging=damaging or n.cast.damage>0
      if n.summon then visit(n.summon,indent+1,eventDepth+1) end
      for _,h in ipairs(n.cast.handlers) do lines[#lines+1]=string.rep("  ",indent+1)..D.runes[h.event].name;visit(h.child,indent+2,eventDepth+1) end
    else for _,child in ipairs(n.children) do visit(child,indent+1,eventDepth) end end
  end
  local mana,heat,actions=0,0,0
  for _,n in ipairs(roots) do mana=mana+n.mana;heat=heat+n.heat;actions=actions+n.actions;visit(n,0,0) end
  local echo=focus.echoCount or 1
  local echoCost=echo==2 and stats.weaver=="kest" and 1.75 or echo
  mana=mana*echoCost;heat=heat*echoCost;actions=actions*echo
  if focus.reservoir and mana>focus.reservoir then errors[#errors+1]="Spell costs more Mana than this Focus holds." end
  if actions>64 then errors[#errors+1]="Spell exceeds the 64-action budget." end
  if #roots==0 then errors[#errors+1]="Add an Attack or Support Rune." end
  local result=U.copy(first or {form="utility",damage=0,area=1,range=0,reach=1,projectileCount=1,pierce=0,vectors={},utilities={},payload={}})
  result.version=2;result.program=roots;result.ids=ids;result.ranks=ranks;result.lines=lines;result.steps=lines
  result.errors=errors;result.valid=#errors==0;result.mana=math.max(1,mana);result.strain=math.max(1,heat);result.repeatCount=echo;result.actions=actions
  result.hasDamage=damaging
  result.groups=groups
  result.name=table.concat(lines," / ")
  return result
end

return P
