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
-- the pop when it comes (s), from this scale
SayBubble.POP=.18
SayBubble.FROM=.55

function SayBubble.make(kit,head,line,opts)
	opts=opts or {}
	local M=kit.MANGA
	local bill=Instance.new("BillboardGui");bill.Name=opts.name or "Say"
	bill.Size=UDim2.fromScale(SayBubble.SIZE.X,SayBubble.SIZE.Y);bill.StudsOffset=Vector3.new(0,opts.over or SayBubble.OVER,0)
	bill.LightInfluence=0;bill.MaxDistance=opts.reach or SayBubble.REACH;bill:SetAttribute("Line",line)
	bill.Parent=head
	local page=kit.frame(bill,UDim2.fromScale(0,0),UDim2.fromScale(1,.8),M.paper,0)
	kit.corner(page,12)
	kit.create("UIStroke",page,{Color=M.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local tail=kit.frame(bill,UDim2.fromScale(.5,.8),UDim2.fromScale(.07,.22),M.paper,0)
	tail.AnchorPoint=Vector2.new(.5,.5);tail.Rotation=45
	kit.create("UIStroke",tail,{Color=M.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local words=kit.text(page,line,UDim2.fromScale(.05,.08),UDim2.fromScale(.9,.84),20,M.ink,kit.VOICE_FONT or kit.BODY_FONT,Enum.TextXAlignment.Center)
	words.TextScaled=true;words.ZIndex=3;page.ZIndex=2;tail.ZIndex=1
	kit.create("UITextSizeConstraint",words,{MaxTextSize=22,MinTextSize=8})
	if opts.pop then
		-- (a world bubble scales by its Size: the pop grows it from FROM to whole)
		local whole=bill.Size
		bill.Size=UDim2.fromScale(whole.X.Scale*SayBubble.FROM,whole.Y.Scale*SayBubble.FROM)
		pcall(function()
			game:GetService("TweenService"):Create(bill,TweenInfo.new(SayBubble.POP,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=whole}):Play()
		end)
	end
	return bill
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
