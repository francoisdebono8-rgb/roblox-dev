-- (DEV 26/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/dialogue*.svg, ECRANS.md « Dialogue ») Someone speaks: he
-- is there in the street (Client/TalkLens) and his words pass under him on a strip of torn linen, his name on a stroke of
-- night. They are written letter by letter (25 ms); a press finishes them, the next one goes on; held, all of it is passed.
--   T.play(pages,done)   false while the DESIGN's screens are off: the caller says it its own way
--      pages             {{who, line, sub, model, moves, here}…}: his name, what he says, what it comes to; who is seen, how he stands
--                        (`here`: he is really there, before the walker: the lens comes to him, no copy of him is stood)
--      done(passed)      once the last one is read, or all of it passed
--   T.on()   T.press()   T.pass()   T.close() (without a word: the street was taken away)
-- Presentation only: what the end of it means is the caller's.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local T={}
-- the mock-ups' places: from the left (or, `right`, from the right) and from the foot of the screen, in px of theirs
T.WIDE={w=1500,h=900,least=.62,most=1.6,torn=.80,strip={left=106,right=106,up=296,h=214},name={150,330,-40,-16,330,84,34,24},line={160,198,28},sub={160,158,23},room=340,more={229.8,146.1,65,24.7,64,18},key={312,150,32},pass={160,32,18}}
T.PHONE={h=390,least=.85,most=1.35,torn=.62,strip={left=24,right=24,up=132,h=112},name={40,150,-20,-9,178,46,19,15.5},line={46,78,16.5},sub={46,55,14},room=112,more={91.9,59.2,34.7,14.6,34,11},pass={18,28,15}}
T.LEAN,T.NAME_LEAN,T.MORE_LEAN=-.7,-2,-6
T.SHADE={4,8}
T.LETTER=.025
T.HOLD=.6      -- held that long, all of it is passed
T.TIME={come=.28,after=.16,go=.20}
T.FIRST=.45    -- the first word waits for the lens to be nearly there
T.LINEN,T.SHADOW,T.SOFT=Color3.fromHex("#EEE4CE"),Color3.fromHex("#0B0F1E"),Color3.fromHex("#3A332D")
T.VEIL=.94     -- (the street under it, a little of the night)

-- ------------------------------------------------------------------ pure
function T.measures(x:number,y:number):(any,number)
	if y<560 and x>y then return T.PHONE,math.clamp(y/T.PHONE.h,T.PHONE.least,T.PHONE.most) end
	return T.WIDE,math.clamp(math.min(y/T.WIDE.h,x/T.WIDE.w),T.WIDE.least,T.WIDE.most)
end
-- How many letters of what is said are written `t` seconds after the first: of the line, then of what it comes to.
function T.written(t:number,line:number,sub:number):(number,number,boolean)
	local n=math.max(0,math.floor(t/T.LETTER))
	return math.min(n,line),math.clamp(n-line,0,sub),n>=line+sub
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- The key that goes on, as it is written on what is in his hand; none under a finger.
function T.key():string?
	local hand=require(script.Parent.Say).hand()
	if hand=="touch" then return nil end
	if hand=="pad" then local P=require(game:GetService("ReplicatedStorage").NinjaDuel.Controls);return P.padText(P.PadLabel.Jump) end
	return "E"
end

-- ------------------------------------------------------------------ on, off
function T.on():boolean return T.pages~=nil and T.leaving==nil end
function T.play(pages:{any},done:((boolean)->())?):boolean
	if not K.enabled() or #pages==0 then return false end
	if T.pages then T.take() end
	if not T.wake() then return false end
	T.pages,T.done=pages,done
	T.at=0;T.t0=os.clock();T.leaving=nil;T.laid=nil;T.down=nil;K.turned(T,true)
	T.still=K.reduced()
	local Lens=require(script.Parent.TalkLens)
	local seen=false
	for _,p in pages do if p.model then seen=true end end
	local first=pages[1]
	local ok,there=pcall(function() return seen and (if first.here then T.near(Lens,first.model) else Lens.begin()) end)
	if not ok then warn("[TalkInk] "..tostring(there)) end
	T.lens=if ok and there then Lens else nil
	T.gui.Enabled=true;T.ground.Visible=true
	pcall(function() local G=game:GetService("GuiService");T.kept=G.SelectedObject;G.SelectedObject=nil end)
	K.sound("paper")
	T.turn()
	T.step()
	return true
