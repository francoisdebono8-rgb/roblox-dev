-- The tournament's scenes in bubbles (DESIGN, passe 3, STORY-001): a scene
-- not yet seen (the player's NinjaStoryScene) plays as manga bubbles, one at
-- a time, over the village — the speaker's name on an ink tab, his line in
-- a white balloon, a red « ▶ » to go on, SKIP to pass it all. At its end (or
-- skipped) the client sends "StorySeen" {scene}. Never during a fight: the
-- hub only calls it while he walks (Client/HubClient).
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Story=require(Shared.Story)
local Text=require(Shared.Text)
local okB,Banter=pcall(function() return require(Shared.Banter) end)
if not okB then Banter=nil end
local Glass=require(script.Parent.Glass)

local S={}
S.__index=S

-- A scene's bubbles (pure): {who, line} each.
function S.lines(id,facts) return Story.lines(id,Banter,facts) end
-- What the lines may know of him: whether he wears a headband.
function S.facts()
	local bare=false
	pcall(function()
		local Shop=require(game:GetService("ReplicatedStorage").NinjaDuel.Shop)
		local worn=require(script.Parent.StylePreview).worn(game:GetService("Players").LocalPlayer.Character)
		if #worn==0 then return end
		bare=true
		for _,id in worn do
			local item=Shop.item(id)
			if item and item.slot=="headband" and not item.none then bare=false end
		end
	end)
	return {bareHead=bare}
end

-- (23/12, the playtest: a voice with nobody on the screen, a tail that hung
-- loose under the balloon) Who speaks is seen: his head live in a case at the
-- balloon's left (Client/FaceCam, the model that stands in the village), his
-- name on a tab as long as the name. Not in the village (yet), or several at
-- once (THE EIGHT): the tab alone.
S.SPEAKERS={["THE ŌTSUTSUKI"]="Otsutsuki",["ŌTSUTSUKI"]="Otsutsuki",["THE LOUDMOUTH"]="Legion",["THE HARD WORKER"]="Leaf"}
function S.speaker(who)
	local name=S.SPEAKERS[who or ""]
	local hub=name and workspace:FindFirstChild("NinjaDuelHub")
	local masters=hub and hub:FindFirstChild("Masters")
	local model=masters and masters:FindFirstChild(name)
	return if model and model:FindFirstChild("Head") then model else nil
end
S.CASE=132 -- the case's side, px

-- (DEV 26/12, the DESIGN's V8 « Dialogue ») While his screens are on, whoever speaks is there in the street, his words under
-- him (Client/TalkInk): two sentences of one voice are said together, the first louder; each stands his own way.
S.SHORT=64 -- (letters) longer, a sentence is alone on the strip
S.STANDS={Otsutsuki={{"Cross",.35}},Legion={{"Point",.24}},Leaf={{"Fist",.28}}}
-- (pure) The pages: {who, line, sub}.
function S.pages(lines)
	local out={}
	for _,l in lines do
		local last=out[#out]
		if last and last.who==l.who and not last.sub and (utf8.len(last.line) or 99)<=S.SHORT and (utf8.len(l.line or "") or 99)<=S.SHORT then last.sub=l.line
		else table.insert(out,{who=l.who,line=l.line or ""}) end
	end
	return out
end
-- Who is seen, how he stands, his name as it is written.
function S.cast(pages)
	local named=require(script.Parent.FightHud).named
	for _,p in pages do
		local name=S.SPEAKERS[p.who or ""]
		p.model=S.speaker(p.who)
		if name and not p.model then
			-- (not in the village yet: his portrait's body)
			local all=game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuelPortraits")
			local m=all and all:FindFirstChild(name);if m and m:FindFirstChild("HumanoidRootPart") then p.model=m end
		end
		p.moves=S.STANDS[name or ""]
		p.who=named(p.who)
	end
	return pages
end
-- (31/12, seen in Studio: the host's answer at his stadium was a small note at the foot of the screen) Someone of the village
-- answers him to his face: the same page as at the gate, before the one who is really there. His two sentences are said together.
-- False: he is not there, or not now (a page, a duel): the caller says it its own way.
S.EARSHOT=40
function S.said(who,text)
	local out={}
	for part in string.gmatch(text or "","[^%.!%?]+[%.!%?]*") do
		part=string.gsub(string.gsub(part,"^%s+",""),"%s+$","")
		if part~="" then table.insert(out,{who=who,line=part}) end
	end
	return out
end
function S:answer(who,text)
	local model=S.speaker(who)
	local pages=S.pages(S.said(who,text))
	if not model or #pages==0 or self:shown() or (self.may and not self.may()) then return false end
	local me=game:GetService("Players").LocalPlayer
	local a,b=me and me.Character and me.Character:FindFirstChild("HumanoidRootPart"),model:FindFirstChild("HumanoidRootPart")
	if not a or not b or (a.Position-b.Position).Magnitude>S.EARSHOT then return false end
	local ok,Talk=pcall(function() return require(script.Parent.TalkInk) end)
	if not ok then return false end
	for _,p in S.cast(pages) do p.here=true end
	local told,said=pcall(function() return Talk.play(pages,function() if self.onHide then self.onHide() end end) end)
	if not told then warn("[StoryScene] "..tostring(said)) end
	if not (told and said) then return false end
	self.ink=Talk
	return true
end
function S:holds()
	local ok,h=pcall(function() return self.ink~=nil and require(script.Parent.TalkLens).holds() end)
	return ok and h==true
end
-- The street was taken away (a duel, the forest): it will be told again.
function S:close() if self.ink and self.ink.on() then self.ink.close();self.id=nil end end

function S.new(kit,gui,send)
	local self=setmetatable({kit=kit,send=send},S)
	S.current=self
	local M=kit.MANGA
	self.M=M
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	local root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,1)
	root.ZIndex=74;root.Visible=false;root.Name="StoryScene"
	self.root=root
	-- the black bars of a cut scene, top and bottom
	kit.frame(root,UDim2.fromScale(0,0),UDim2.new(1,0,.09,0),M.ink,0).ZIndex=74
	kit.frame(root,UDim2.new(0,0,.91,0),UDim2.new(1,0,.09,0),M.ink,0).ZIndex=74
	-- (23/12, seen at a phone's size: they stopped square at the notch) the same two on
	-- the glass under the HUD, out to its edges
	local glass=Glass.of(gui)
	if glass then
		local bars=kit.frame(glass,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,1)
		bars.Name="StoryBars"
		kit.frame(bars,UDim2.fromScale(0,0),UDim2.new(1,0,.09,0),M.ink,0)
		kit.frame(bars,UDim2.new(0,0,.91,0),UDim2.new(1,0,.09,0),M.ink,0)
		Glass.follow(bars,root)
	end
	-- (seen in the game 26/11: too wide over his ninja) low, narrower, the words bigger
	local bubble=kit.frame(root,UDim2.new(.5,0,.76,0),UDim2.fromOffset(600,124),M.paper,0)
	bubble.AnchorPoint=Vector2.new(.5,.5);bubble.ZIndex=75;kit.corner(bubble,54)
	kit.create("UIStroke",bubble,{Color=M.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.pop=kit.create("UIScale",bubble,{Scale=1})
	local scale=kit.create("UIScale",root,{Scale=1})
	pcall(function()
		local function fit()
			local v=workspace.CurrentCamera.ViewportSize;self.pop.Scale=math.min(1,(v.X-24)/620)
			-- (23/12, drawn: the chapter's name under Roblox's own buttons)
			if self.title then self.title.Position=UDim2.new(0,if kit.clearBar then kit.clearBar(0,0,1,24,8) else 24,0,8) end
		end
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit);fit();self.fit=fit
	end)
	local case=kit.frame(bubble,UDim2.new(0,-S.CASE*.55,.5,-S.CASE/2),UDim2.fromOffset(S.CASE,S.CASE),M.cream,0)
	case.ZIndex=77;case.ClipsDescendants=true;case.Visible=false;case.Name="Speaker"
	kit.create("UIStroke",case,{Color=M.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.case=case
	local tab=kit.frame(bubble,UDim2.fromOffset(40,-22),UDim2.fromOffset(280,40),M.ink,0);tab.ZIndex=78;tab.Rotation=-2
	self.tab=tab
	self.who=kit.text(tab,"",UDim2.fromOffset(12,2),UDim2.new(1,-24,1,-4),26,M.cream,kit.TITLE_FONT);self.who.ZIndex=79
	self.line=kit.text(bubble,"",UDim2.fromOffset(30,24),UDim2.new(1,-110,1,-34),40,M.ink,kit.VOICE_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	self.line.TextScaled=true;self.line.ZIndex=76
	kit.create("UITextSizeConstraint",self.line,{MaxTextSize=42,MinTextSize=16})
	self.nextButton=kit.button(bubble,"▶",UDim2.new(1,-74,1,-74),UDim2.fromOffset(60,60),function() self:advance() end,M.red)
	self.nextButton.TextColor3=M.cream;self.nextButton.TextSize=30;self.nextButton.ZIndex=77
	self.skip=kit.button(root,"SKIP",UDim2.new(1,-150,.09,10),UDim2.fromOffset(130,48),function() self:finish() end,M.paper)
	self.skip.TextColor3=M.ink;self.skip.TextSize=24;self.skip.Font=kit.TITLE_FONT;self.skip.ZIndex=77
	kit.create("UIStroke",self.skip,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.title=kit.text(root,"",UDim2.new(0,24,0,8),UDim2.new(.6,0,.07,0),40,M.cream,kit.TITLE_FONT);self.title.ZIndex=76
	self.title.TextScaled=true
	if self.fit then pcall(self.fit) end
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
			if processed or not root.Visible then return end
			local k=input.KeyCode
			if k==Enum.KeyCode.Space or k==Enum.KeyCode.Return or k==Enum.KeyCode.E or k==Enum.KeyCode.ButtonA
				or input.UserInputType==Enum.UserInputType.MouseButton1 then self:advance()
			elseif k==Enum.KeyCode.Escape or k==Enum.KeyCode.ButtonB then self:finish() end
		end)
	end)
	return self
end

function S:shown() return self.root.Visible or (self.ink~=nil and self.ink.on()) end
-- The case films whoever speaks; the words leave it its room.
function S:film(who)
	local model=S.speaker(who)
	if model and self.cam==nil then
		local ok,cam=pcall(function() return require(script.Parent.FaceCam).new(self.case) end)
		self.cam=if ok and cam then cam else false
	end
	local shown=model~=nil and self.cam and true or false
	if shown then shown=pcall(self.cam.watch,self.cam,model) end
	self.case.Visible=shown
	local left=if shown then S.CASE*.45+14 else 30
	self.line.Position=UDim2.fromOffset(left,24);self.line.Size=UDim2.new(1,-left-80,1,-34)
	self.tab.Position=UDim2.fromOffset(if shown then S.CASE*.45+4 else 40,-22)
	if shown and not self.filming then
		self.filming=true
		task.spawn(function()
			while self.root.Visible and self.case.Visible do
				pcall(self.cam.step,self.cam,os.clock())
				task.wait()
			end
			self.filming=false
		end)
	end
end
function S:play(id,chapterName)
	self.id=id
	self.lines=S.lines(id,S.facts())
	self.at=1
	if #self.lines==0 then self:finish() return false end
	local ok,Talk=pcall(function() return require(script.Parent.TalkInk) end)
	if ok then
		local told,said=pcall(function() return Talk.play(S.cast(S.pages(self.lines)),function() self:finish() end) end)
		if told and said then self.ink=Talk;return true end
		if not told then warn("[StoryScene] "..tostring(said)) end
	end
	self.title.Text=Text.upper(chapterName or "")
	self.root.Visible=true
	self:draw()
	return true
end
function S:draw()
	local l=self.lines[self.at]
	if not l then return end
	self.who.Text=Text.upper(l.who or "")
	self.line.Text=l.line or ""
	pcall(function()
		local w=game:GetService("TextService"):GetTextSize(self.who.Text,self.who.TextSize,self.who.Font,Vector2.new(1000,60)).X
		self.tab.Size=UDim2.fromOffset(math.clamp(w+28,90,360),40)
	end)
	pcall(self.film,self,l.who)
	self.pop.Scale=self.pop.Scale*.85
	pcall(function()
		local v=workspace.CurrentCamera.ViewportSize
		game:GetService("TweenService"):Create(self.pop,TweenInfo.new(.16,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=math.min(1,(v.X-24)/620)}):Play()
	end)
end
function S:advance()
	if not self.root.Visible then return end
	self.at+=1
	if self.at>#self.lines then self:finish() else self:draw() end
end
function S:finish()
	if self.id then self.send("StorySeen",{scene=self.id}) end
	self.done=self.id
	self.id=nil
	self.root.Visible=false
	self.case.Visible=false
	if self.cam then pcall(self.cam.clear,self.cam) end
	if self.onHide then self.onHide() end
end

return S
