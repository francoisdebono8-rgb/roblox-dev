-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/confirmation*.svg, erreur*, verrouille*; ECRANS.md
-- « Confirmation, erreur, pas encore ») One page for three things: is he sure, the village did not answer, this is not his
-- yet. The same band of night across the screen, one cut word, two lines, the red that costs nothing and the other way.
--   Ask.show(q,acts)   false while the DESIGN's screens are off: the caller asks its own way
--      q.word          cut in one blow: LEAVE THE DUEL?, NO ANSWER, NOT YET
--      q.lines         {what it costs or what it takes, how things stand}
--      q.yes, q.no     the red one, never a loss; the other
--      q.brush         the brush behind the picture: "duels", "settings", "techniques"
--      the picture     q.him=true: his own body, on his guard; q.drawing="settings": the mute bell;
--                      q.shade="tech_curse_mark": what is not his, a shape and a padlock (q.sign: its sign where nothing is drawn)
--      q.part, q.of    how far he is: 0..1, and « 6 of 9 »
--      q.page          over another page, not over the street
--      q.alive         function: false once what it asks about is over: it goes without an answer
--      acts.yes, acts.no
--   Ask.close()        without an answer (the page under it went away)
-- Presentation only: what an answer does is the caller's.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local A={}
-- the mock-ups' places (px of theirs): from the left and the middle's height; the picture from the right
A.WIDE={w=1600,h=900,words={120,324},cap=74,line={3,134,34,25,20},bar={3,4,420,24},part={440,24,20},go={110,650,390,66,23},no={560,692,22},noKey={518,28},yesKey=100,room=850,wordRoom=840}
A.PHONE={w=844,h=390,words={63.3,140.4},cap=35,line={2,66,20,16,14},bar={2,2,226,14},part={238,14,14},go={52,284,216,50,16},no={290,315,15.5},room=430,wordRoom=410}
A.BAND={top={.24,.12},foot={.90,.80},edge={6,3}} -- (of the height, at its left and at its right; the ivory thread over it)
A.LEAN=-3.2
A.CUT={gap=.58/14,shift=1.6/14}
A.AT={x=.775,y=.50,z=.90,him=.79} -- the picture's middle, its height (his own fists are wider than the drawing's)
A.BRUSH={.60,.02,.94}
A.LOCK={96,50}
A.TIME={come=.34,go=.24}
A.BLUR=12
A.HAZE,A.BACK,A.SHADE,A.INK=Color3.fromHex("#C9D3F0"),Color3.fromHex("#26315C"),Color3.fromHex("#3E4E6E"),Color3.fromHex("#4A66B8")
A.SIZE={him=1.02,drawing=.86,shade=.92}
-- where a drawing stands in its square picture: left, top, right, bottom, the picture's side
A.DRAWN={settings={140,22,395,543,560},tech_curse_mark={24,2,464,445,480},tech_wire_trap={47,4,480,458,480},tech_chidori={0,80,440,466,480},tech_phoenix_flower={37,32,471,454,480},tech_great_fireball={31,43,476,444,480}}
A.MOVES={{"Guard",0}}

-- ------------------------------------------------------------------ pure
function A.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then A.PHONE else A.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- A drawing whose own height is `z`, its own middle at `x`, `y`: where its whole picture goes {x, y, side}.
function A.fit(name:string?,x:number,y:number,z:number):{number}
	local d=A.DRAWN[name or ""]
	if not d then return {x-z/2,y-z/2,z} end
	local k=z/(d[4]-d[2])
	return {x-(d[1]+d[3])/2*k,y-(d[2]+d[4])/2*k,d[5]*k}
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- How the two answers are written on what is in his hand.
function A.keys():(string?,string?)
	local hand=require(script.Parent.Say).hand()
	if hand=="touch" then return nil,nil end
	if hand=="pad" then local P=require(Shared.Controls);return P.padText(P.PadLabel.Jump),P.padText(P.PadLabel.Dodge) end
	return "Enter","Backspace"
end