end
-- The next one says what he has to say.
function T.turn()
	T.at+=1
	local p=T.pages[T.at]
	if not p then T.over(false) return end
	T.from=os.clock()+(if T.at==1 and T.lens and not T.still then T.FIRST elseif T.at==1 then T.TIME.come*.6 else 0)
	T.whole=T.still
	T.line.Text,T.sub.Text=p.line or "",p.sub or ""
	T.count={utf8.len(T.line.Text) or 0,utf8.len(T.sub.Text) or 0}
	if T.name.Text~=(p.who or "") then T.name.Text=p.who or "";T.named=os.clock() end
	T.band.Visible=T.name.Text~=""
	T.laid=nil
	if T.at>1 then K.sound("brush") end
	if T.lens then local ok,err=pcall(function() if p.here then T.near(T.lens,p.model) else T.lens.speak(p.model,p.moves) end end);if not ok then warn("[TalkInk] "..tostring(err)) end end
end
-- Before someone who is there, at the place the mock-up has him.
function T.near(Lens,model):boolean
	local view=T.gui.AbsoluteSize
	return Lens.near(model,Lens.place(if K.isPhone(view) then Lens.PHONE else Lens.DESK,view.X/math.max(view.Y,1)))
end
function T.press()
	if not T.on() then return end
	if not T.whole then T.whole=true else T.turn() end
end
function T.pass() if T.on() then T.over(true) end end
function T.over(passed:boolean)
	if not T.on() then return end
	T.leaving=os.clock();T.down=nil;K.turned(T,false)
	if T.lens then pcall(T.lens.finish) end
	pcall(function() game:GetService("GuiService").SelectedObject=T.kept end);T.kept=nil
	local done=T.done
	T.done=nil
	if done then done(passed) end
end
function T.close() T.done=nil;if T.on() then T.over(true) end end
function T.take()
	T.pages,T.done,T.leaving=nil,nil,nil
	T.gui.Enabled=false;T.ground.Visible=false
end

-- ------------------------------------------------------------------ making
function T.wake():boolean
	if T.gui then return true end
	local player=Players.LocalPlayer
	local home=player and player:FindFirstChildOfClass("PlayerGui")
	if not home then return false end
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelTalk";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=92;gui.Enabled=false
	gui.Parent=home
	T.gui=gui
	-- (the night over the street goes to the edges of the glass; the strip stays clear of a notch)
	T.ground=K.make("Frame",require(script.Parent.Glass).sheet(gui,"NinjaDuelTalkGlass",-1) or gui,{Name="TalkGround",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false})
	T.wall=K.make("TextButton",gui,{Name="Wall",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,Modal=true,Size=UDim2.fromScale(1,1),ZIndex=1})
	T.wall.Activated:Connect(function() T.press() end)
	local Pan=require(script.Parent.InkPan)
	local strip=K.make("Frame",gui,{Name="Strip",BackgroundTransparency=1,Rotation=T.LEAN,ZIndex=2})
	T.strip=strip
	T.shade=Pan.new(strip,T.SHADOW,1,true);T.linen=Pan.new(strip,T.LINEN,2,true)
	T.band=K.make("Frame",gui,{Name="Who",BackgroundTransparency=1,Rotation=T.NAME_LEAN,Size=UDim2.fromOffset(0,0),ZIndex=3})
	T.stroke=I.draw(T.band,"stroke",C.night,{Name="Stroke",ZIndex=1})
	T.name=F.words(T.band,24,"strong",C.ivory,{Name="Name",ZIndex=2})
	T.line=F.words(gui,28,"strong",C.ink,{Name="Line",TextYAlignment=Enum.TextYAlignment.Top,ZIndex=4});T.sub=F.words(gui,23,"body",T.SOFT,{Name="Sub",TextYAlignment=Enum.TextYAlignment.Top,ZIndex=4})
	T.more=I.shape(gui,"trait",C.red,{Name="More",AnchorPoint=Vector2.new(.5,.5),Rotation=T.MORE_LEAN,ZIndex=4})
	T.next=F.key(gui,C.ink,T.LINEN)
	T.passWords=F.words(gui,18,"half",C.ivory,{Name="Pass",ZIndex=4});T.passHalo=F.halo(T.passWords,2.5)
	T.bar=require(script.Parent.InkBar).new(gui,C.ivory,C.night,4)
	T.passButton=K.make("TextButton",gui,{Name="PassAll",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=6})
	T.passButton.Activated:Connect(function() T.pass() end)
	local goes={E=true,Space=true,Return=true,KeypadEnter=true,ButtonA=true}
	UIS.InputBegan:Connect(function(input)
		if not T.on() or not K.free(T) then return end
		-- (he is writing in the chat)
		local writes=false;pcall(function() writes=UIS:GetFocusedTextBox()~=nil end)
		if writes then return end
		local kc=input.KeyCode
		if goes[kc.Name] then T.press();if T.on() then T.down={key=kc,at=os.clock()} end
		elseif kc==Enum.KeyCode.Backspace or kc==Enum.KeyCode.ButtonB then T.pass() end
	end)
	UIS.InputEnded:Connect(function(input) if T.down and T.down.key==input.KeyCode then T.down=nil end end)
	RunService.RenderStepped:Connect(function() if T.pages then local ok,err=pcall(T.step);if not ok and not T.told then T.told=true;warn("[TalkInk] "..tostring(err)) end end end)
	return true
