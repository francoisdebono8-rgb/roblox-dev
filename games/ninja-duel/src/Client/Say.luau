-- (DEV 26/12, after the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/annonces*.svg, ECRANS.md « Annonces ») One form
-- for everything the village tells him: a stroke of night ink where the goal is said, a sign, one sentence, at most one
-- thing to do. One at a time, from one list. It takes the place of a red stamp, a brown pill, a black band and Roblox's own
-- notice, each with its letters, while the DESIGN's screens are on; off, `say` answers nil and each stays as it was.
--   Say.say(sign,phrase,more)   -> a handle ({gone=function}), or nil (the caller says it its own way)
--      more.words, more.act     the thing to do, what a press on it does
--      more.key                 what it is about: a new one takes the place of the old
--      more.hold                how long it stays (4 s); true: until it is taken away (an answer is awaited)
--      more.from, more.long     its time burns down (s, os.clock)
--      more.wait                it burns, and waits for an answer all that time: what passes is said before it
--   Say.notice(text,acts)       a line of the server's, in capitals: its sentence, its sign, what can be done about it
--   Say.stage(where,held)       "village"; "duel" and "page": at the foot of the screen, over nothing he reads or presses
--   Say.place(at)               the village's own places (Client/HubLayout's `ink`)
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Text=require(Shared.Text)
local K=require(script.Parent.PageKit)
local S={}
-- the mock-ups' places, from an announcement's own corner
S.WIDE={w=1600,h=900,sign={0,16,42},text={60,47,24},act={34,22},bar={62,420,10},stroke={-56,-14,104,180,40},sent=68}
S.PHONE={w=844,h=390,sign={0,7,25},text={36,25,15},act={18,13.8},bar={33,250,6},stroke={-28,-6,50,92,22},sent=48}
S.TIME={come=.20,go=.14}
S.HOLD=4
S.STALE=8       -- one that has waited longer than that is not said any more (« not enough Ryō », long after)
S.ACT=Color3.fromHex("#A9BBE8")

-- ------------------------------------------------------------------ pure
-- Which one is said now: what burns down first, then what passes (in its order), then what waits for an answer.
function S.first(list:{any},now:number):any?
	local best,rank=nil,-1
	for _,q in list do
		local r=if q.wait or q.hold==true then 1 elseif q.long then 3 else 2
		-- (the last to burn, the first to pass, the last to wait)
		if r>rank or (r==rank and r~=2) then best,rank=q,r end
	end
	return best
end
-- Whether it is over: its time burnt, its seconds said, or it waited too long to be said at all.
function S.over(q,now:number):boolean
	if q.long then return now>=q.from+q.long end
	if q.hold==true then return false end
	if q.at then return q.told+(now-q.at)>=q.hold end
	return q.told<=0 and now-q.born>S.STALE
