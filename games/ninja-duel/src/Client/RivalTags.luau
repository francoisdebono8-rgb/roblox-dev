-- The village's rivals as this screen sees them (24/12, DEC-070; the server stands
-- them in the streets: Server/SoloPlay, Server/Rivals; who they are: Shared/Rivals).
--   * from afar, over his head: his rank's emblem and his name, so a ranked duel is
--     seen from the end of the street; the one who is next on the walker's ladder in
--     his chakra's colour, with NEXT; close by, his line takes its place (Client/
--     SoloView's bubble) and the prompt says his rating;
--   * he stands as his kit does (its Rest, else its guard); the walker comes near:
--     he turns to him and takes his guard.
-- Presentation only: nothing here reaches the server.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Tags={}
Tags.__index=Tags
Tags.SEEN=170     -- studs: the tag's reach
Tags.CLOSE=26     -- nearer, his line is there: the tag steps aside
Tags.GUARD=34     -- he takes his guard
Tags.MOVED=150    -- studs from the lens within which his body moves
Tags.TURN=5       -- how fast he turns to the walker (1/s)
Tags.BLEND=.35    -- s from his rest to his guard
local MOTOR={Right="RightShoulder",Left="LeftShoulder"}

-- (pure) What the tag says of the rival `id`: his name, his rank's id, whether he is
-- the next one; nil: nobody of that name. `ladder`: the player's (kits.ladder).
function Tags.facts(id,rating,ladder)
	local Shared=game:GetService("ReplicatedStorage").NinjaDuel
	local Rivals,Ranked=require(Shared.Rivals),require(Shared.Ranked)
	local r=Rivals.of(id)
	if not r then return nil end
	local rank=Ranked.rank(rating or r.rating)
	return {name=r.name,rank=rank.id,rating=rating or r.rating,next=type(ladder)=="table" and ladder.next==id}
end
-- (24/12, Studio: down a street, one name over another, and an emblem in the middle of a
-- line said nearby) (pure) What shows of `list` ({x, y, far, w, h}: px on the screen, the
-- nearest first): each one that does not cover a nearer one. Returns {[i]=shown}.
Tags.BOX=Vector2.new(150,64)
Tags.LINE=Vector2.new(250,84)
function Tags.room(list)
	local out,kept={},{}
	for i,a in list do
		local clear=true
		for _,b in kept do
			if math.abs(a.x-b.x)<(a.w+b.w)/2 and math.abs(a.y-b.y)<(a.h+b.h)/2 then clear=false break end
		end
		out[i]=clear
		if clear then table.insert(kept,a) end
	end
	return out
end
-- (pure) His yaw after `dt` seconds, turning to `goal` the short way round.
function Tags.turn(yaw,goal,dt)
	local d=(goal-yaw+math.pi)%(2*math.pi)-math.pi
	return yaw+d*(1-math.exp(-Tags.TURN*dt))
end