end

-- ------------------------------------------------------------------ places
function T.lay(view)
	local M,u=T.measures(view.X,view.Y);T.M,T.u=M,u
	local W,H=view.X,view.Y
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,x,baseline,z)
		t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM)
	end
	-- (too long for its strip: a little smaller, else on two rows; how many it takes)
	local function say(t,x,baseline,z,room):number
		t.TextWrapped=false;t.AutomaticSize=Enum.AutomaticSize.X
		put(t,x,baseline,z)
		local wide=t.TextBounds.X
		if wide<=room then return 1 end
		local least=math.max(K.LEAST.read,z*.84)
		put(t,x,baseline,math.max(least,z*room/wide))
		if t.TextBounds.X<=room+1 then return 1 end
		t.AutomaticSize=Enum.AutomaticSize.None;t.TextWrapped=true;t.Size=UDim2.fromOffset(room,least*2)
		return 2
	end
	local s=M.strip
	T.home={px(s.left),H-px(s.up),W-px(s.left+s.right),px(s.h)}
	T.strip.Size=UDim2.fromOffset(T.home[3],T.home[4])
	T.shade:lay(px(T.SHADE[1]),px(T.SHADE[2]),T.home[3],T.home[4],px(M.torn));T.linen:lay(0,0,T.home[3],T.home[4],px(M.torn))
	local n=M.name
	T.bandHome={px(n[1]),H-px(n[2])}
	put(T.name,0,px(n[7]),size(n[8]))
	-- (a longer name, a longer stroke)
	T.stroke.Position=UDim2.fromOffset(px(n[3]),px(n[4]));T.stroke.Size=UDim2.fromOffset(math.max(px(n[5]),T.name.TextBounds.X-px(n[3])+px(n[6]*.9)),px(n[6]))
	local room=W-px(M.line[1]+M.room)
	local rows=say(T.line,px(M.line[1]),H-px(M.line[2]),size(M.line[3]),room)
	say(T.sub,px(M.sub[1]),H-px(M.sub[2])+(rows-1)*T.line.TextSize,size(M.sub[3]),room)
	local m=M.more
	T.moreHome={W-px(m[1]-m[3]/2),H-px(m[2]-m[4]/2)};T.more.Size=UDim2.fromOffset(px(m[5]),px(m[6]))
	T.lined={T.line.Position,T.sub.Position}
	local key=if M.key then T.key() else nil
	T.next.cap.Visible=key~=nil
	if key then
		T.next.z=math.max(px(M.key[3]),K.LEAST.sign);T.next.corner.CornerRadius=UDim.new(0,px(4));F.write(T.next,key)
		T.nextHome={W-px(M.key[1])-(T.next.cap.Size.X.Offset-px(M.key[3])),H-px(M.key[2])}
	end
	-- « Hold E to pass », under the strip; under a finger « Pass », at the top right (a phone's strip has nothing under it)
	local hold=T.key()
	local top=hold==nil or M==T.PHONE
	T.passWords.Text=if hold then "Hold "..hold.." to pass" else "Pass"
	T.passWords.TextXAlignment=if top then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left;T.passWords.AnchorPoint=Vector2.new(if top then 1 else 0,0)
	local p=if top then T.PHONE.pass else T.WIDE.pass
	local z=size(if M==T.PHONE then T.PHONE.pass[3] else T.WIDE.pass[3])
	put(T.passWords,if top then W-px(p[1]) else px(p[1]),if top then px(p[2]) else H-px(p[2]),z)
	local wide=T.passWords.TextBounds.X
	local x,y=if top then W-px(p[1])-wide else px(p[1]),T.passWords.Position.Y.Offset
	local w,h=math.max(wide+px(20),K.LEAST.touch),math.max(z+px(20),K.LEAST.touch)
	T.passButton.Size=UDim2.fromOffset(w,h);T.passButton.Position=UDim2.fromOffset(math.min(x+wide/2-w/2,W-w),math.max(0,y+z/2-h/2))
	T.bar:lay(x,y+z+px(2),wide,math.max(px(5),3))
	T.laid=T.seal(view)
end
function T.seal(view):string return table.concat({view.X,view.Y,T.at,T.name.TextBounds.X,T.line.TextBounds.X,T.sub.TextBounds.X,T.passWords.TextBounds.X,T.key() or "-"},"|") end

-- ------------------------------------------------------------------ what moves
function T.step()
	local now=os.clock()
	local view=T.gui.AbsoluteSize
	if view.X<2 then return end
	if T.laid~=T.seal(view) then T.lay(view);if T.laid~=T.seal(view) then T.lay(view) end end
	local gone=if T.leaving then math.clamp((now-T.leaving)/T.TIME.go,0,1) else 0
	if gone>=1 then T.take() return end
	local after=if T.lens and not T.still then T.TIME.after else 0
	local come=if T.still then 1 else ease(now-T.t0,after,T.TIME.come)
	local v=math.min(come,1-gone)
	T.ground.BackgroundTransparency=1-(1-T.VEIL)*v
	-- the strip comes up from the foot of the screen
	local rise=(1-v)*34*T.u
	T.strip.Position=UDim2.fromOffset(T.home[1],T.home[2]+rise)
	T.shade:see(v);T.linen:see(v)
	local tag=if T.still then 1 else ease(now-(T.named or 0),if T.named and T.named-T.t0<.05 then after+.08 else 0,.22)
	local n=math.min(v,tag)
	T.band.Position=UDim2.fromOffset(T.bandHome[1]-(1-tag)*18*T.u,T.bandHome[2]+rise)
	T.stroke.ImageTransparency=1-.97*n;T.name.TextTransparency=1-n
	-- what he says, a letter at a time
	local a,b,all=T.written(now-T.from,T.count[1],T.count[2])
	if T.whole then a,b,all=T.count[1],T.count[2],true elseif all then T.whole=true end
	T.line.MaxVisibleGraphemes=if all then -1 else a;T.sub.MaxVisibleGraphemes=if all then -1 else b
	T.line.TextTransparency=1-v;T.sub.TextTransparency=1-v
	T.line.Position=T.lined[1]+UDim2.fromOffset(0,rise);T.sub.Position=T.lined[2]+UDim2.fromOffset(0,rise)
	-- the red: he has finished, it goes on
	if all then T.ended=T.ended or now else T.ended=nil end
	local m=if T.ended then math.min(v,if T.still then 1 else ease(now-T.ended,0,.18)) else 0
	local nod=if T.ended and not T.still then math.sin((now-T.ended)*3.4)*2.2*T.u else 0
	T.more.ImageTransparency=1-m;T.more.Position=UDim2.fromOffset(T.moreHome[1]+nod,T.moreHome[2]+rise)
	if T.next.cap.Visible then
		local k=v*(if T.ended then 1 else .45)
		T.next.cap.Position=UDim2.fromOffset(T.nextHome[1],T.nextHome[2]+rise);T.next.cap.BackgroundTransparency=1-k;T.next.text.TextTransparency=1-k
	end
	-- held: how far from passing all of it
	local held=if T.down then math.clamp((now-T.down.at)/T.HOLD,0,1) else 0
	T.passWords.TextTransparency=1-v;T.passHalo.Transparency=1-v
	T.bar:set(held);T.bar:see(if held>.2 then v else 0);T.bar:show(held>.2)
	if held>=1 then T.pass() end
end
return T