-- ------------------------------------------------------------------ on, off
function A.on():boolean return A.q~=nil and A.leaving==nil end
function A.show(q:any,acts:any?):boolean
	if not K.enabled() then return false end
	-- (another one takes its place: what a pad held before the first is what it gets back)
	if A.q then A.close();A.take() end
	if not A.wake() then return false end
	A.q,A.acts=q,acts or {}
	A.t0=os.clock();A.leaving=nil;A.laid=nil;A.pressed=nil;K.turned(A,true)
	A.still=K.reduced()
	A.calm=false;pcall(function() A.calm=require(script.Parent.VfxKit).calm==true end)
	A.gui.Enabled=true;A.ground.Visible=true
	A.fill()
	pcall(function()
		local G=game:GetService("GuiService")
		A.kept=G.SelectedObject
		-- (a pad starts on the one that costs nothing; what is under it no longer answers)
		G.SelectedObject=if require(script.Parent.Say).hand()=="pad" then A.yesButton else nil
	end)
	K.sound("wood")
	A.step()
	return true
end
function A.answer(yes:boolean)
	if not A.on() then return end
	local act=if yes then A.acts.yes else A.acts.no
	A.leaving=os.clock();K.turned(A,false)
	pcall(function() game:GetService("GuiService").SelectedObject=A.kept end);A.kept=nil
	if act then act() end
end
function A.close() if A.on() then A.leaving=os.clock();K.turned(A,false);pcall(function() game:GetService("GuiService").SelectedObject=A.kept end);A.kept=nil end end
-- It is gone: nothing of it stays.
function A.take()
	A.q,A.acts,A.leaving=nil,nil,nil
	if A.body then A.body:gone() end;A.body=nil
	A.gui.Enabled=false;A.ground.Visible=false
	A.blur.Enabled=false
end

-- ------------------------------------------------------------------ making
function A.wake():boolean
	if A.gui then return true end
	local player=Players.LocalPlayer
	local home=player and player:FindFirstChildOfClass("PlayerGui")
	if not home then return false end
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelAsk";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=93;gui.Enabled=false
	gui.Parent=home
	-- its night goes to the edges of the glass, notch or not
	local glass=require(script.Parent.Glass).sheet(gui,"NinjaDuelAskGlass",-1)
	A.gui=gui
	local ground=K.make("Frame",glass or gui,{Name="AskGround",BackgroundTransparency=1,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=1})
	A.ground=ground
	A.veil=K.make("Frame",ground,{Name="Veil",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),ZIndex=1})
	A.thread=K.make("Frame",ground,{Name="Thread",BackgroundColor3=C.ivory,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=2})
	A.night={};for i=1,2 do A.night[i]=K.make("Frame",ground,{Name="Night",BackgroundColor3=C.night,BackgroundTransparency=.03,BorderSizePixel=0,AnchorPoint=Vector2.new(.5,.5),ZIndex=3}) end
	A.brush=I.draw(ground,"sp_duels",A.INK,{ZIndex=4})
	A.him=K.make("Frame",ground,{Name="Him",BackgroundTransparency=1,ZIndex=5})
	A.picture=I.draw(ground,"settings",Color3.new(1,1,1),{Name="Picture",ZIndex=5})
	A.shade=I.sign(ground,"techniques",10,A.SHADE,{ZIndex=5});A.shade.Name="Shade"
	A.stone=I.draw(ground,"disc",C.ivory,{Name="Stone",ZIndex=6});A.lock=I.sign(ground,"padlock",10,C.ink,{ZIndex=7})
	-- nothing under it is pressed, and a duel lets the mouse go
	A.wall=K.make("TextButton",gui,{Name="Wall",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,Modal=true,Size=UDim2.fromScale(1,1),ZIndex=1})
	local s=K.make("Frame",gui,{Name="Said",BackgroundTransparency=1,Rotation=A.LEAN,Size=UDim2.fromOffset(0,0),ZIndex=3})
	A.said=s
	A.lines={F.words(s,25,"strong",C.ivory,{Name="Line1",ZIndex=3}),F.words(s,20,"body",A.HAZE,{Name="Line2",ZIndex=3})}
	A.bar=require(script.Parent.InkBar).new(s,C.ivory,A.BACK,3)
	A.partWords=F.words(s,20,"strong",C.ivory,{Name="Part",ZIndex=3})
	A.go=I.shape(gui,"trait",C.red,{Name="Go",ZIndex=3})
	A.yes=F.words(gui,23,"strong",Color3.new(1,1,1),{Name="Yes",AutomaticSize=Enum.AutomaticSize.None,TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0),ZIndex=4})
	A.no=F.words(gui,22,"strong",C.ivory,{Name="No",ZIndex=4})
	A.yesKey,A.noKey=F.key(gui,C.ivory,C.ink),F.key(gui,C.ivory,C.ink)
	local function press(name,yes)
		local b=K.make("TextButton",gui,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,ZIndex=8})
		b.Activated:Connect(function() A.answer(yes) end)
		b.MouseEnter:Connect(function() if not yes then A.hot=true end end);b.MouseLeave:Connect(function() if not yes then A.hot=nil end end)
		b.SelectionGained:Connect(function() A.hot=if yes then nil else true end)
		return b
	end
	A.yesButton=press("Accept",true);A.noButton=press("Leave",false)
	A.blur=K.make("BlurEffect",game:GetService("Lighting"),{Name="NinjaAskBlur",Size=0,Enabled=false})
	UIS.InputBegan:Connect(function(input)
		if not A.on() or not K.free(A) then return end
		local kc=input.KeyCode
		if kc==Enum.KeyCode.Return or kc==Enum.KeyCode.KeypadEnter then A.answer(true)
		elseif kc==Enum.KeyCode.Backspace or kc==Enum.KeyCode.ButtonB then A.answer(false) end
	end)
	RunService.RenderStepped:Connect(function() if A.q then local ok,err=pcall(A.step);if not ok and not A.told then A.told=true;warn("[PageAsk] "..tostring(err)) end end end)
	return true
