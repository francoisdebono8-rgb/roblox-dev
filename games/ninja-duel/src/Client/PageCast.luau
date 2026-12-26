-- (DEV 26/12, the DESIGN's V8: « duels », « joueurs », « classement ») The people of the duels' pages: a head in a disc of ink,
-- a body beside it. « On reconnaît une tête avant de lire un nom. »
--   Cast.rival(id,holder)   one of the ladder's (Shared/Rivals), dressed as he is in the street: a body kept from one
--                           opening to the next; nil while he puts his clothes on (`holder`: where he does, unseen)
--   Cast.player(userId)     his body when he is in this village
--   Cast.head(parent,z,o)   a disc and a live head in it: h:place(x,y,q)  h:who(q)  h:tint(c)  h:see(v)  h:step(now,dt)
--                           `q`: {rival=id} | {user=userId} | {me=true}; someone who is not here: his picture from Roblox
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
function Cast.rival(id:string,holder)
	local q=Cast.kept[id]
	if q and q.preview and q.preview.model then
		-- (a layered cloth sits on a new body only once it is drawn: a breath more, then it is no longer drawn)
		if q.frame and os.clock()-q.born>1.2 then q.frame.Visible=false end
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
	-- (drawn very small, under the disc of ink: he is dressed out of sight)
	local frame=K.make("Frame",holder,{Name="Wardrobe",BackgroundTransparency=1,Size=UDim2.fromOffset(24,24),ZIndex=1})
	local ok,preview=pcall(function() return require(script.Parent.StylePreview).new(frame,UDim2.new(),UDim2.fromScale(1,1)) end)
	if not ok then warn("[PageCast] "..tostring(preview));q.preview=nil;return nil end
	pcall(function() preview.word.TextTransparency=1 end)
	q.frame,q.preview,q.born=frame,preview,os.clock()
	pcall(function() preview:show(table.concat(Ladder.items(id),","),body,paint,true) end)
	return preview.model
end
-- All their clothes are on.
function Cast.ready(id:string):boolean local q=Cast.kept[id];return q~=nil and q.born~=nil and os.clock()-q.born>.5 end
function Cast.player(userId:number?)
	local p=nil
	pcall(function() p=Players:GetPlayerByUserId(userId) end)
	local model=p and p.Character
	return if model and model:FindFirstChild("Head") then model else nil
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
end
function H:tint(c:Color3,ring:boolean?) self.disc.ImageColor3=c;self.ring.Visible=ring==true end
-- 0..1; `dim`: someone who cannot be asked now is dim, not gone.
function H:see(v:number,dim:number?)
	self.seen=v
	self.disc.ImageTransparency=1-v;self.ring.ImageTransparency=1-v
	local k=1-v*(dim or 1)
	self.photo.ImageTransparency=k
	self.faint=k
	if self.cam then self.cam.view.ImageTransparency=k;pcall(function() if self.cam.sketch then self.cam.sketch.ImageTransparency=k end end) end
end
function H:who(q)
	local key=if q then tostring(q.rival or q.user or "me") else nil
	if key==self.key then return end
	self.key,self.of=key,q
	self.photo.Visible=false;self.photo.Image=""
	if self.cam then pcall(function() self.cam:clear() end) end
	self.model=nil
end
function H:body()
	local q=self.of
	if not q then return nil end
	if q.rival then return Cast.rival(q.rival,self.box) end
	if q.me then local me=Players.LocalPlayer;return me and me.Character end
	return Cast.player(q.user)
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
	if self.cam==false then return end
	if not self.cam then
		local ok,cam=pcall(function() return require(script.Parent.FaceCam).new(self.case,{turn=Cast.TURN,far=Cast.FAR,over=Cast.OVER,sketch=function(mood) return I.picture("face_"..mood) end}) end)
		self.cam=ok and cam or false
		if not self.cam then return end
		self.cam.view.ZIndex=self.z+3;self.cam.overlay.ZIndex=self.z+4
		K.make("UIGradient",self.cam.view,{Rotation=90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(Cast.FOOT[1],0),NumberSequenceKeypoint.new(Cast.FOOT[2],1)})})
		if self.faint then self.cam.view.ImageTransparency=self.faint end
	end
	local mood=self.mood or (if self.of.rival then Cast.face(self.of.rival) else "smug")
	pcall(function() self.cam:watch(model,now);self.cam:express(mood,now);self.cam:step(now) end)
end
function H:gone() if self.cam then pcall(function() self.cam:clear() end) end end
return Cast