end
-- What a line of the server's says, and its sign: {sign, phrase, words, act}. `act`: the name of what a press does.
-- `{1}`: what the line has there; `{n1}`: the same, a name written as a name (the server shouts them).
S.SAID={
	{"^NOT ENOUGH RYŌ","shop","Not enough Ryō","See what pays","duels"},
	{"^NOT ENOUGH SKILL POINTS","techniques","Not enough points yet","See what pays","duels"},
	{"^NOT ENOUGH NINJA POINTS","techniques","Not enough ninja points yet"},
	{"^TIER (%u+) OPENS AT (%d+) NINJA POINTS","padlock","This one opens at {2} ninja points"},
	{"^CHOOSE A NATURE FIRST","padlock","Choose a nature first"},{"^NEEDS (.+)$","padlock","You need {n1} first"},
	{"^KIT NOT LEARNED","padlock","Not your ninja yet. Try him in practice"},{"^CHOOSE A FIGHTER FIRST","padlock","Choose a ninja first"},
	{"^ALREADY YOURS","dressing","It is yours already"},{"^ALREADY [UL][NE]","techniques","You know it already"},
	{"^NOT EARNED YET","padlock","Not earned yet"},{"^NODE NOT AVAILABLE YET","padlock","Not open yet"},{"^NOT SOLD FOR","close","Not for sale"},
	{"^CODE NOT FOUND","close","No such code"},{"^CODE ALREADY USED","close","You used this code already"},
	{"^CODE NOT OPEN YET","padlock","This code is not open yet"},{"^CODE EXPIRED","close","This code is over"},{"^CODE ACCEPTED","shop","Code accepted"},
	{"^CODE (.+): %+(%d+) RYŌ$","shop","Code {1}: {2} Ryō for you"},{"^CODE (.+): XP ×2 FOR (%d+) MIN$","techniques","Code {1}: XP counts twice for {2} min"},
	{"^CODE (.+): (.+) IS YOURS$","dressing","Code {1}: {n2} is yours"},
	{"^(.+) LEFT KONOHA WITH YOUR (%d+) RYŌ$","shop","{n1} left Konoha with your {2} Ryō"},
	{"^TOO FAR FROM THE","pin","Come closer first"},{"^TOO FAR FROM YOU ON THE LADDER","trophy","Too far from you on the ladder"},
	{"^THE ŌTSUTSUKI IS FIGHTING","trophy","The Ōtsutsuki is fighting someone. Try again soon"},
	{"^PROFILE NOT LOADED","close","Your profile is still loading"},{"^BUSY$","close","Wait a moment"},
	{"^NO PRIVATE DUEL WITH THIS CODE","duels","No duel waits behind this code"},{"^NO FREE CODE","close","No code free just now. Try again"},
}
function S.read(text:string):any
	local up=Text.upper(text)
	local words=require(script.Parent.PageMenu).words -- (asked here: a module may not be waited for inside a gsub)
	for _,q in S.SAID do
		local got={string.match(up,q[1])}
		if got[1] then
			local phrase=string.gsub(q[3],"{(n?)(%d)}",function(name,i) local v=got[tonumber(i)] or "";return if name=="n" then words(v) else v end)
			return {sign=q[2],phrase=phrase,words=q[4],act=q[5]}
		end
	end
	return {sign="talk",phrase=require(script.Parent.FightHud).plain(text)}