end
-- What this one says and shows.
function A.fill()
	local q=A.q
	for i,l in A.lines do l.Text=(q.lines or {})[i] or "" end
	A.yes.Text=q.yes or "Go on";A.no.Text=q.no or "Back"
	A.partWords.Text=q.of or ""
	A.bar:set(q.part or 0);A.bar:show(q.part~=nil);A.partWords.Visible=q.part~=nil
	I.show(A.brush,"sp_"..(q.brush or "duels"))
	A.picture.Visible=q.drawing~=nil or q.shade~=nil
	A.picture.ImageColor3=if q.shade then A.SHADE else Color3.new(1,1,1)
	if q.drawing then I.show(A.picture,q.drawing) elseif q.shade then I.show(A.picture,q.shade.."#") end
	A.shade.Visible=q.sign~=nil and q.shade==nil
	if A.shade.Visible then F.resign(A.shade,q.sign) end
	local locked=q.shade~=nil or q.sign~=nil
	A.stone.Visible=locked;A.lock.Visible=locked
	if A.body then A.body:gone() end;A.body=nil
	if q.him then
		local model=Players.LocalPlayer and Players.LocalPlayer.Character
		-- (never in the frame the page comes in)
		task.defer(function()
			if A.q~=q or not model then return end
			local ok,made=pcall(require(script.Parent.FightBody).new,A.him,model,{moves=A.MOVES,face="focus",turn=14,z=5})
			if not ok then warn("[PageAsk] "..tostring(made)) elseif A.q==q then A.body=made or nil elseif made then made:gone() end
		end)
	end
end

