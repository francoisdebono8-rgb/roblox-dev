-- (DEV 26/12, the DESIGN's V8: « duels », « joueurs », « classement ») The people of the duels' pages: a head in a disc of ink,
-- a body beside it. « On reconnaît une tête avant de lire un nom. »
--   Cast.rival(id,holder)   one of the ladder's (Shared/Rivals), dressed as he is in the street: a body kept from one
--                           opening to the next; nil while he puts his clothes on (`holder`: where he does, unseen)
--   Cast.player(userId)     his body when he is in this village
--   Cast.guest(userId)      the one he has on Roblox, for someone who is in another village; nil while it is made
--   Cast.look(key,ids,paint,holder)   (27/12, Client/CreatorInk) himself in other clothes, another hair: a copy of his body
--   Cast.head(parent,z,o)   a disc and a live head in it: h:place(x,y,q)  h:who(q)  h:tint(c)  h:see(v)  h:step(now,dt)  h.mood: his face
--                           `q`: {rival=id} | {user=userId} | {me=true} | {look=key,ids=,paint=,part=} | {master=id}; someone who is not
--                           here: his picture from Roblox; `part`: that piece of clothing on him, from near, in place of his head
-- Presentation only.
local Players=game:GetService("Players")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Ladder=require(Shared.Rivals)
local Shop=require(Shared.Shop)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local C=I.C
local Cast={}
Cast.DISC,Cast.MINE,Cast.OFF=Color3.fromHex("#8FA3DA"),Color3.fromHex("#2E427E"),Color3.fromHex("#3A4676")
Cast.TURN=-14          -- degrees: how much of his side is seen
Cast.FAR=1.5           -- the lens, so many times further than the duel's: head and shoulders, as the DESIGN drew them
Cast.HEAD={1,.58}      -- the live head's case: its side, how far over the disc's middle it starts (parts of the disc)
Cast.FOOT={.86,1}      -- the bust goes out at its foot
Cast.OVER=.12          -- his hair may stand a little over it
Cast.PACE=1/15         -- s between two looks at a head that moves (six of them on a page)
-- (the DESIGN's own cast: tools/design/atelier_v6/cast6.py) What each has on the face and how they stand beside their plate;
-- the twenty he has not drawn have their temper's, one or the other.
Cast.FACE={calm={"smug","focus"},joker={"wink","joy"},proud={"focus","smug"},wild={"joy","rage"},old={"calm","shut"}}
Cast.FACE_OF={ken="joy",sumi="smug",yuki="focus",jun="wink",mimi="joy",goro="calm",pogo="wow",nao="wink",hana="look",nobu="shut",riku="joy",wataru="focus"}
Cast.STAND={calm={"calm","low"},joker={"tilt","proud"},proud={"proud","calm"},wild={"tilt","low"},old={"proud","low"}}
Cast.STAND_OF={ken="tilt",sumi="calm",yuki="calm",jun="tilt",mimi="tilt",goro="proud",pogo="tilt",nao="proud",hana="tilt",nobu="low",riku="proud",wataru="low"}
local function own(id:string?,exact,by):string?
	local r=Ladder.of(id)
	if not r then return nil end
	if exact[r.id] then return exact[r.id] end
	local two=by[r.temper]
	return two and two[(r.index-1)%#two+1]
end
function Cast.face(id:string?):string return own(id,Cast.FACE_OF,Cast.FACE) or "smug" end
function Cast.stand(id:string?):string return own(id,Cast.STAND_OF,Cast.STAND) or "calm" end
-- his four ways to stand, joint -> degrees (pitch, yaw, roll) over a body at rest (poses6.py, REST)
Cast.REST={Waist={-1,2,-3.6},Neck={2,-13,1.5},RightShoulder={4,0,7},LeftShoulder={-3,0,-8},RightElbow={13,0,0},LeftElbow={16,0,0},RightWrist={3,0,-3},LeftWrist={4,0,3}}
Cast.WAYS={calm={Neck={2,16,-3},RightShoulder={6,0,7},LeftShoulder={-6,0,-7}},
	tilt={Neck={4,14,-9},Waist={2,-6,3},RightShoulder={8,0,9},LeftShoulder={-4,0,-9}},
	proud={Neck={8,18,3},Waist={4,-8,2},RightShoulder={10,0,12},LeftShoulder={4,0,-12}},
	low={Neck={-8,14,4},Waist={-6,-4,0},RightShoulder={6,0,6},LeftShoulder={6,0,-6}}}
-- (pure) A pose of the book (Client/MenuPoses): joint -> its turn. `way`: one of the four, or none, at rest.
function Cast.pose(way:string?):{[string]:CFrame}
	local out={}
	for joint,t in Cast.REST do
		local w=way and Cast.WAYS[way] and Cast.WAYS[way][joint] or t
		out[joint]=CFrame.fromEulerAnglesYXZ(math.rad(w[1]),math.rad(w[2]),math.rad(w[3]))
	end
	return out
end
-- He was looking elsewhere: he turns to whoever looks at him.
Cast.LOOKS=.42
function Cast.moves(id:string?):{any} return {{Cast.pose(nil),0},{Cast.pose(Cast.stand(id)),Cast.LOOKS}} end

-- ------------------------------------------------------------------ bodies
Cast.kept={}
Cast.AGAIN=.4 -- s before the shelf of bodies is asked again
Cast.SIT=1.2 -- s a layered cloth has to sit on a new body: it does once it is drawn
-- A body puts its clothes on out of sight: drawn very small, under the disc of ink.
local function dress(q,ids:string,body,paint,holder):any?
	local frame=K.make("Frame",holder,{Name="Wardrobe",BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),ZIndex=1})
	local ok,preview=pcall(function() return require(script.Parent.StylePreview).new(frame,UDim2.new(),UDim2.fromScale(1,1)) end)
	if not ok then warn("[PageCast] "..tostring(preview));frame:Destroy();return nil end
	pcall(function() preview.word.TextTransparency=1 end)
	q.frame,q.preview,q.born=frame,preview,os.clock()
	pcall(function() preview:show(ids,body,paint,true) end)
	return preview.model
end
function Cast.rival(id:string,holder)
	local q=Cast.kept[id]
	if q and q.preview and q.preview.model then
		-- (a layered cloth sits on a new body only once it is drawn: a breath more, then it is no longer drawn)
		if q.frame and os.clock()-q.born>Cast.SIT then q.frame.Visible=false end
		return q.preview.model
	end
	if q and q.preview then return nil end
	if q and os.clock()<q.again then return nil end
	q=q or {};Cast.kept[id]=q;q.again=os.clock()+Cast.AGAIN
	local r=Ladder.of(id)
	local body=nil
	pcall(function()
		local shelf=(Shared::any):FindFirstChild("RivalBodies")
		body=r and shelf and (shelf:FindFirstChild("Skin"..r.skin) or shelf:GetChildren()[1])
	end)
	if not body or not holder then return nil end
	local paint=nil
	pcall(function() local c=Shop.item(r.look.hairColor).colors.Hair;paint=Color3.fromRGB(c[1],c[2],c[3]) end)
	return dress(q,table.concat(Ladder.items(id),","),body,paint,holder)
end
-- Himself in the pieces `ids` (a comma list), his hair `paint`ed: made one at a time, nil while he puts them on; the ones he
-- looked at last are kept.
Cast.looks,Cast.lookedAt={},-1
Cast.SHELF=18
Cast.GAP=.05 -- s between two of them
function Cast.look(key:string,ids:string,paint,holder):any?
	local now=os.clock()
	local q=Cast.looks[key]
	if q then
		q.used=now
		if q.preview.model and q.frame.Visible and now-q.born>Cast.SIT then q.frame.Visible=false end
		return q.preview.model
	end
	if now-Cast.lookedAt<Cast.GAP then return nil end
	local me=Players.LocalPlayer
	local body=me and me.Character
	if not (holder and body and body:FindFirstChild("Head")) then return nil end
	Cast.lookedAt=now
	q={used=now}
	local model=dress(q,ids,body,paint,holder)
	if not q.preview then return nil end
	Cast.looks[key]=q
	-- (nobody looks at the oldest any more)
	local n,old=0,nil
	for k,other in Cast.looks do n+=1;if k~=key and now-other.used>.5 and (not old or other.used<Cast.looks[old].used) then old=k end end
	if n>Cast.SHELF and old then Cast.looks[old].frame:Destroy();Cast.looks[old]=nil end
	return model
end
function Cast.drop() for _,q in Cast.looks do q.frame:Destroy() end;table.clear(Cast.looks);Cast.lookedAt=-1 end
Cast.FOV=18 -- (Client/FightBody's own)
-- (pure) His soles and the top of his skull, as he stands: what he wears on his head has no say in it.
function Cast.stature(model):(number,number)
	local head=model:FindFirstChild("Head")
	local low=require(script.Parent.PageActor).sole(model)
	local top=if head then head.CFrame.Position.Y+head.Size.Y/2 else low+5
	return low,if top>low then top else low+5
end
-- (pure) The lens for someone who stands, whole, in a square picture: his skull and his soles where a page counts on them,
-- whatever stands on his head (it has the room above).
Cast.SKULL,Cast.SOLE=.2,.933
-- His own body leaves the street while a page shows him in front of it: not two of him. (MenuScene hides it the same way.)
function Cast.unseen(on:boolean)
	pcall(function()
		local me=Players.LocalPlayer
		local char=me and me.Character
		if on and char then
			local q={parts={},decals={}}
			for _,d in char:GetDescendants() do
				if d:IsA("BasePart") then d.LocalTransparencyModifier=1;table.insert(q.parts,d)
				elseif d:IsA("Decal") and d.Transparency<1 then q.decals[d]=d.Transparency;d.Transparency=1 end
			end
			Cast.hidden=q
		elseif not on and Cast.hidden then
			for _,d in Cast.hidden.parts do if d.Parent then d.LocalTransparencyModifier=0 end end
			for d,t in Cast.hidden.decals do if d.Parent then d.Transparency=t end end
			Cast.hidden=nil
		end
	end)
end
function Cast.whole(low:number,top:number,turn:number):CFrame
	local span=(top-low)/(Cast.SOLE-Cast.SKULL)
	local mid=Vector3.new(0,top-span*(.5-Cast.SKULL),0)
	local a=math.rad(turn)
	return CFrame.lookAt(mid+Vector3.new(-math.sin(a),.03,-math.cos(a)).Unit*(span/2/math.tan(math.rad(Cast.FOV)/2)),mid)
end
-- What a disc shows of a piece of clothing: {from, to} (parts of his height), how much of his side and from how high (degrees).
Cast.PARTS={top={.25,.82,-16,2},bottom={-.07,.48,-18,4},feet={-.13,.23,-36,22}}
Cast.WINDOW=.93 -- the round window's side, of the disc's
-- (pure) The lens for it, on someone `tall` studs high whose soles are at `low` (`part`: its name, or those four numbers).
function Cast.near(part:any,low:number,tall:number):CFrame
	local P=if type(part)=="table" then part else Cast.PARTS[part] or Cast.PARTS.top
	local span=(P[2]-P[1])*tall
	local at=Vector3.new(0,low+(P[1]+P[2])/2*tall,0)
	local turn,up=math.rad(P[3]),math.rad(P[4])
	local d=span/2/math.tan(math.rad(Cast.FOV)/2)+1
	return CFrame.lookAt(at+Vector3.new(-math.sin(turn)*math.cos(up),math.sin(up),-math.cos(turn)*math.cos(up))*d,at)
end
-- One of the village's masters, as he stands in his street: nothing of him is drawn or changed. Where he does not stand (the server
-- two players of two villages meet on has no village), the one the roster shows, once he has come whole (Server/Portraits).
function Cast.master(id:string):any?
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	local folder=hub and hub:FindFirstChild("Masters")
	local his=folder and folder:FindFirstChild(id)
	if his then return his end
	local all=game:GetService("ReplicatedStorage"):FindFirstChild("NinjaDuelPortraits")
	local one=all and all:FindFirstChild(id)
	return if one and #one:GetDescendants()>=(one:GetAttribute("Descendants") or 0) then one else nil
end
-- All their clothes are on.
function Cast.ready(id:string):boolean local q=Cast.kept[id];return q~=nil and q.born~=nil and os.clock()-q.born>.5 end
-- (`actors`: {[userId]=a rival's id}, the tour of the screens: Client/DevTour, where nobody else is online)
Cast.actors=nil
function Cast.player(userId:number?,holder)
	local actor=Cast.actors and Cast.actors[userId or 0]
	if actor then return Cast.rival(actor,holder) end
	local p=nil
	pcall(function() p=Players:GetPlayerByUserId(userId) end)
	local model=p and p.Character
	return if model and model:FindFirstChild("Head") then model else nil
end
-- (01/01/2027, seen in Studio: on the tournament's table, after a match, « You » was a drawn face with no head) Himself: his own body
-- while he has one. Between two matches he has none, and in one he watches the body is a master's: then the last of his own, a copy
-- made once of each, kept out of the world.
Cast.double,Cast.doubleOf,Cast.away=nil,nil,nil
function Cast.own(body):boolean
	return body~=nil and body:FindFirstChild("Head")~=nil and (body.Name~="PlayerFighter" or body:GetAttribute("Avatar")~=nil)
end
function Cast.mine():any?
	local me=Players.LocalPlayer
	local body=me and me.Character
	if not Cast.own(body) then return Cast.double end
	if Cast.doubleOf~=body and require(script.Parent.Dressed).ready(body) then
		Cast.doubleOf=body
		pcall(function()
			local was=body.Archivable
			body.Archivable=true
			local copy=body:Clone()
			body.Archivable=was
			if not copy then return end
			-- (a page may be hiding him in the street while it shows him: Cast.unseen)
			for _,d in copy:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=0 end end
			Cast.away=Cast.away or Instance.new("Folder")
			copy.Parent=Cast.away
			if Cast.double then Cast.double:Destroy() end
			Cast.double=copy
		end)
	end
	return body
end
-- Asked once each, one at a time, the last few kept; `false`: Roblox gave none.
Cast.guests={}
Cast.GUESTS=8
Cast.WAIT=8 -- s: past that, one that does not come holds nobody back
function Cast.guest(userId:number):any?
	local g=Cast.guests[userId]
	if g then g.used=os.clock();return g.model or nil end
	local now=os.clock()
	for _,other in Cast.guests do if other.model==nil and now-other.asked<Cast.WAIT then return nil end end
	g={used=now,asked=now};Cast.guests[userId]=g
	task.spawn(function()
		local ok,model=pcall(function()
			return Players:CreateHumanoidModelFromDescription(Players:GetHumanoidDescriptionFromUserId(userId),Enum.HumanoidRigType.R15)
		end)
		g.model=ok and model or false
		if not ok then warn("[PageCast] no body for "..userId..": "..tostring(model)) end
	end)
	local n,old=0,nil
	for id,other in Cast.guests do n+=1;if id~=userId and (not old or other.used<Cast.guests[old].used) then old=id end end
	if n>Cast.GUESTS and old then local m=Cast.guests[old].model;Cast.guests[old]=nil;if m then pcall(function() m:Destroy() end) end end
	return nil
end
local photos={}
-- His head as Roblox shows it, for someone who is somewhere else (asked once).
function Cast.photo(userId:number,done:(string)->())
	if photos[userId] then done(photos[userId]) return end
	task.spawn(function()
		local ok,id=pcall(function() return Players:GetUserThumbnailAsync(userId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
		if ok and type(id)=="string" then photos[userId]=id;done(id) end
	end)
end

-- ------------------------------------------------------------------ a head
local H={}
H.__index=H
function Cast.head(parent,z:number,o)
	o=o or {}
	local self=setmetatable({at=0,seen=1,z=z,mood=nil},H)
	local box=K.make("Frame",parent,{Name="Person",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	self.box=box
	self.ring=I.draw(box,"disc",C.ivory,{Name="Ring",Visible=false,ZIndex=z})
	self.disc=I.draw(box,"disc",o.color or Cast.DISC,{Name="Disc",ZIndex=z+1})
	self.case=K.make("Frame",box,{Name="Case",BackgroundTransparency=1,ZIndex=z+2})
	self.photo=K.make("ImageLabel",box,{Name="Photo",BackgroundTransparency=1,Visible=false,ScaleType=Enum.ScaleType.Crop,ZIndex=z+2})
	K.make("UICorner",self.photo,{CornerRadius=UDim.new(.5,0)})
	return self
end
-- Its disc: the middle, the side (px).
function H:place(x:number,y:number,q:number)
	self.box.Position=UDim2.fromOffset(x,y)
	if self.q==q then return end
	self.q=q
	local r=q*1.14
	self.ring.Size=UDim2.fromOffset(r,r);self.ring.Position=UDim2.fromOffset(-r/2,-r/2)
	self.disc.Size=UDim2.fromOffset(q,q);self.disc.Position=UDim2.fromOffset(-q/2,-q/2)
	local s=q*Cast.HEAD[1]
	self.case.Size=UDim2.fromOffset(s,s);self.case.Position=UDim2.fromOffset(-s/2,-q*Cast.HEAD[2])
	local p=q*.84;self.photo.Size=UDim2.fromOffset(p,p);self.photo.Position=UDim2.fromOffset(-p/2,-p/2)
	self:frame()
end
function H:frame()
	if not (self.window and self.q) then return end
	local s=self.q*Cast.WINDOW;self.window.Size=UDim2.fromOffset(s,s);self.window.Position=UDim2.fromOffset(-s/2,-s/2)
end
function H:tint(c:Color3,ring:boolean?) self.disc.ImageColor3=c;self.ring.Visible=ring==true end
-- 0..1: the ring of light round the one he has chosen, as it opens.
function H:ringed(v:number)
	self.ring.Visible=v>.02
	local r=(self.q or 0)*(1+.14*v)
	self.ring.Size=UDim2.fromOffset(r,r);self.ring.Position=UDim2.fromOffset(-r/2,-r/2);self.ring.ImageTransparency=1-math.min(1,v*1.6)
end
-- 0..1; `dim`: someone who cannot be asked now is dim, not gone.
function H:see(v:number,dim:number?)
	self.seen=v
	self.disc.ImageTransparency=1-v;self.ring.ImageTransparency=1-v
	local k=1-v*(dim or 1)
	self.photo.ImageTransparency=k
	self.faint=k
	if self.cam then self.cam.view.ImageTransparency=k;pcall(function() if self.cam.sketch then self.cam.sketch.ImageTransparency=k end end) end
	if self.shot then self.shot.vp.ImageTransparency=math.max(k,self.fresh or 0) end
end
function H:who(q)
	local key=if q then tostring(q.rival or q.user or q.look or q.master or "me")..(q.part or "") else nil
	if key==self.key then return end
	self.key,self.of=key,q
	self.photo.Visible=false;self.photo.Image=""
	if self.cam then pcall(function() self.cam:clear() end) end
	self:close()
	self.model=nil
end
function H:close() if self.shot then self.shot.vp:Destroy();self.shot=nil end end
-- A piece of clothing on him, from near, in a round window.
function H:film(model)
	if not self.window then
		self.window=K.make("CanvasGroup",self.box,{Name="Window",BackgroundTransparency=1,BorderSizePixel=0,ZIndex=self.z+2})
		K.make("UICorner",self.window,{CornerRadius=UDim.new(.5,0)})
		self:frame()
	end
	local Move=require(script.Parent.MovePreview)
	local shot=Move.shot(self.window,model,true)
	if not shot then return end
	-- (his face is not in the window)
	if shot.overlay then shot.overlay:Destroy();shot.overlay=nil end
	shot.plates={}
	shot.vp.Name="Piece";shot.vp.Size=UDim2.fromScale(1,1);shot.home=CFrame.identity;shot.cam.FieldOfView=Cast.FOV
	Move.place(shot,Cast.pose(nil))
	local low,top=Cast.stature(shot.model)
	shot.cam.CFrame=Cast.near(self.of.part,low,top-low)
	-- (its cloth sits on it while it is drawn, almost unseen: Client/FightBody)
	self.shot,self.shotAt,self.fresh=shot,os.clock(),.985
	shot.vp.ImageTransparency=self.fresh
end
function H:body()
	local q=self.of
	if not q then return nil end
	if q.rival then return Cast.rival(q.rival,self.box) end
	if q.master then return Cast.master(q.master) end
	if q.look then return Cast.look(q.look,q.ids,q.paint,self.box) end
	if q.me then return Cast.mine() end
	return Cast.player(q.user,self.box)
end
function H:step(now:number)
	if now<self.at or not self.of then return end
	self.at=now+Cast.PACE
	local model=self:body()
	if model and not model:FindFirstChild("Head") then model=nil end
	if not model then
		if self.of.user and not self.photo.Visible then
			self.photo.Visible=true
			local key=self.key
			Cast.photo(self.of.user,function(id) if self.key==key and self.photo.Parent then self.photo.Image=id end end)
		end
		return
	end
	self.photo.Visible=false
	if self.of.part then
		if not self.shot then self:film(model) elseif self.fresh and now-self.shotAt>.24 then self.fresh=nil;self:see(self.seen) end
		return
	end
	if self.cam==false then return end
	if not self.cam then
		local ok,cam=pcall(function() return require(script.Parent.FaceCam).new(self.case,{turn=Cast.TURN,far=Cast.FAR,over=Cast.OVER,sketch=if self.of.master then nil else function(mood) return I.picture("face_"..mood) end}) end)
		self.cam=ok and cam or false
		if not self.cam then return end
		self.cam.view.ZIndex=self.z+3;self.cam.overlay.ZIndex=self.z+4
		K.make("UIGradient",self.cam.view,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(Cast.FOOT[1],0),NumberSequenceKeypoint.new(Cast.FOOT[2],1)})})
		if self.faint then self.cam.view.ImageTransparency=self.faint end
	end
	-- (a master has his own face: no drawn one over it)
	local mood=self.mood or (if self.of.rival then Cast.face(self.of.rival) elseif self.of.master then nil else "smug")
	pcall(function() self.cam:watch(model,now);self.cam:express(mood,now);self.cam:step(now) end)
	-- (one portrait is built in a frame, whoever asks first: he asks again in the next one, not in a fifteenth of a second)
	if self.cam.model~=model then self.at=now end
end
function H:gone() if self.cam then pcall(function() self.cam:clear() end) end;self:close() end
return Cast
