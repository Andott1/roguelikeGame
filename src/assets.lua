local C = require("src.config")

local Assets = {}
Assets.__index = Assets

local function loadImage(path, repeatable, filter)
  if not love.filesystem.getInfo(path) then return nil end
  local ok,image=pcall(love.graphics.newImage,path)
  if not ok or not image then return nil end
  filter=filter or "linear"
  image:setFilter(filter,filter,filter=="nearest" and 1 or 8)
  if repeatable then image:setWrap("repeat","repeat") end
  return image
end

local function loadAtlas(path, columns, rows, filter)
  if not love.filesystem.getInfo(path) then return nil end
  local ok, image = pcall(love.graphics.newImage, path)
  if not ok or not image then return nil end
  filter=filter or "linear"
  image:setFilter(filter,filter,filter=="nearest" and 1 or 4)
  local cellWidth = image:getWidth() / columns
  local cellHeight = image:getHeight() / rows
  local quads = {}
  for row=0,rows-1 do
    for column=0,columns-1 do
      quads[#quads+1] = love.graphics.newQuad(column*cellWidth,row*cellHeight,cellWidth,cellHeight,image:getDimensions())
    end
  end
  return {image=image,columns=columns,rows=rows,cellWidth=cellWidth,cellHeight=cellHeight,quads=quads}
end

function Assets.new()
  local self=setmetatable({},Assets)
  self.weavers=loadAtlas("game_assets/sprites/weaverModels-Sheet.png",4,2,"nearest")
  self.enemies=loadAtlas("game_assets/sprites/enemies.png",4,3)
  local pixelFoci=loadAtlas("game_assets/sprites/focus/FocusBase_Sheet.png",10,1,"nearest")
  self.foci=pixelFoci or loadAtlas("game_assets/sprites/foci.png",5,2)
  self.focusPixelArt=pixelFoci~=nil
  self.focusCasts={
    surveyor=loadAtlas("game_assets/sprites/focus/FocusBaseCast_SurveyorLens.png",6,1,"nearest"),
    coil=loadAtlas("game_assets/sprites/focus/FocusBaseCast_CrucibleCoil.png",6,1,"nearest"),
    bell=loadAtlas("game_assets/sprites/focus/FocusBaseCast_PilgrimBell.png",6,1,"nearest"),
    needle_engine=loadAtlas("game_assets/sprites/focus/FocusBaseCast_NeedleEngine.png",6,1,"nearest"),
    mortar_reliquary=loadAtlas("game_assets/sprites/focus/FocusBaseCast_MortarReliquary.png",6,1,"nearest"),
    mirror=loadAtlas("game_assets/sprites/focus/FocusBaseCast_MirrorSpindle.png",6,1,"nearest"),
    shield=loadAtlas("game_assets/sprites/focus/FocusBaseCast_GravenShield.png",6,1,"nearest"),
    maw=loadAtlas("game_assets/sprites/focus/FocusBaseCast_MawLantern.png",6,1,"nearest"),
    orrery=loadAtlas("game_assets/sprites/focus/FocusBaseCast_VolatileOrrery.png",6,1,"nearest"),
    choir=loadAtlas("game_assets/sprites/focus/FocusBaseCast_RootedChoir.png",6,1,"nearest"),
  }
  self.specialistsBosses=loadAtlas("game_assets/sprites/specialists-bosses.png",4,2)
  self.effects=loadAtlas("game_assets/vfx/effects.png",4,2)
  self.impacts=loadAtlas("game_assets/vfx/impacts.png",4,2)
  self.combatFeedback=loadAtlas("game_assets/vfx/combat-feedback.png",4,2)
  self.materialFields=loadAtlas("game_assets/vfx/material-fields.png",4,2)
  self.fieldStatus=loadAtlas("game_assets/vfx/field-status.png",4,2)
  self.arenas={
    foundry=loadImage("game_assets/environment/crucible-foundry.png"),
    foundryMap=loadImage("game_assets/environment/crucible-foundry-test-map-expanded.png",false,"nearest"),
  foundryFloorTile=loadImage("game_assets/tilesets/Tile.png",false,"nearest"),
  foundryWallTile=loadImage("game_assets/tilesets/Wall.png",false,"nearest"),
    archive=loadImage("game_assets/environment/drowned-archive.png"),
    garden=loadImage("game_assets/environment/glass-garden.png"),
  }
  self.menuBackdrop=loadImage("game_assets/ui/workshop-backdrop.png")
  self.uiTexture=loadImage("game_assets/ui/iron-texture.png",true)
  self.weaverIndex={mara=1,ivo=2,sen=3,orra=4,pell=5,vey=6,kest=7,nera=8}
  -- Visible feet sit a few pixels above the 96x96 cell edge; keep UI baselines stable.
  self.weaverVisibleBottom={91,89,91,90,91,90,90,90}
  self.enemyIndex={ashling=1,mite=2,wickrunner=3,silt=4,guard=5,bell=6,scribe=7,rime=8,moth=9,wraith=10,hound=11,thief=12}
  self.focusIndex={surveyor=1,coil=2,bell=3,needle_engine=4,mortar_reliquary=5,mirror=6,shield=7,maw=8,orrery=9,choir=10}
  self.specialistBossIndex={bailiff=1,leech=2,thaw=3,null=4,vapor=5,kilnheart=6,tidemaw=7,choir=8}
  self.effectIndex={needle=1,ember=2,frost=3,storm=4,acid=5,brine=6,overload=7,aether=8}
  self.impactIndex={cast=1,impact=2,ward=3,steam=4,acid=5,force=6,danger=7,masterwork=8}
  self.combatFeedbackIndex={enemy_bolt=1,enemy_charge=2,boss_slam=3,boss_beam=4,focus_charge=5,hit_spark=6,elite_aura=7,boss_phase=8}
  self.materialFieldIndex={water=1,brine=2,acid=3,oil=4,resin=4,fire=5,ice=6,steam=7,metal=8}
  self.fieldStatusIndex={player=1,elite=2,wet=3,frozen=4,acid=5,hostile=6,warning=7,target=8}
  self.ready=self.weavers~=nil and self.enemies~=nil and self.effects~=nil
  self.focusAnimationReady=self.focusPixelArt
  for id in pairs(self.focusIndex) do self.focusAnimationReady=self.focusAnimationReady and self.focusCasts[id]~=nil end
  self.environmentReady=self.arenas.foundry~=nil and self.arenas.archive~=nil and self.arenas.garden~=nil and self.menuBackdrop~=nil and self.uiTexture~=nil and self.impacts~=nil and self.combatFeedback~=nil and self.materialFields~=nil and self.fieldStatus~=nil and self.foci~=nil and self.specialistsBosses~=nil
  return self
end

function Assets:drawImage(image,x,y,w,h,alpha)
  if not image then return false end
  love.graphics.setColor(1,1,1,alpha or 1)
  love.graphics.draw(image,x,y,0,w/image:getWidth(),h/image:getHeight())
  return true
end

function Assets:drawFoundryTile(kind,x,y,size,alpha)
  local image=kind=="wall" and self.arenas and self.arenas.foundryWallTile or self.arenas and self.arenas.foundryFloorTile
  if not image then return false end
  love.graphics.setColor(1,1,1,alpha or 1)
  local tileSize=size or 32
  love.graphics.draw(image,x,y,0,tileSize/image:getWidth(),tileSize/image:getHeight())
  return true
end
function Assets:drawFoundryMap(x,y,w,h,alpha)
  return self:drawImage(self.arenas and self.arenas.foundryMap,x or 0,y or 0,w or C.virtualWidth,h or C.virtualHeight,alpha or 1)
end

function Assets:drawArena(id,x,y,w,h,alpha)
  return self:drawImage(self.arenas and self.arenas[id],x,y,w,h,alpha)
end

function Assets:drawMenuBackdrop(x,y,w,h,alpha)
  return self:drawImage(self.menuBackdrop,x,y,w,h,alpha)
end

function Assets:drawAtlas(atlas,index,x,y,size,rotation,alpha,flip,scaleX,scaleY)
  if not atlas or not atlas.quads[index] then return false end
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/atlas.cellHeight
  local xScale=scale*(scaleX or 1)*(flip and -1 or 1)
  local yScale=scale*(scaleY or 1)
  love.graphics.draw(atlas.image,atlas.quads[index],x,y,rotation or 0,xScale,yScale,atlas.cellWidth/2,atlas.cellHeight)
  return true
end

function Assets:drawWeaver(id,x,y,size,alpha,flip,scaleX,scaleY,rotation)
  return self:drawAtlas(self.weavers,self.weaverIndex[id],x,y,size,rotation,alpha,flip,scaleX,scaleY)
end

function Assets:drawWeaverAligned(id,x,baseline,size,alpha,flip,scaleX,scaleY,rotation)
  local index=self.weaverIndex[id]
  local cellHeight=self.weavers and self.weavers.cellHeight or 96
  local verticalScale=(size/cellHeight)*(scaleY or 1)
  local visibleBottom=self.weaverVisibleBottom and self.weaverVisibleBottom[index] or cellHeight
  local anchorY=baseline+(cellHeight-visibleBottom)*verticalScale
  return self:drawAtlas(self.weavers,index,x,anchorY,size,rotation,alpha,flip,scaleX,scaleY)
end

function Assets:drawEnemy(id,x,y,size,alpha,flip,scaleX,scaleY,rotation)
  return self:drawAtlas(self.enemies,self.enemyIndex[id],x,y,size,rotation,alpha,flip,scaleX,scaleY)
end

function Assets:drawFocus(id,x,y,size,alpha,rotation,castFrame)
  local atlas,index=self.foci,self.focusIndex[id]
  local cast=self.focusCasts and self.focusCasts[id]
  if cast and castFrame then
    atlas=cast
    index=math.max(1,math.min(#cast.quads,math.floor(castFrame)))
  end
  if not atlas or not atlas.quads[index] then return false end
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/atlas.cellWidth
  love.graphics.push()
  love.graphics.translate(x,y)
  love.graphics.rotate(rotation or 0)
  love.graphics.draw(atlas.image,atlas.quads[index],0,0,0,scale,scale,atlas.cellWidth/2,atlas.cellHeight/2)
  love.graphics.pop()
  return true
end

function Assets:drawSpecialistBoss(id,x,y,size,alpha,flip,scaleX,scaleY,rotation)
  return self:drawAtlas(self.specialistsBosses,self.specialistBossIndex[id],x,y,size,rotation,alpha,flip,scaleX,scaleY)
end

function Assets:effectForElement(element)
  if element=="force" then return self.effectIndex.needle end
  return self.effectIndex[element] or self.effectIndex.needle
end

function Assets:effectForColor(color)
  if not color then return self.effectIndex.needle end
  local candidates={
    {C.colors.fire,self.effectIndex.ember},{C.colors.danger,self.effectIndex.ember},{C.colors.ice,self.effectIndex.frost},
    {{0.40,0.72,1,1},self.effectIndex.storm},{C.colors.acid,self.effectIndex.acid},{C.colors.brine,self.effectIndex.brine},
    {C.colors.magenta,self.effectIndex.overload},{C.colors.cyan,self.effectIndex.aether},
  }
  local best,bestDistance=self.effectIndex.needle,math.huge
  for _,candidate in ipairs(candidates) do
    local c=candidate[1]
    local distance=(color[1]-c[1])^2+(color[2]-c[2])^2+(color[3]-c[3])^2
    if distance<bestDistance then best,bestDistance=candidate[2],distance end
  end
  return best
end

function Assets:drawEffect(index,x,y,size,rotation,alpha)
  if not self.effects or not self.effects.quads[index] then return false end
  local previousMode,previousAlpha=love.graphics.getBlendMode()
  love.graphics.setBlendMode("add","alphamultiply")
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/self.effects.cellHeight
  love.graphics.draw(self.effects.image,self.effects.quads[index],x,y,rotation or 0,scale,scale,self.effects.cellWidth/2,self.effects.cellHeight/2)
  love.graphics.setBlendMode(previousMode,previousAlpha)
  return true
end

function Assets:drawImpact(id,x,y,size,rotation,alpha)
  local index=type(id)=="number" and id or self.impactIndex[id]
  if not self.impacts or not self.impacts.quads[index] then return false end
  local previousMode,previousAlpha=love.graphics.getBlendMode()
  love.graphics.setBlendMode("add","alphamultiply")
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/self.impacts.cellHeight
  love.graphics.draw(self.impacts.image,self.impacts.quads[index],x,y,rotation or 0,scale,scale,self.impacts.cellWidth/2,self.impacts.cellHeight/2)
  love.graphics.setBlendMode(previousMode,previousAlpha)
  return true
end

function Assets:drawCombatEffect(id,x,y,size,rotation,alpha)
  local index=type(id)=="number" and id or self.combatFeedbackIndex[id]
  if not self.combatFeedback or not self.combatFeedback.quads[index] then return false end
  local previousMode,previousAlpha=love.graphics.getBlendMode()
  love.graphics.setBlendMode("add","alphamultiply")
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/self.combatFeedback.cellHeight
  love.graphics.draw(self.combatFeedback.image,self.combatFeedback.quads[index],x,y,rotation or 0,scale,scale,self.combatFeedback.cellWidth/2,self.combatFeedback.cellHeight/2)
  love.graphics.setBlendMode(previousMode,previousAlpha)
  return true
end

function Assets:drawMaterial(id,x,y,size,rotation,alpha,tint)
  local index=self.materialFieldIndex[id]
  if not self.materialFields or not self.materialFields.quads[index] then return false end
  local previousMode,previousAlpha=love.graphics.getBlendMode()
  love.graphics.setBlendMode("add","alphamultiply")
  local color=tint or {1,1,1,1}
  love.graphics.setColor(color[1] or 1,color[2] or 1,color[3] or 1,alpha or 1)
  local scale=size/self.materialFields.cellHeight
  love.graphics.draw(self.materialFields.image,self.materialFields.quads[index],x,y,rotation or 0,scale,scale,self.materialFields.cellWidth/2,self.materialFields.cellHeight/2)
  love.graphics.setBlendMode(previousMode,previousAlpha)
  return true
end

function Assets:drawFieldStatus(id,x,y,size,rotation,alpha)
  local index=self.fieldStatusIndex[id]
  if not self.fieldStatus or not self.fieldStatus.quads[index] then return false end
  local previousMode,previousAlpha=love.graphics.getBlendMode()
  love.graphics.setBlendMode("add","alphamultiply")
  love.graphics.setColor(1,1,1,alpha or 1)
  local scale=size/self.fieldStatus.cellHeight
  love.graphics.draw(self.fieldStatus.image,self.fieldStatus.quads[index],x,y,rotation or 0,scale,scale,self.fieldStatus.cellWidth/2,self.fieldStatus.cellHeight/2)
  love.graphics.setBlendMode(previousMode,previousAlpha)
  return true
end

return Assets