-- ------------------------------------------------------------------ places
function A.lay(view)
	local q=A.q
	local M,u=A.measures(view.X,view.Y);A.M,A.u=M,u
	local glass=A.ground.AbsoluteSize
	if glass.X<2 then glass=view end
	local off=A.gui.AbsolutePosition-A.ground.AbsolutePosition
	local function px(v) return v*u end
	local function down(y) return view.Y/2+px(y-M.h/2) end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,x,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM) end
	-- the night: a sheet for each of its edges, which do not lean the same
	local long=math.sqrt(glass.X^2+glass.Y^2)*1.3;local deep=view.Y*.52
	A.sheets={}
	for i,e in {A.BAND.top,A.BAND.foot} do
		local a=math.atan2((e[2]-e[1])*view.Y,view.X);local s=if i==1 then 1 else -1
		local n=A.night[i]
		n.Size=UDim2.fromOffset(long,deep);n.Rotation=math.deg(a)
		A.sheets[i]={g=n,a=a,x=off.X+view.X/2-math.sin(a)*s*deep/2,y=off.Y+(e[1]+e[2])/2*view.Y+math.cos(a)*s*deep/2}
	end
	local thick=px(A.BAND.edge[if M==A.PHONE then 2 else 1])
	local top=A.sheets[1]
	A.thread.Size=UDim2.fromOffset(long,thick+2);A.thread.Rotation=math.deg(top.a)
	local back=deep/2+thick/2-1
	A.sheets[3]={g=A.thread,a=top.a,x=top.x+math.sin(top.a)*back,y=top.y-math.cos(top.a)*back}
	-- behind what is shown, its brush
	local h=view.Y
	local B=A.BRUSH
	local function right(part) return view.X-(1-part)*M.w*u end
	A.brush.Position=UDim2.fromOffset(off.X+right(B[1]),off.Y+down(B[2]*M.h));A.brush.Size=UDim2.fromOffset(px(B[3]*M.h),px(B[3]*M.h))
	local cx,cy=off.X+right(A.AT.x),off.Y+down(A.AT.y*M.h)
	local z=px(A.AT.z*M.h)
	local him=z*A.SIZE.him
	-- (each has its own place kept: he comes up to it, and a pixel lost at each step would leave him under it)
	A.him.Size=UDim2.fromOffset(him,him);A.homes={{A.him,off.X+right(A.AT.him)-him/2,cy-him/2}}
	local p=A.fit(q.drawing or q.shade,cx,cy,z*(if q.drawing then A.SIZE.drawing else A.SIZE.shade))
	A.picture.Size=UDim2.fromOffset(p[3],p[3]);A.homes[2]={A.picture,p[1],p[2]}
	local g=z*.66
	A.shade.Size=UDim2.fromOffset(g,g);A.homes[3]={A.shade,cx-g/2,cy-g/2}
	local k=px(A.LOCK[if M==A.PHONE then 2 else 1])
	A.stone.Size=UDim2.fromOffset(k,k);A.stone.Position=UDim2.fromOffset(cx-k/2,cy-k/2)
	local s=math.max(k*.56,K.LEAST.sign);A.lock.Size=UDim2.fromOffset(s,s);A.lock.Position=UDim2.fromOffset(cx-s/2,cy-s/2)
	-- the word, its two lines, how far he is
	A.said.Position=UDim2.fromOffset(px(M.words[1]),down(M.words[2]))
	if A.word then A.word.gui:Destroy() end
	local cap=px(M.cap)
	local function cut() A.word=I.word(A.said,cap,C.ivory,{ZIndex=3},A.CUT);A.word.set(q.word,true) end
	cut();if A.word.width>px(M.wordRoom) then cap*=px(M.wordRoom)/A.word.width;A.word.gui:Destroy();cut() end
	A.letters={};for _,d in A.word.gui:GetDescendants() do if d:IsA("ImageLabel") then table.insert(A.letters,d) end end
	local L=M.line
	for i,l in A.lines do
		local v=size(L[3+i]);put(l,px(L[1]),px(L[2]+(i-1)*L[3]),v)
		local wide=l.TextBounds.X
		if wide>px(M.room) then put(l,px(L[1]),px(L[2]+(i-1)*L[3]),math.max(K.LEAST.read,v*px(M.room)/wide)) end
	end
	local under=L[2]+#A.lines*L[3]
	A.bar:lay(px(M.bar[1]),px(under+M.bar[2]),px(M.bar[3]),px(M.bar[4]))
	put(A.partWords,px(M.bar[1]+M.part[1]),px(under+M.part[2]),size(M.part[3]))
	-- the red, and the other way
	local G=M.go
	A.go.Position=UDim2.fromOffset(px(G[1]),down(G[2]));A.go.Size=UDim2.fromOffset(px(G[3]),px(G[4]))
	local v=size(G[5]);A.yes.TextSize=v;A.yes.Size=UDim2.fromOffset(px(G[3]),v);A.yes.Position=UDim2.fromOffset(px(G[1]+G[3]*.455),down(G[2]+G[4]*.63)-v*F.BASE/F.EM)
	local yes,no=A.keys();A.caps=yes
	A.yesKey.cap.Visible=yes~=nil and M.noKey~=nil;A.noKey.cap.Visible=no~=nil and M.noKey~=nil
	local x=px(M.no[1])
	local from=x
	if A.noKey.cap.Visible then
		local c=math.max(px(M.noKey[2]),20);A.yesKey.z,A.noKey.z=c,c
		F.write(A.yesKey,yes);F.write(A.noKey,no)
		local middle=down(G[2]+G[4]/2+1)
		A.yesKey.cap.Position=UDim2.fromOffset(math.max(8,px(M.yesKey)-A.yesKey.cap.Size.X.Offset),middle-c/2)
		from=px(M.noKey[1]);A.noKey.cap.Position=UDim2.fromOffset(from,middle-c/2)
		x=math.max(x,from+A.noKey.cap.Size.X.Offset+px(14))
	end
	put(A.no,x,down(M.no[2]),size(M.no[3]))
	local tall=math.max(px(G[4]),48);local mid=down(G[2]+G[4]/2)
	A.yesButton.Position=UDim2.fromOffset(px(G[1]),mid-tall/2);A.yesButton.Size=UDim2.fromOffset(px(G[3]),tall)
	A.noButton.Position=UDim2.fromOffset(from-12,mid-tall/2);A.noButton.Size=UDim2.fromOffset(math.max(80,x-from+A.no.TextBounds.X+28),tall)
	A.rose=nil
	A.laid=A.seal(view)
