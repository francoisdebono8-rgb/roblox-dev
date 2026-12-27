-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/defi*.svg, ECRANS.md « Le défi reçu ») Someone wants
-- to fight him: a piece of linen thrown in from the left where the goal is said, the head of the one who asks, one sentence,
-- two answers, a stroke that burns out. Never in the middle of the screen, and it stops nothing.
-- In the village only. Over a page and in a duel the same is said in the village's one form, at the foot of the screen
-- (Client/Say), with the one thing to do: « Fight ». Left alone, it burns out by itself.
-- Client/LobbyPanel decides who may ask, and what an answer sends. Behind the DESIGN's switch: off, `tell` answers false and
-- the panel shows its card.
--   Invite.tell(q,acts)   q: {id, from, fromId, fighter, until_, length}; acts: {yes=function, no=function}. nil: it goes
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local KitTexts=require(Shared.KitTexts)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Say=require(script.Parent.Say)
local Pan=require(script.Parent.InkPan)
local C=I.C
local V={}
-- the mock-ups' places, from the linen's own corner (x, y; x, baseline, size; x, y, w, h)
V.WIDE={w=1600,h=900,size={700,214},disc={14,16,178},head={103,6,181.6},title={212,56,26},sub={212,86,18},
	go={204,112,236,58},yes={328,150,21},no={512,150,20},yesKey={226,129,26},noKey={474,129},bar={212,186,458,12},room=462}
V.PHONE={w=844,h=390,top=14,left=20,size={440,122},disc={8,9,104},head={60,3,106.1},title={122,32,16.5},sub={122,51,13.5},
	go={117,64,146,46},yes={184,93,15.5},no={286,93,15.5},bar={122,109,300,7},room=304}
V.SHADE_AT={6,9}
V.LEAN=-.9
V.TIME={come=.26,go=.20}
V.AFTER=.8 -- a page just left with the same key (someone's last words): not heard yet
V.LINEN,V.SHADE,V.DISC,V.SOFT,V.BACK=Color3.fromHex("#EEE4CE"),Color3.fromHex("#0B0F1E"),Color3.fromHex("#8FA3DA"),Color3.fromHex("#3A332D"),Color3.fromHex("#CDBF9F")
V.TURN=-24 -- his head looks at what is written
V.OVER=.12 -- his hair may stand a little over the linen, never out of a phone's screen

-- ------------------------------------------------------------------ pure
local ROUNDS={"one round","first to two rounds","first to three rounds"}
-- What it says: {title, sub}. `rank`: the other's, when he stands in the same village; else the ninja he fights with.
function V.words(from:string,rank:string?,fighter:string?,rounds:number?):any
	local how=ROUNDS[rounds or 2] or ROUNDS[2]
	local what=if rank and rank~="" then F.named(rank) elseif fighter and KitTexts.name(fighter) then "With "..F.named(KitTexts.name(fighter)) else nil
	return {title=from.." wants to fight you",sub=if what then what..", "..how else require(script.Parent.PageMenu).line(how)}
end
-- Where it stands, from the village's own places (Client/HubLayout's `ink`), and how large. A small window keeps its middle.
-- On a phone, at the very top, over his head: beside Roblox's own buttons (`bar`: where they end).
function V.places(at,view:Vector2,bar:number):any
	local phone=view.Y<560 and view.X>view.Y
	local M=if phone then V.PHONE else V.WIDE
	local fit=math.min(view.X/M.w,view.Y/M.h)
	local u=if phone then fit elseif view.Y>view.X then at.scale else math.min(at.scale,1.12*fit)
	u=math.min(u,(view.X-24)/M.size[1])
	local out={M=M,u=u,x=at.pill.x+8*at.scale,y=at.pill.y-2*at.scale,w=M.size[1]*u,h=M.size[2]*u}
	if phone then out.x=math.max(M.left*u,bar+8*u);out.y=M.top*u end
	return out
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end

