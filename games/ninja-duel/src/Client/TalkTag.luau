-- (DESIGN 26/12, V6) Someone he can speak to, something he can open: the engine's grey box gives way
-- to his name over him, and under it a stroke of night ink with the key and the word (a phone: the
-- stroke is the button). It is laid when he comes near, wiped when he goes; held, it fills in red: the
-- red says what his hand is doing, nothing else.
-- Every ProximityPrompt of the village goes through it (Client/HubClient starts it when
-- PageKit.enabled()); what it does is the prompt's own. Presentation only.
--   Tag.start()   Tag.stop()
local PPS=game:GetService("ProximityPromptService")
local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local Menu=require(script.Parent.PageMenu)
local C=I.C
local T={live={}}
T.TIME={come=.20,go=.14}
T.OVER=3.1 -- over what it speaks of (studs)
-- (pure) The key as he reads it: a letter, or the pad's own face.
function T.key(kind:string,keyboard:string,pad:string):string?
	if kind=="Touch" then return nil end
	if kind=="Gamepad" then
		local face={ButtonX="X",ButtonY="Y",ButtonA="A",ButtonB="B"}
		return face[pad] or pad
	end
	return keyboard
end
local function build(prompt,kind)
	local at=prompt.Parent
	if at and at:IsA("Attachment") then at=at elseif not (at and at:IsA("BasePart")) then return nil end
	local gui=game:GetService("Players").LocalPlayer.PlayerGui
	local cam=workspace.CurrentCamera
	local k=math.clamp(math.min(cam.ViewportSize.X/1600,cam.ViewportSize.Y/900),.62,1.3)
	if kind=="Touch" then k=math.max(k,.92) end -- (its line is a thumb high: PageKit.LEAST)
	local function px(n) return math.floor(n*k+.5) end
	local bill=K.make("BillboardGui",gui,{Name="TalkTag",Adornee=at,AlwaysOnTop=true,LightInfluence=0,Size=UDim2.fromOffset(px(420),px(120)),StudsOffsetWorldSpace=Vector3.new(0,if at:IsA("BasePart") and at.Name=="HumanoidRootPart" then T.OVER+1.7 else T.OVER,0),ClipsDescendants=false,Active=true,ResetOnSpawn=false})
	pcall(function() bill:SetAttribute("OwnColors",true) end)
	local t={bill=bill,prompt=prompt,s={x=0,v=0},hold={x=0,v=0},on=true,px=px}
	-- his name, its night behind it
	local who=prompt.ObjectText or ""
	if who~="" then
		local wash=I.draw(bill,"stroke",C.night,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,px(30)),ImageTransparency=.05,ZIndex=1})
		local word=I.text(bill,Menu.words(who),px(25),"strong",C.ivory,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.new(.5,0,0,px(29)),ZIndex=2})
		local wide=word.TextBounds.X
		if wide>px(330) then word.TextSize=math.floor(px(25)*px(330)/wide);wide=word.TextBounds.X end
		wash.Size=UDim2.fromOffset(wide+px(104),px(56))
		t.word,t.wash=word,wash
	end
	-- what a press does
	local say=Menu.words(if (prompt.ActionText or "")~="" then prompt.ActionText else "Look")
	local key=T.key(kind,if prompt.KeyboardKeyCode==Enum.KeyCode.Unknown then "" else UIS:GetStringForKeyCode(prompt.KeyboardKeyCode),prompt.GamepadKeyCode.Name)
	if key=="" then key=prompt.KeyboardKeyCode.Name end
	local line=K.make("TextButton",bill,{Name="Say",AutoButtonColor=false,Text="",BackgroundTransparency=1,AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,px(58)),ZIndex=3})
	local text=I.text(line,say,px(21),"half",C.ivory,{ZIndex=5})
	local w=text.TextBounds.X+(if key then px(38) else 0)+px(92)
	line.Size=UDim2.fromOffset(w,px(48))
	local stroke=I.draw(line,"stroke",C.night,{Size=UDim2.fromScale(1,1),ZIndex=3})
	t.fill=I.draw(line,"stroke",C.red,{Size=UDim2.fromScale(1,1),ZIndex=4,Visible=false})
	t.fillClip=K.make("UIGradient",t.fill,{Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.499,0),NumberSequenceKeypoint.new(.501,1),NumberSequenceKeypoint.new(1,1)}),Offset=Vector2.new(-.5,0)})
	local x=if key then px(34) else px(44)
	if key then
		local cap=K.make("TextLabel",line,{Name="Key",BackgroundColor3=C.ivory,BorderSizePixel=0,Text=key,TextColor3=C.ink,FontFace=I.FONT.strong,TextSize=px(15),AnchorPoint=Vector2.new(0,.5),Position=UDim2.new(0,x,.48,0),Size=UDim2.fromOffset(math.max(px(26),px(11)*#key+px(8)),px(26)),ZIndex=5})
		K.corner(cap,px(4));x+=cap.Size.X.Offset+px(10);t.cap=cap
	end
	text.AnchorPoint=Vector2.new(0,.5);text.Position=UDim2.new(0,x,.48,0)
	t.line,t.stroke,t.text=line,stroke,text
	-- (Client/InkSkin repaints what carries no mark)
	for _,d in bill:GetDescendants() do if d:IsA("GuiObject") then d:SetAttribute("OwnColors",true) end end
	t.wide=w
	line.InputBegan:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then prompt:InputHoldBegin() end end)
	line.InputEnded:Connect(function(io) if io.UserInputType==Enum.UserInputType.Touch or io.UserInputType==Enum.UserInputType.MouseButton1 then prompt:InputHoldEnd() end end)
	t.conns={prompt.PromptButtonHoldBegan:Connect(function() if prompt.HoldDuration>0 then t.held=os.clock() end end),prompt.PromptButtonHoldEnded:Connect(function() t.held=nil end),
		prompt.Triggered:Connect(function() t.on=false end)}
	return t
end
-- Whether his name is already said here: the street's own sign (Client/HubClient) gives way to it.
function T.speaks(at):boolean
	for prompt,t in T.live do if t.on and at and prompt.Parent and (prompt.Parent==at or prompt.Parent.Parent==at.Parent) then return true end end
	return false
end
function T.draw(t)
	local u=t.s.x
	local px=t.px
	local a=1-math.clamp(u*1.5-.2,0,1)
	if t.word then
		t.word.TextTransparency=a
		t.wash.ImageTransparency=1-.95*math.clamp(u*1.6,0,1)
	end
	t.stroke.Size=UDim2.fromScale(math.clamp(u*1.2,0.02,1),1);t.stroke.ImageTransparency=1-.95*math.clamp(u*3,0,1)
	t.text.TextTransparency=a
	if t.cap then t.cap.TextTransparency=a;t.cap.BackgroundTransparency=a end
	local h=if t.held then math.clamp((os.clock()-t.held)/math.max(t.prompt.HoldDuration,.01),0,1) else 0
	t.fill.Visible=h>0;t.fillClip.Offset=Vector2.new(-.5+h,0)
end
local function step(dt)
	dt=math.min(dt,.05)
	K.still=K.reduced()
	for prompt,t in T.live do
		local busy=K.spring(t.s,if t.on then 1 else 0,if t.on then T.TIME.come else T.TIME.go,dt)
		if busy or t.held or t.new then t.new=nil;pcall(T.draw,t) end
		if not t.on and t.s.x<=.01 then
			for _,c in t.conns do c:Disconnect() end
			t.bill:Destroy()
			if T.live[prompt]==t then T.live[prompt]=nil end
			if T.changed then task.defer(T.changed) end
		end
	end
	K.still=nil
end
-- (seen in Studio: changed as it came up, a prompt was not shown again) each one is ours before he is near
local function ours(d) if d:IsA("ProximityPrompt") then d.Style=Enum.ProximityPromptStyle.Custom end end
function T.start()
	if T.conns then return end
	task.spawn(function() for i,d in workspace:GetDescendants() do ours(d);if i%4000==0 then task.wait() end end end)
	T.conns={
		workspace.DescendantAdded:Connect(ours),
		PPS.PromptShown:Connect(function(prompt,kind)
			local old=T.live[prompt]
			if old then for _,c in old.conns do c:Disconnect() end;old.bill:Destroy() end
			pcall(I.ready)
			local ok,t=pcall(build,prompt,kind.Name)
			if ok and t then t.new=true;T.live[prompt]=t;if T.changed then task.defer(T.changed) end elseif not ok then warn("[TalkTag] ",t) end
		end),
		PPS.PromptHidden:Connect(function(prompt) local t=T.live[prompt];if t then t.on=false;t.held=nil end end),
		RunService.RenderStepped:Connect(step),
	}
end
function T.stop()
	for _,c in T.conns or {} do c:Disconnect() end
	T.conns=nil
	for _,t in T.live do t.bill:Destroy() end
	T.live={}
	for _,d in workspace:GetDescendants() do if d:IsA("ProximityPrompt") then d.Style=Enum.ProximityPromptStyle.Default end end
end
return T