end
function A.seal(view):string
	return table.concat({view.X,view.Y,A.ground.AbsoluteSize.X,A.lines[1].TextBounds.X,A.lines[2].TextBounds.X,A.no.TextBounds.X,A.noKey.text.TextBounds.X,tostring((A.keys()))},"|")
end

-- ------------------------------------------------------------------ what moves
function A.step()
	local now=os.clock()
	if A.q.alive and not A.leaving and not A.q.alive() then A.close() end
	local view=A.gui.AbsoluteSize
	if A.laid~=A.seal(view) then A.lay(view) end
	local t=if A.still then 9 else now-A.t0
	local v=if A.leaving then (if A.still then 0 else 1-math.clamp((now-A.leaving)/A.TIME.go,0,1)) else 1
	if v<=0 then A.take() return end
	-- the night from the left in one stroke, its word, what it costs, then the red; he comes up behind
	local night=ease(t,0,A.TIME.come)
	local far=A.ground.AbsoluteSize.X
	for i,s in A.sheets do s.g.Position=UDim2.fromOffset(s.x-(1-night)*(far+200)*math.cos(s.a),s.y-(1-night)*(far+200)*math.sin(s.a)) end
	for i=1,2 do A.night[i].BackgroundTransparency=1-.97*v end
	A.thread.BackgroundTransparency=1-v
	A.veil.BackgroundTransparency=1-(if A.q.page then .62 else .40)*night*v
	if not A.calm then A.blur.Enabled=not A.q.page;A.blur.Size=A.BLUR*night*v end
	local ink=ease(t,.10,.28)
	A.brush.ImageTransparency=1-.9*ink*v
	local up=ease(t,.14,.30)
	local rise=(1-up)*40*A.u
	if A.rose~=rise then
		A.rose=rise
		for _,h in A.homes do h[1].Position=UDim2.fromOffset(h[2],h[3]+rise) end
	end
	A.picture.ImageTransparency=1-up*v;A.shade.ImageTransparency=1-up*v
	local stone=ease(t,.34,.12)*v;A.stone.ImageTransparency=1-stone;A.lock.ImageTransparency=1-stone
	if A.body then A.body:pose(t);A.body:show(v) end
	local word=ease(t,.16,.12)*v
	for _,g in A.letters do g.ImageTransparency=1-word end
	for i,l in A.lines do l.TextTransparency=1-ease(t,.20+i*.05,.16)*v end
	local far_=ease(t,.32,.16)*v
	A.bar:see(far_);A.partWords.TextTransparency=1-far_
	local red=ease(t,.26,.16)*v
	A.go.ImageTransparency=1-red;A.yes.TextTransparency=1-red;A.no.TextTransparency=1-red
	A.no.TextColor3=if A.hot then Color3.new(1,1,1) else C.ivory
	for _,k in {A.yesKey,A.noKey} do k.cap.BackgroundTransparency=1-red;k.text.TextTransparency=1-red end
end
return A