-- ------------------------------------------------------------------ on, off
function V.tell(q:any?,acts:any?):boolean
	if not q then V.gone();return true end
	if not Say.on() then V.gone();return false end
	if V.q and V.q.id==q.id then return true end
	V.gone()
	V.wake()
	if not V.gui then return false end
	V.q,V.acts=q,acts or {}
	V.came=nil;V.leaving=nil;V.laid=nil
	V.film(q.fromId)
	return true
end
function V.gone()
	if not V.q then return end
	V.q,V.acts=nil,nil
	if V.said then V.said=nil;Say.clear("invite") end
	-- (seen, it goes back where it came from)
	if V.strip and V.strip.Visible then V.leaving=os.clock() else V.fold() end
end
function V.fold()
	V.leaving=nil;V.came=nil
	if V.strip then V.strip.Visible=false end
	V.claim(false)
end
-- While it is there: the goal waits, what is said goes under it, its two keys are its own.
function V.claim(on:boolean)
	if (Say.claim=="invite")==on then return end
	Say.claim=if on then "invite" else nil
	Say.below=if on and V.at then V.at.y+V.at.h+6*V.at.u else nil
	if Say.hud and Say.hud.hush then Say.hud:hush("invite",on) end
end
function V.answer(yes:boolean)
	local acts=V.acts
	if not (V.q and acts) then return end
	local act=if yes then acts.yes else acts.no
	if act then act() end
end
-- The two keys as they are written, and what they are: E speaks to people, and is theirs while one can be spoken to.
function V.keys():(string?,string?,any,any)
	local hand=Say.hand()
	-- (27/12: someone is speaking to him, E is « go on »: it took the duel with a stranger. The linen is pressed, or it waits)
	if hand=="touch" or K.top()~=nil or os.clock()-(K.turnedTime or -9)<V.AFTER then return nil,nil,nil,nil end
	if hand=="pad" then return "→","←",Enum.KeyCode.DPadRight,Enum.KeyCode.DPadLeft end
	if Say.crowded() then return "Enter","X",Enum.KeyCode.Return,Enum.KeyCode.X end
	return "E","X",Enum.KeyCode.E,Enum.KeyCode.X
end

-- ------------------------------------------------------------------ making
function V.wake()
	if V.gui then return end
	local player=Players.LocalPlayer
	local home=player and player:FindFirstChildOfClass("PlayerGui")
	if not home then return end
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelInvite";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=94
	local n=K.make("Frame",gui,{Name="Invite",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,.5),Rotation=V.LEAN,Active=true,Visible=false,ZIndex=1})
	V.strip=n
	V.shade=Pan.new(n,V.SHADE,1);V.linen=Pan.new(n,V.LINEN,2)
	V.disc=I.draw(n,"disc",V.DISC,{ZIndex=3})
	V.head=K.make("Frame",n,{Name="Head",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,0),ZIndex=4})
	-- (someone in another village: his Roblox face)
	V.photo=K.make("ImageLabel",n,{Name="Photo",BackgroundTransparency=1,Visible=false,ZIndex=4});K.corner(V.photo,999)
	V.title=F.words(n,26,"strong",C.ink,{Name="Title",ZIndex=4})
	V.sub=F.words(n,18,"body",V.SOFT,{Name="Sub",ZIndex=4})
	V.go=I.shape(n,"trait",C.red,{ZIndex=4})
	V.yes=F.words(n,21,"strong",Color3.new(1,1,1),{Name="Yes",Text="Fight",ZIndex=5})
	V.no=F.words(n,20,"strong",C.ink,{Name="No",Text="Not now",ZIndex=5})
	V.yesKey=F.key(n,C.ivory,C.ink);V.noKey=F.key(n,C.ink,V.LINEN)
	V.bar=require(script.Parent.InkBar).new(n,C.ink,V.BACK,4)
	local function press(name,yes) local b=K.make("TextButton",n,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=8});b.Activated:Connect(function() V.answer(yes) end);return b end
	V.yesButton=press("Accept",true);V.noButton=press("Refuse",false)
	UIS.InputBegan:Connect(function(input,processed)
		if processed or Say.claim~="invite" or not V.q or V.leaving or not K.free() then return end
		local _,_,yes,no=V.keys()
		if yes and input.KeyCode==yes then V.answer(true) elseif no and input.KeyCode==no then V.answer(false) end
	end)
	gui.Parent=home
	V.gui=gui
	RunService.RenderStepped:Connect(function() if V.q or V.leaving then local ok,err=pcall(V.step);if not ok and not V.told then V.told=true;warn("[InviteInk] "..tostring(err)) end end end)