-- `kit`: UI.kit; `active()`: he walks the village; `ladder()`: his ladder or nil;
-- `colour()`: his chakra's colour; `seen(list)`: who stands where, told four times a
-- second ({id, position, next}: the round map's dots, Client/MiniMap.people).
function Tags.new(kit,holder,active,ladder,colour,seen)
	return setmetatable({kit=kit,holder=holder,active=active or function() return true end,ladder=ladder or function() return nil end,
		colour=colour or function() return kit.palette.gold end,seen=seen,live={}},Tags)
end
-- Where the rival `id` stands now, or nil: not in the streets.
function Tags:where(id)
	for model,e in self.live do if e.id==id and model.Parent and e.body then return e.body.Position end end
	return nil
end
-- (DESIGN 25/12) his body in the street (the menu's portrait of who waits)
function Tags:body(id)
	for model,e in self.live do if e.id==id and model.Parent then return model end end
	return nil
end
function Tags:build(model,facts)
	local K=self.kit
	local P=K.palette
	local head=model:FindFirstChild("Head") or model.PrimaryPart
	if not head then return nil end
	local gui=Instance.new("BillboardGui")
	gui.Name="RivalTag";gui.Adornee=head;gui.Size=UDim2.fromOffset(200,66);gui.StudsOffset=Vector3.new(0,1.4,0);gui.SizeOffset=Vector2.new(0,.5)
	gui.MaxDistance=Tags.SEEN;gui.LightInfluence=0;gui.AlwaysOnTop=false;gui.ResetOnSpawn=false
	-- (31/12) with the DESIGN's screens: his rank's plate, the street's own letters (Client/StreetInk)
	local Street=require(script.Parent.StreetInk)
	local ink=Street.on()
	if ink then require(script.Parent.RankPlate).new(gui,facts.rank,30,{Position=UDim2.fromOffset(100,17)}) else K.rankBadge(gui,facts.rank,34,UDim2.fromOffset(83,0)) end
	local name=K.text(gui,facts.name,UDim2.fromOffset(0,34),UDim2.fromOffset(200,18),16,P.paper,K.TITLE_FONT,Enum.TextXAlignment.Center)
	K.create("UIStroke",name,{Color=P.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	local line=K.text(gui,"",UDim2.fromOffset(0,51),UDim2.fromOffset(200,15),13,P.gold,K.STRONG_FONT or K.BODY_FONT,Enum.TextXAlignment.Center)
	K.create("UIStroke",line,{Color=P.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	if ink then
		local C=require(script.Parent.Ink).C
		Street.word(name,{16,"strong",C.ivory});Street.word(line,{13,"half",C.haze})
	end
	gui.Parent=self.holder
	return gui,name,line,ink
end
function Tags:drop(model)
	local e=self.live[model]
	if not e then return end
	self.live[model]=nil
	if e.gui then e.gui:Destroy() end
end
-- Every quarter second: who is there, what is said over him.
function Tags:refresh(root,eye)
	local hub=(root or workspace):FindFirstChild("NinjaDuelHub")
	local holder=hub and hub:FindFirstChild("Masters")
	local seen={}
	local active=self.active()
	local ladder=self.ladder()
	for _,model in (holder and holder:GetChildren()) or {} do
		local id=model:GetAttribute("NinjaRival")
		if id==nil then continue end
		seen[model]=true
		local facts=Tags.facts(id,model:GetAttribute("NinjaRivalRating"),ladder)
		if not facts then continue end
		local e=self.live[model]
		if not e then
			local gui,name,line,ink=self:build(model,facts)
			local body=model.PrimaryPart or model:FindFirstChild("HumanoidRootPart")
			e={gui=gui,name=name,line=line,id=id,body=body,kit=nil,j=nil,ink=ink}
			self.live[model]=e
		end
		e.next=facts.next
		local C=if e.ink then require(script.Parent.Ink).C else nil
		if e.name then e.name.TextColor3=if facts.next then self.colour() elseif C then C.ivory else self.kit.palette.paper end
		if e.line then
			e.line.Text=(if not facts.next then "" elseif C then "Next, " else "NEXT  •  ")..tostring(facts.rating)
			e.line.TextColor3=if facts.next then self.colour() elseif C then C.haze else self.kit.palette.gold
		end
		if e.gui then
			e.far=if eye and e.body then (e.body.Position-eye).Magnitude else 0
			e.shown=active and e.far>Tags.CLOSE
			if not self.lens then e.gui.Enabled=e.shown end
		end
	end
	for model in table.clone(self.live) do if not seen[model] or not model.Parent then self:drop(model) end end
	if self.lens then self:spread(holder,eye) end
	if self.seen then
		local list={}
		for _,e in self.live do if e.body then table.insert(list,{id=e.id,position=e.body.Position,next=e.next}) end end
		self.seen(list)
	end
end
-- Who shows his name now: not over a nearer one's, nor over a line said close by (his
-- own, or a challenger's). `self.lens(point)`: px on the screen and whether it is seen.
function Tags:spread(holder,eye)
	local list={}
	local function put(at,far,size,e)
		local x,y,front=self.lens(at)
		if front then table.insert(list,{x=x,y=y,far=far,w=size.X,h=size.Y,e=e}) elseif e then e.gui.Enabled=false end
	end
	for _,e in self.live do
		if not e.gui or not e.body then continue end
		if e.shown and e.far<=Tags.SEEN then put(e.body.Position+Vector3.new(0,4.6,0),e.far,Tags.BOX,e)
		else
			e.gui.Enabled=e.shown==true
			if e.far<=Tags.CLOSE then put(e.body.Position+Vector3.new(0,4.6,0),e.far,Tags.LINE) end
		end
	end
	for _,m in (holder and holder:GetChildren()) or {} do
		if m:GetAttribute("NinjaChallenge")~=nil and m:GetAttribute("NinjaRival")==nil then
			local body=m.PrimaryPart or m:FindFirstChild("HumanoidRootPart")
			local far=body and eye and (body.Position-eye).Magnitude or math.huge
			if far<90 then put(body.Position+Vector3.new(0,5,0),far,Tags.LINE) end
		end
	end
	table.sort(list,function(a,b) return a.far<b.far end)
	for i,shown in Tags.room(list) do local e=list[i].e;if e then e.gui.Enabled=shown end end
end
-- One frame: the bodies near the lens breathe; near the walker, he faces him.
function Tags:step(dt,now,eye,me)
	local Authored,Body=self.Authored,self.Body
	if not Authored or not Body then return end
	for model,e in self.live do
		local body=e.body
		if not body or not body.Parent or (body.Position-eye).Magnitude>Tags.MOVED then continue end
		if not e.j or next(e.j)==nil then
			e.j=Body.joints(model)
			local Rivals=require(game:GetService("ReplicatedStorage").NinjaDuel.Rivals)
			local r=Rivals.of(e.id)
			e.kit=r and r.kit
			e.rest=Body.clipName(Authored,e.kit,"Idle",nil,true)
			e.guard=Body.clipName(Authored,e.kit,"Idle",nil,false)
			e.k=0
			local look=body.CFrame.LookVector
			e.yaw=math.atan2(-look.X,-look.Z)
			e.phase=(#tostring(e.id)*.7)%2
		end
		local near=false
		if me then
			local to=Vector3.new(me.X-body.Position.X,0,me.Z-body.Position.Z)
			near=to.Magnitude<Tags.GUARD
			if near and to.Magnitude>.5 then
				e.yaw=Tags.turn(e.yaw,math.atan2(-to.X,-to.Z),dt)
				body.CFrame=CFrame.new(body.Position)*CFrame.Angles(0,e.yaw,0)
			end
		end
		e.k=math.clamp(e.k+(if near then dt else -dt)/Tags.BLEND,0,1)
		local t=now+e.phase
		local a=if e.k<1 and e.rest then Authored.sample(e.rest,t) else nil
		local b=if (e.k>0 or not a) and e.guard then Authored.sample(e.guard,t) else nil
		local ease=e.k*e.k*(3-2*e.k)
		for joint,cf in b or a or {} do
			local m=e.j[MOTOR[joint] or joint]
			if m and m.Parent then
				local from=a and a[joint]
				m.Transform=if b and from then from:Lerp(cf,ease) else cf
			end
		end
	end
end
function Tags:start()
	local okA,Authored=pcall(require,script.Parent.AuthoredMotion)
	local okB,Body=pcall(require,script.Parent.HubBody)
	if okA and okB then self.Authored,self.Body=Authored,Body end
	self.lens=function(point)
		local camera=workspace.CurrentCamera
		if not camera then return 0,0,false end
		local at,_=camera:WorldToViewportPoint(point)
		return at.X,at.Y,at.Z>0
	end
	local slow=0
	local event=RunService.PreSimulation or RunService.Stepped
	event:Connect(function(a,b)
		local dt=if type(b)=="number" then b else a
		pcall(function()
			local camera=workspace.CurrentCamera
			local eye=if camera then camera.CFrame.Position else Vector3.zero
			slow-=dt
			if slow<=0 then slow=.25;self:refresh(workspace,eye) end
			local character=Players.LocalPlayer and Players.LocalPlayer.Character
			local root=character and character:FindFirstChild("HumanoidRootPart")
			self:step(dt,os.clock(),eye,if self.active() and root then root.Position else nil)
		end)
	end)
	return self
end
return Tags