end
-- Where it stands and how large (px): its corner, and the width it has. `at`: the village's places; `where`: the stage.
-- In a duel: at the foot, on the left, over the word « Controls », clear of the seals and of a phone's buttons.
-- `last`: how far its ink goes (a part of the screen; on a phone, from the right, the arc of its buttons: FightTouch),
-- `fade`: its last bristles, without a word on them.
S.DUEL={up=74,last=.545,arc=298,fade=36}
function S.corner(at,view:Vector2,where:string,bar:number):any
	local phone=view.Y<560 and view.X>view.Y
	local M=if phone then S.PHONE else S.WIDE
	local u=if phone then math.min(view.X/M.w,view.Y/M.h) else (if at then at.scale else math.clamp(math.min(view.X/1280,view.Y/720),.55,1))
	local out={M=M,u=u,far=view.X-16}
	if where=="village" and at then
		-- (its words where the goal's are)
		out.x=at.pill.x+68*at.scale-M.text[1]*u
		out.y=at.pill.y+46*at.scale-(M.sign[2]+M.sign[3]/2)*u
		out.far=at.map.x-70*u
		-- (`S.below`: the invitation is there, it goes under it)
		if S.below then out.y=math.max(out.y,S.below) end
	else
		out.x=16*u+8;out.y=view.Y-(M.stroke[3]+M.stroke[2]+10)*u
		if where=="duel" then
			out.last=if phone then view.X-S.DUEL.arc*math.clamp(math.min(view.X/760,view.Y/390),.6,1.5) else view.X*S.DUEL.last
			out.far=out.last-S.DUEL.fade*u
			if not phone then out.y-=S.DUEL.up*u end
		end
	end
	if out.y<40 then out.x=math.max(out.x,bar+10*u) end
	return out
end
local function ease(t:number,long:number):number local k=math.clamp(t/long,0,1);return 1-(1-k)^3 end

-- ------------------------------------------------------------------ the list
S.list={}
S.where="village"
function S.on():boolean local ok,on=pcall(K.enabled);return ok and on==true end
function S.say(sign:string,phrase:string,more:any?):any?
	if not S.on() then return nil end
	more=more or {}
	local now=os.clock()
	local q={sign=sign,phrase=phrase,words=more.words,act=more.act,key=more.key,hold=more.hold or S.HOLD,from=more.from or now,long=more.long,wait=more.wait,born=now,told=0}
	for i,p in S.list do
		-- (the same again: one, said a little longer)
		if (q.key~=nil and p.key==q.key) or (p.phrase==phrase and p.sign==sign) then
			S.list[i]=q
			-- (another sentence comes in as they all do; the same one stays where it is)
			if S.now==p then S.now=q;S.dirty=true;q.at=now;if p.phrase~=phrase then S.came=now end end
			S.wake()
			return S.handle(q)
		end
	end
	table.insert(S.list,q)
	S.wake()
	return S.handle(q)
end
function S.handle(q) return {gone=function() S.drop(q) end,of=q} end
function S.drop(q) local i=table.find(S.list,q);if i then table.remove(S.list,i) end end
function S.clear(key:string?)
	for i=#S.list,1,-1 do if key==nil or S.list[i].key==key then table.remove(S.list,i) end end
end
-- `acts`: {duels=function, …}: what can be done about it.
function S.notice(text:string,acts:any?):any?
	if not S.on() then return nil end
	local r=S.read(text)
	local act=acts and r.act and acts[r.act]
	return S.say(r.sign,r.phrase,{words=if act then r.words else nil,act=act})
end
-- `held`: (27/12) the fight is on, it holds his mouse and leaves Enter free; at its end, at a tournament's table, Enter is theirs.
S.held=true
function S.stage(where:string,held:boolean?) held=held~=false;if where~=S.where or held~=S.held then S.where,S.held=where,held;S.dirty=true end end
function S.place(at) S.at=at;S.dirty=true end
-- Whether one is seen in the village, where the goal and the purse are said too.
function S.there():boolean return S.where=="village" and S.now~=nil and (S.seen or 0)>.02 end

-- ------------------------------------------------------------------ making
function S.wake()
	if S.gui then return end
	local player=Players.LocalPlayer
	local home=player and player:FindFirstChildOfClass("PlayerGui")
	if not home then return end
	local I=require(script.Parent.Ink)
	local F=require(script.Parent.FightHud)
	local Bar=require(script.Parent.InkBar)
	local C=I.C
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelSay";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=95
	local box=K.make("Frame",gui,{Name="Say",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=1})
	S.box=box
	S.stroke=I.draw(box,"stroke",C.night,{ImageTransparency=.05,ZIndex=1})
	S.sign=I.sign(box,"talk",10,C.ivory,{ZIndex=2})
	S.text=F.words(box,24,"strong",C.ivory,{Name="Phrase",ZIndex=2})
	S.word=F.words(box,22,"strong",S.ACT,{Name="Act",ZIndex=2})
	S.bar=Bar.new(box,C.ivory,nil,2)
	S.button=K.make("TextButton",box,{Name="Do",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=4})
	S.button.Activated:Connect(function() S.press() end)
	S.button.MouseEnter:Connect(function() S.hot=true end);S.button.MouseLeave:Connect(function() S.hot=nil end)
	-- (its key, where nothing points at the words)
	S.key=F.key(box,C.ivory,C.ink);S.key.cap.ZIndex=3;S.key.text.ZIndex=4;S.key.cap.Visible=false
	local UIS=game:GetService("UserInputService")
	UIS.InputBegan:Connect(function(input,processed)
		-- (27/12: a page came or went with this same press, it was for that page)
		if processed or not S.asks() or not K.free() then return end
		local _,code=S.keyed()
		if code and input.KeyCode==code then S.press() end
	end)
	gui.Parent=home
	S.gui=gui
	RunService.RenderStepped:Connect(function() if #S.list>0 or S.now then local ok,err=pcall(S.step);if not ok and not S.told then S.told=true;warn("[Say] "..tostring(err)) end end end)
end
-- Whether what is said waits for a press.
function S.asks():boolean return S.now~=nil and S.now.act~=nil and not S.leaving end
-- What is in his hand: "pad", "touch", or "keys" (and its mouse).
function S.hand():string
	local ok,last=pcall(function() return game:GetService("UserInputService"):GetLastInputType() end)
	if not ok or not last then return "keys" end
	if last==Enum.UserInputType.Touch then return "touch" end
	return if string.sub(last.Name,1,7)=="Gamepad" then "pad" else "keys"
end
-- The key that does what is offered, as it is written, and the key itself. None where a finger or a mouse presses the words.
-- `S.claim`: the invitation on its linen has the village's keys first (Client/InviteInk).
function S.keyed():(string?,any)
	local hand=S.hand()
	if hand=="pad" then
		if S.where=="village" then if S.claim then return nil,nil end;return "→",Enum.KeyCode.DPadRight end
		-- (on a page the cross walks from one thing to the next; in a duel it is his weapon's and his escape's)
		return require(script.Parent.PageMenu).words(require(Shared.Controls).padText("TOUCHPAD")),Enum.KeyCode.ButtonSelect
	end
	-- (a fight holds the mouse)
	if hand=="keys" and S.where=="duel" and S.held then return "Enter",Enum.KeyCode.Return end
	return nil,nil
end
-- Whether E belongs to someone he can speak to: his own word is on the screen then.
S.prompts={}
pcall(function()
	local PPS=game:GetService("ProximityPromptService")
	PPS.PromptShown:Connect(function(prompt) S.prompts[prompt]=true end)
	PPS.PromptHidden:Connect(function(prompt) S.prompts[prompt]=nil end)
end)
function S.crowded():boolean
	for p in S.prompts do if p.Parent==nil or p.Enabled==false then S.prompts[p]=nil else return true end end
	return false
end
function S.press()
	local q=S.now
	if not (q and q.act) or S.leaving then return end
	S.drop(q);S.leaving=os.clock()
	q.act()
end

-- ------------------------------------------------------------------ what moves
function S.lay()
	local q=S.now
	local I=require(script.Parent.Ink)
	local F=require(script.Parent.FightHud)
	local view=S.gui.AbsoluteSize
	local loose=S.loose()
	local at=S.corner(S.at,view,if loose then "page" else S.where,K.bar())
	local M,u=at.M,at.u
	S.home=at
	local function px(v) return v*u end
	local function put(t,x,baseline,v) local z=math.max(v*F.EM*u,K.LEAST.read);t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,px(baseline)-z*F.BASE/F.EM) end
	F.resign(S.sign,q.sign)
	local s=math.max(px(M.sign[3]),K.LEAST.sign)
	S.sign.Size=UDim2.fromOffset(s,s);S.sign.Position=UDim2.fromOffset(px(M.sign[1]),px(M.sign[2]+M.sign[3]/2)-s/2)
	S.text.Text=q.phrase;put(S.text,px(M.text[1]),M.text[2],M.text[3])
	-- (a long sentence stays on the screen, smaller, never under what is read)
	local room=at.far-at.x-px(M.text[1])-(if q.words then px(150)+(if S.keyed() then px(56) else 0) else 0)
	if S.text.TextBounds.X>room then put(S.text,px(M.text[1]),M.text[2],M.text[3]*math.max(.62,room/S.text.TextBounds.X)) end
	local wide=S.text.TextBounds.X
	local right=px(M.text[1])+wide
	S.word.Visible=q.words~=nil;S.button.Visible=q.words~=nil
	S.cap=if q.words then (S.keyed()) else nil;S.key.cap.Visible=S.cap~=nil
	if S.cap then
		S.key.z=math.max(px(28),22);S.key.cap.Position=UDim2.fromOffset(right+px(M.act[1]),px(M.sign[2]+M.sign[3]/2)-S.key.z/2);F.write(S.key,S.cap)
		right+=S.key.cap.Size.X.Offset+px(12)
	end
	if q.words then
		S.word.Text=q.words;put(S.word,right+px(M.act[1]),M.text[2],M.act[2])
		local tall=math.max(48,px(M.stroke[3]*.6))
		S.button.Position=UDim2.fromOffset(right+px(M.act[1])-14,px(M.sign[2]+M.sign[3]/2)-tall/2);S.button.Size=UDim2.fromOffset(S.word.TextBounds.X+28,tall)
	end
	-- (27/12: at the foot on the left it was on every page's « Back »)
	S.size=Vector2.new((if q.words then right+px(M.act[1])+S.word.TextBounds.X else right)-px(M.sign[1]),px(M.sign[3]))
	if loose then
		local to=S.spot(view,u)
		at.x,at.y=to.X-px(M.sign[1]),to.Y-px(M.sign[2])
	end
	local long=(wide*1.115+px(M.stroke[4])+(if q.words then S.word.TextBounds.X*1.02+px(M.stroke[5]) else 0))/.70
	if at.last then long=math.min(long,at.last-at.x-px(M.stroke[1])) end
	S.long=long
	S.stroke.Position=UDim2.fromOffset(px(M.stroke[1]),px(M.stroke[2]));S.stroke.Size=UDim2.fromOffset(long,px(M.stroke[3]))
	S.bar:lay(px(M.text[1]),px(M.bar[1]),math.min(px(M.bar[2]),wide),math.max(px(M.bar[3]),4));S.bar:show(q.long~=nil)
	S.laid=S.seal(view)
end
-- Whether it looks for its place: over a page and over the end of a duel. In the street and in a fight it has its own.
function S.loose():boolean return S.where=="page" or (S.where=="duel" and not S.held) end
S.OWN={NinjaDuelSay=true,NinjaDuelInvite=true}
function S.spot(view,u:number):(Vector2,number)
	local Place=require(script.Parent.SayPlace)
	return Place.find(S.size,view,u,K.bar(),view.Y<560 and view.X>view.Y,Place.busy(S.gui.Parent,S.OWN,S.gui))
end
-- What its places depend on.
function S.seal(view):string return table.concat({view.X,view.Y,S.text.TextBounds.X,S.key.text.TextBounds.X,S.where,tostring(S.below),tostring(S.loose() and K.turnedTime)},"|") end
function S.step()
	local now=os.clock()
	if not S.on() then S.clear() end
	-- what is over goes; then what comes first
	for i=#S.list,1,-1 do if S.over(S.list[i],now) then table.remove(S.list,i) end end
	local want=S.first(S.list,now)
	if S.now and S.now~=want and not S.leaving then
		-- (one that passes keeps the seconds it had left)
		if S.now.at then S.now.told+=now-S.now.at;S.now.at=nil end
		S.leaving=now
	end
	if S.leaving and (now-S.leaving>=S.TIME.go or K.reduced()) then S.now=nil;S.leaving=nil end
	if not S.now then
		S.box.Visible=false;S.seen=0
		S.hush(false)
		if not want then return end
		S.now=want;want.at=now;S.came=now;S.dirty=true
	end
	S.hush(S.where=="village")
	local q=S.now
	local view=S.gui.AbsoluteSize
	if S.dirty or (q.words~=nil and S.cap~=(S.keyed())) or S.laid~=S.seal(view) then S.dirty=nil;S.lay() end
	local still=K.reduced()
	local come=if still then 1 else ease(now-S.came,S.TIME.come)
	local v=if S.leaving then 1-math.clamp((now-S.leaving)/S.TIME.go,0,1) else come
	S.seen=v
	S.box.Visible=true
	-- laid from the left: the ink first, its words on it
	S.box.Position=UDim2.fromOffset(S.home.x-(1-come)*36*S.home.u,S.home.y)
	S.stroke.ImageTransparency=1-.95*v
	S.stroke.Size=UDim2.fromOffset(S.long*(.55+.45*come),S.stroke.Size.Y.Offset)
	S.sign.ImageTransparency=1-v;S.text.TextTransparency=1-v;S.word.TextTransparency=1-v
	S.word.TextColor3=if S.hot then Color3.new(1,1,1) else S.ACT
	S.key.cap.BackgroundTransparency=1-v;S.key.text.TextTransparency=1-v
	if q.long then S.bar:set(1-(now-q.from)/q.long) end
	S.bar:see(v)
end
-- The goal waits while one is said in its place (Client/VillageHud).
function S.hush(on:boolean)
	if S.quiet==on then return end
	S.quiet=on
	local H=S.hud
	if H and H.hush then H:hush("say",on) end
end
return S