end
-- The head of the one who asks: live, one of our faces on it, when he stands in the same village.
function V.film(id:any)
	V.model=nil
	local other=nil
	pcall(function() other=Players:GetPlayerByUserId(tonumber(id)) end)
	V.other=other
	V.rank=nil
	pcall(function() V.rank=other and other:GetAttribute("NinjaRank") end)
	local here=other~=nil and other.Character~=nil and other.Character:FindFirstChild("Head")~=nil
	V.head.Visible=here
	V.photo.Visible=not here
	if not here then V.photo.Image=if tonumber(id) then string.format("rbxthumb://type=AvatarHeadShot&id=%d&w=150&h=150",tonumber(id)::number) else "" end
end

-- ------------------------------------------------------------------ what moves
function V.lay(view)
	local q=V.q
	local at=V.places(Say.at,view,K.bar());V.at=at
	local M,u=at.M,at.u
	local function px(v) return v*u end
	local function put(t,x,baseline,v) local z=math.max(v*F.EM*u,K.LEAST.read);t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,px(baseline)-z*F.BASE/F.EM) end
	V.strip.Size=UDim2.fromOffset(at.w,at.h)
	-- (the mock-up turns it round its corner)
	local a=math.rad(V.LEAN);local cx,cy=at.w/2,at.h/2
	V.home=Vector2.new(at.x+math.cos(a)*cx-math.sin(a)*cy,at.y+math.sin(a)*cx+math.cos(a)*cy)
	V.linen:lay(0,0,at.w,at.h);V.shade:lay(px(V.SHADE_AT[1]),px(V.SHADE_AT[2]),at.w,at.h)
	local D,H=M.disc,M.head
	V.disc.Position=UDim2.fromOffset(px(D[1]),px(D[2]));V.disc.Size=UDim2.fromOffset(px(D[3]),px(D[3]))
	V.head.Position=UDim2.fromOffset(px(H[1]),px(H[2]));V.head.Size=UDim2.fromOffset(px(H[3]),px(H[3]))
	V.photo.Position=UDim2.fromOffset(px(D[1]+D[3]*.06),px(D[2]+D[3]*.06));V.photo.Size=UDim2.fromOffset(px(D[3]*.88),px(D[3]*.88))
	local said=V.words(q.from,V.rank,q.fighter,Config.RoundsToWin)
	local room=px(M.room)
	for _,l in {{V.title,said.title,M.title},{V.sub,said.sub,M.sub}} do
		l[1].Text=l[2];put(l[1],px(l[3][1]),l[3][2],l[3][3])
		-- (a longer name is written smaller, never under what is read)
		if l[1].TextBounds.X>room then put(l[1],px(l[3][1]),l[3][2],l[3][3]*room/l[1].TextBounds.X) end
	end
	local G=M.go
	V.go.Position=UDim2.fromOffset(px(G[1]),px(G[2]));V.go.Size=UDim2.fromOffset(px(G[3]),px(G[4]))
	local yes,no=V.keys()
	V.cap=yes
	put(V.yes,0,M.yes[2],M.yes[3])
	V.yesKey.cap.Visible=yes~=nil and M.yesKey~=nil;V.noKey.cap.Visible=no~=nil and M.noKey~=nil
	if V.yesKey.cap.Visible then
		local z=math.max(px(M.yesKey[3]),18);V.yesKey.z,V.noKey.z=z,z
		F.write(V.yesKey,yes);F.write(V.noKey,no)
		V.yesKey.cap.Position=UDim2.fromOffset(px(M.yesKey[1]),px(M.yesKey[2]+M.yesKey[3]/2)-z/2)
		V.noKey.cap.Position=UDim2.fromOffset(px(M.noKey[1]),px(M.noKey[2]+M.yesKey[3]/2)-z/2)
	end
	V.yes.Position=UDim2.fromOffset(px(M.yes[1])-V.yes.TextBounds.X/2,V.yes.Position.Y.Offset)
	put(V.no,px(M.no[1]),M.no[2],M.no[3])
	-- what a finger or a mouse presses: all of the red, and all that is beside it
	local tall=math.max(px(G[4]),46);local top=px(G[2]+G[4]/2)-tall/2
	V.yesButton.Position=UDim2.fromOffset(px(G[1]),top);V.yesButton.Size=UDim2.fromOffset(px(G[3]),tall)
	local from=px(G[1]+G[3])+4
	V.noButton.Position=UDim2.fromOffset(from,top);V.noButton.Size=UDim2.fromOffset(math.max(72,px(M.no[1])+V.no.TextBounds.X+px(24)-from),tall)
	V.bar:lay(px(M.bar[1]),px(M.bar[2]),px(M.bar[3]),math.max(px(M.bar[4]),4))
	V.laid=V.seal(view)
	if Say.claim=="invite" then Say.below=at.y+at.h+6*u end
