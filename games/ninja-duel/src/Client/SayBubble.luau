-- (18/12, the CM's pilot « WATCH THE WALL », INBOX-CM-PILOTE-RUELLE P3) A line
-- said in the game's manga bubble over a body: the bubble the inspirations
-- dare the player with in the street (DESIGN 23/11, passe 1, Client/SoloView),
-- sized in studs so it stays over the head at any distance, paper and ink, the
-- voice font, its tail down to the head.
--   SayBubble.make(kit, head, line, opts)  the bubble (SoloView's dare uses it)
--   SayBubble.start(kit)  a fighter's line: the server's `say` beat of a
--     written scene (Server/DevSceneFilm) tags his model NinjaSay and gives it
--     the attributes NinjaSay (the line, nil when said) and NinjaSayAt (the
--     line's number, so the same words said twice pop twice).
local SayBubble={}
SayBubble.TAG="NinjaSay"
SayBubble.ATTRIBUTE="NinjaSay"
SayBubble.SERIAL="NinjaSayAt"
-- studs: 7 wide, 2.1 high, 3.4 over the head; seen within `reach` studs
SayBubble.SIZE=Vector2.new(7,2.1)
SayBubble.OVER=3.4
SayBubble.REACH=70
-- (24/12, Studio: someone waiting between the lens and the walker, two words of his
-- line across the whole screen) nearer to the lens than this (studs), it grows no more
SayBubble.NEAR=13
-- the pop when it comes (s), from this scale
SayBubble.POP=.18
SayBubble.FROM=.55
SayBubble.PER_STUD=84 -- the linen's pixels in a stud (Client/SpokenInk)

-- (23/12, the playtest, F122: a dare said by someone at the screen's edge ran
-- under the round map and the scroll) The HUD's pieces a bubble leaves clear:
-- rectangles in screen pixels, set by the walk (Client/HubClient).
SayBubble.keep={}
-- (pure) How far (px, > 0 to the left) a bubble of `w` by `h` centred on (x, y)
-- steps aside: off the pieces in `keep`, inside a screen `view` wide.
function SayBubble.aside(x,y,w,h,keep,view)
	local left=0
	if x-w/2<8 then left=x-w/2-8 elseif view and x+w/2>view-8 then left=x+w/2-(view-8) end
	for _,r in keep or {} do
		if x-left+w/2>r.x-8 and x-left-w/2<r.x+r.w and y+h/2>r.y and y-h/2<r.y+r.h then left=math.max(left,x+w/2-(r.x-8)) end
	end
	return left
end
local live={}
local stepping=false
local function step()
	local camera=workspace.CurrentCamera
	if not camera then return end
	for bill,b in live do
		if not bill.Parent or not b.head.Parent then live[bill]=nil;continue end
		local size=bill.AbsoluteSize
		if size.X<2 then continue end
		if b.fit then b.fit.Scale=size.X/b.wide end
		local p,on=camera:WorldToViewportPoint(b.head.Position+camera.CFrame.UpVector*b.over)
		local left=if on then SayBubble.aside(p.X,p.Y,size.X,size.Y,SayBubble.keep,camera.ViewportSize.X)/size.X else 0
		if math.abs(left-(b.left or 0))>.01 then
			b.left=left
			bill.SizeOffset=Vector2.new(-left,0)
			-- (its tail stays over his head)
			if b.spoken then b.spoken:point(left*b.wide) else b.tail.Position=UDim2.fromScale(math.clamp(.5+left,.08,.92),b.tail.Position.Y.Scale) end
		end
	end
	if next(live)==nil then stepping=false;pcall(function() game:GetService("RunService"):UnbindFromRenderStep("NinjaSayAside") end) end
end
SayBubble.step=step
local function follow(bill,head,over,tail,spoken,fit,wide)
	live[bill]={head=head,over=over,tail=tail,spoken=spoken,fit=fit,wide=wide}
	if stepping then return end
	stepping=pcall(function() game:GetService("RunService"):BindToRenderStep("NinjaSayAside",Enum.RenderPriority.Last.Value,step) end)
end

function SayBubble.make(kit,head,line,opts)
	opts=opts or {}
	local M=kit.MANGA
	local bill=Instance.new("BillboardGui");bill.Name=opts.name or "Say"
	bill.Size=UDim2.fromScale(SayBubble.SIZE.X,SayBubble.SIZE.Y);bill.StudsOffset=Vector3.new(0,opts.over or SayBubble.OVER,0)
	bill.LightInfluence=0;bill.MaxDistance=opts.reach or SayBubble.REACH;bill:SetAttribute("Line",line)
	pcall(function() bill.DistanceLowerLimit=SayBubble.NEAR end)
	bill.Parent=head
	-- (27/12) on the DESIGN's linen while his pages are on (Client/SpokenInk), PER_STUD of its pixels to a stud
	local inked=false
	pcall(function() inked=require(script.Parent.PageKit).enabled() end)
	if inked then
		local ok,spoken,fit,w=pcall(function()
			local hold=Instance.new("Frame");hold.Name="Hold";hold.BackgroundTransparency=1;hold.Parent=bill
			local fit=Instance.new("UIScale");fit.Parent=hold
			local spoken=require(script.Parent.SpokenInk).new(hold,1)
			local w,h=spoken:say(nil,line)
			hold.Size=UDim2.fromOffset(w,h)
			-- (its foot over his head, the corner under it)
			bill.Size=UDim2.fromScale(w/SayBubble.PER_STUD,(h+20)/SayBubble.PER_STUD)
			return spoken,fit,w
		end)
		if ok then
			pcall(follow,bill,head,opts.over or SayBubble.OVER,nil,spoken,fit,w)
			if opts.pop then SayBubble.grow(bill) end
			return bill
		end
		bill:ClearAllChildren();bill.Size=UDim2.fromScale(SayBubble.SIZE.X,SayBubble.SIZE.Y)
	end
	local page=kit.frame(bill,UDim2.fromScale(0,0),UDim2.fromScale(1,.8),M.paper,0)
	kit.corner(page,12)
	kit.create("UIStroke",page,{Color=M.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local tail=kit.frame(bill,UDim2.fromScale(.5,.8),UDim2.fromScale(.07,.22),M.paper,0)
	tail.AnchorPoint=Vector2.new(.5,.5);tail.Rotation=45
	kit.create("UIStroke",tail,{Color=M.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local words=kit.text(page,line,UDim2.fromScale(.05,.08),UDim2.fromScale(.9,.84),20,M.ink,kit.VOICE_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	words.TextScaled=true;words.ZIndex=3;page.ZIndex=2;tail.ZIndex=1
	kit.create("UITextSizeConstraint",words,{MaxTextSize=22,MinTextSize=8})
	pcall(follow,bill,head,opts.over or SayBubble.OVER,tail)
	if opts.pop then SayBubble.grow(bill) end
	return bill
end
-- (a world bubble scales by its Size: the pop grows it from FROM to whole)
function SayBubble.grow(bill)
	local whole=bill.Size
	bill.Size=UDim2.fromScale(whole.X.Scale*SayBubble.FROM,whole.Y.Scale*SayBubble.FROM)
	pcall(function()
		game:GetService("TweenService"):Create(bill,TweenInfo.new(SayBubble.POP,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=whole}):Play()
	end)
end

-- (pure) Whether the bubble shown (`shown`: {line, serial} or nil) is still
-- the line the body says (`line`, `serial`): false to take it down.
function SayBubble.current(shown,line,serial)
	if shown==nil then return false end
	return type(line)=="string" and line~="" and shown.line==line and shown.serial==serial
end

function SayBubble.start(kit)
	if SayBubble.started then return end
	SayBubble.started=true
	local CS=game:GetService("CollectionService")
	local shown={}
	local function drop(model)
		local cur=shown[model]
		if cur then shown[model]=nil;pcall(function() cur.bill:Destroy() end) end
	end
	local function refresh(model)
		local line=model:GetAttribute(SayBubble.ATTRIBUTE)
		local serial=model:GetAttribute(SayBubble.SERIAL)
		local cur=shown[model]
		if cur and (not SayBubble.current(cur,line,serial) or not cur.bill.Parent) then drop(model);cur=nil end
		if cur or type(line)~="string" or line=="" then return end
		local head=model:FindFirstChild("Head") or model.PrimaryPart
		if not head then return end
		shown[model]={bill=SayBubble.make(kit,head,line,{pop=true}),line=line,serial=serial}
	end
	local function watch(model)
		if not model:IsA("Model") then return end
		pcall(refresh,model)
		model:GetAttributeChangedSignal(SayBubble.ATTRIBUTE):Connect(function() pcall(refresh,model) end)
		model:GetAttributeChangedSignal(SayBubble.SERIAL):Connect(function() pcall(refresh,model) end)
	end
	for _,model in CS:GetTagged(SayBubble.TAG) do watch(model) end
	CS:GetInstanceAddedSignal(SayBubble.TAG):Connect(watch)
	CS:GetInstanceRemovedSignal(SayBubble.TAG):Connect(drop)
end

return SayBubble