end
function V.seal(view):string
	return table.concat({view.X,view.Y,tostring(Say.at),V.title.TextBounds.X,V.yes.TextBounds.X,V.no.TextBounds.X,tostring((V.keys())),V.yesKey.text.TextBounds.X},"|")
end
function V.step()
	local now=os.clock()
	local q=V.q
	if q and not Say.on() then V.gone();V.fold();return end
	-- over a page and in a duel it is said, not laid; a level that takes the screen has it to itself
	local village=Say.where=="village" and Say.at~=nil
	if q and not village then
		if V.strip.Visible or Say.claim=="invite" then V.fold() end
		if not V.said then
			V.said=q.id
			Say.say("duels",q.from.." wants to fight you",{key="invite",from=q.until_-q.length,long=q.length,wait=true,words="Fight",act=function() V.said=nil;V.answer(true) end})
		end
		return
	end
	if V.said then V.said=nil;Say.clear("invite") end
	if q and Say.loud then if V.strip.Visible then V.fold() end;return end
	local still=K.reduced()
	local view=V.gui.AbsoluteSize
	if q then
		if not V.came then V.came=now;V.strip.Visible=true;V.lay(view);V.claim(true) end
		if V.laid~=V.seal(view) then V.lay(view) end
	end
	local out=if V.leaving then (if still then 1 else math.clamp((now-V.leaving)/V.TIME.go,0,1)^2) else 0
	if out>=1 then V.fold() return end
	local t=if still then 9 else now-(V.came or now)
	local come=ease(t,0,V.TIME.come)
	V.strip.Position=UDim2.fromOffset(V.home.X-(1-come+out)*(V.home.X+V.at.w/2+20),V.home.Y)
	-- the linen first, then who asks, then the red
	local said,red=ease(t,.14,.16),ease(t,.22,.16)
	V.title.TextTransparency=1-said;V.sub.TextTransparency=1-said
	V.go.ImageTransparency=1-red;V.yes.TextTransparency=1-red;V.no.TextTransparency=1-red
	for _,k in {V.yesKey,V.noKey} do k.cap.BackgroundTransparency=1-red;k.text.TextTransparency=1-red end
	if q then V.bar:set((q.until_-now)/math.max(q.length,.1)) end
	V.bar:see(said)
	V.watch(now)
end
function V.watch(now)
	local model=V.other and V.other.Character
	if not (V.head.Visible and model) or V.cam==false then return end
	if not V.cam then
		local ok,cam=pcall(function() return require(script.Parent.FaceCam).new(V.head,{turn=V.TURN,over=V.OVER,sketch=function(mood) return I.picture("face_"..mood) end}) end)
		V.cam=ok and cam or false
		if not V.cam then return end
	end
	pcall(function() V.cam:watch(model,now);V.cam:express("smug",now);V.cam:step(now) end)
end
return V
