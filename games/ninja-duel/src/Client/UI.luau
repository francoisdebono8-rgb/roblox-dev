-- Prodigy Tournament interface: roster/selection, online queue and fighter
-- pick, duel HUD, match intro and result framing. Presentation only; every
-- value comes from the snapshot.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Fighters=require(Shared.Fighters)
-- (Beta 03/11) the select screen offers the beta's fighters only (Shared/BetaRoster).
local Roster=require(Shared.BetaRoster)
local Controls=require(Shared.Controls)
-- (QA 12/11) capitals that keep the long vowels and accents (Shared/Text).
local Text=require(Shared.Text)
-- (DEC-043, CM) a prodigy is shown by the CM's title (Shared/KitTexts); Fighters[id].Name stays the key
local KitTexts=require(Shared.KitTexts)
local Config=require(Shared.Config)
local ChakraMoves=require(Shared.ChakraMoves)
local FirstMinute=require(Shared.FirstMinute)
-- (Beta loop 13/11, DEC-037) the masters' path on the roster: the first kit,
-- the locked ones, the masters who teach (Shared/MastersView).
local MastersView=require(Shared.MastersView)
local Masters=require(Shared.Masters)
local SkillTrees=require(Shared.SkillTrees)
local TreeTiers=require(Shared.TreeTiers)
local Ranked=require(Shared.Ranked)
local Merit=require(Shared.Merit)
-- (B1 lot 3) the effects switch lives in the VFX kit (absent in headless tests)
local okKit,FXKit=pcall(function() return require(script.Parent.VfxKit) end)
local Glass=require(script.Parent.Glass)
if not okKit then FXKit=nil end
local SealJutsu=require(Shared.SealJutsu)
local MoveGraphs=require(Shared.MoveGraphs)
local Protocol=require(Shared.OnlineProtocol)
local UIAssets=require(Shared.UIAssets)
local GuiService=game:GetService("GuiService")
local UIS=game:GetService("UserInputService")
local Tween=game:GetService("TweenService")
local UI={}; UI.__index=UI
UI.COACH_BOTTOM=56    -- (passe commune 4) the coach's caption: low in the middle, the jutsu row is on the right
local palette={
	ink=Color3.fromRGB(16,15,20),panel=Color3.fromRGB(28,26,32),paper=Color3.fromRGB(240,232,212),
	text=Color3.fromRGB(240,236,226),muted=Color3.fromRGB(170,164,150),red=Color3.fromRGB(190,40,36),
	gold=Color3.fromRGB(230,184,86),blue=Color3.fromRGB(82,177,244),crimson=Color3.fromRGB(222,70,80),
	track=Color3.fromRGB(46,42,48),locked=Color3.fromRGB(38,36,42),
}
-- (DA v3, DESIGN, validée par François le 14/11 à 22 h 35) Le registre des
-- polices, toutes natives : Bangers pour les titres (jamais une phrase),
-- Builder Sans pour tout ce qu'on lit pour agir (Gotham, retirée par Roblox,
-- tombait en silence sur Montserrat, 12 % plus large), Comic Neue Angular
-- (Cartoon) pour les voix, Permanent Marker pour 1 à 3 mots d'annotation.
local TITLE_FONT=Enum.Font.Bangers
local BODY_FONT=Enum.Font.BuilderSansBold
local STRONG_FONT=Enum.Font.BuilderSansExtraBold
local VOICE_FONT=Enum.Font.Cartoon
local NOTE_FONT=Enum.Font.PermanentMarker
-- La planche de manga : papier, encre, un seul rouge d'accent.
-- (DA v3, DESIGN 14/11) back: the page behind a full screen; brown and
-- mid: the two muted inks; off: what cannot be pressed yet.
-- (DESIGN 27/11, François: « le blanc comme ça, pas trop lumineux ») the
-- paper is an aged one, not a screen white: paper, page and cream a step down.
local MANGA={paper=Color3.fromRGB(234,225,207),back=Color3.fromRGB(219,207,186),ink=Color3.fromRGB(20,16,17),red=Color3.fromRGB(195,18,29),
	cream=Color3.fromRGB(230,220,200),redSoft=Color3.fromRGB(255,156,138),brown=Color3.fromRGB(94,79,67),mid=Color3.fromRGB(58,47,40),off=Color3.fromRGB(138,124,112)}
-- (HUD v3, DESIGN validated 14/11) the pink trail of the blows just taken,
-- the chakra's blue written on paper, a burnt scroll and its ember.
-- (23/12, seen in Studio) where K.O. is stamped, down the screen: under the bodies, the
-- standing one's face and the fallen one both in sight
UI.KO_AT=.74
UI.KO_PHONE=.78
-- (pure) The size of the quiet line in the HUD's own units, `scale` its scale: 18, and
-- never under 12 px on the glass.
function UI.whisper(scale:number):number return math.max(18,math.ceil(12/math.max(.05,scale))) end
-- (23/12, seen in Studio on a phone: « CLONES 6 » in letters of 5 px) What changes the
-- fight, said under a fighter's bars: between his chakra and the rounds' dots where its
-- 14 units can be read; on a smaller page beside the dots, a line lower while an
-- awakening is said there. (pure) From the face's side: x, y, the letters' size.
function UI.statusAt(scale:number,awake:boolean):(number,number,number)
	if scale*14>=11 then return UI.PORTRAIT+14,84,14 end
	return UI.PORTRAIT+82,if awake then 130 else 102,math.ceil(12/math.max(.05,scale))
end
UI.TRAIL=Color3.fromRGB(255,156,138)
UI.CHAKRA_INK=Color3.fromRGB(16,70,160)
UI.CHAR=Color3.fromRGB(43,29,22)
UI.EMBER=Color3.fromRGB(255,138,40)
UI.OFF=Color3.fromRGB(138,124,112)
-- (DESIGN 15/11, Mix-Duel) the scrolls of the jutsu: size, step on the rope,
-- the ultimate's, the margin from the screen's corner.
UI.TAG={w=84,h=150,step=96,ultW=108,ultH=176,margin=28}
-- The roster's row under the stage (px in its 1600): the tournament, the AI's
-- level, the players online, the kit's tree (or its price), 20 between them.
UI.ROW={cup=60,level=425,players=790,tree=1155,w=345,last=385}
-- Where the i-th of n jutsu scrolls hangs (the row ends at the right edge,
-- tops on the rope).
function UI.tagPos(i:number,n:number):UDim2
	local T=UI.TAG
	return UDim2.new(1,-T.margin-(n-i+1)*T.step+(T.step-T.w),1,-(T.margin+T.ultH))
end
local function create(class,parent,props)
	local x=Instance.new(class)
	for k,v in props do x[k]=v end
	x.Parent=parent; return x
end
-- (25/12) A padlock, drawn: its shackle, its body, its keyhole (28 x 34 px).
function UI.padlock(parent,at:UDim2,color:Color3,hole:Color3,z:number)
	local lock=create("Frame",parent,{Name="Padlock",AnchorPoint=Vector2.new(.5,.5),Position=at,Size=UDim2.fromOffset(30,36),BackgroundTransparency=1,Visible=false,ZIndex=z})
	local bow=create("Frame",lock,{AnchorPoint=Vector2.new(.5,0),Position=UDim2.new(.5,0,0,3),Size=UDim2.fromOffset(16,22),BackgroundTransparency=1,ZIndex=z})
	create("UICorner",bow,{CornerRadius=UDim.new(0,8)})
	create("UIStroke",bow,{Color=color,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local body=create("Frame",lock,{AnchorPoint=Vector2.new(.5,1),Position=UDim2.new(.5,0,1,0),Size=UDim2.fromOffset(28,20),BackgroundColor3=color,BorderSizePixel=0,ZIndex=z})
	create("UICorner",body,{CornerRadius=UDim.new(0,4)})
	create("Frame",body,{AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=UDim2.fromOffset(4,8),BackgroundColor3=hole,BorderSizePixel=0,ZIndex=z+1})
	return lock
end
-- (pure) A jutsu of the second page on its card: what comes after its school's name.
function UI.pageName(name:string):string
	local after=string.match(name,":%s*(.+)$")
	return Text.upper(after or name)
end
-- His mastery of the kit he plays (Server/Hub writes it on him), or nil.
function UI.mastery()
	local ok,mine=pcall(function() return game:GetService("Players").LocalPlayer:GetAttribute("NinjaMastery") end)
	return if ok then mine else nil
end
-- (pure) What a jutsu not learned yet asks of him: the level that opens it on
-- his kit's tree, or that he can learn it there now.
function UI.lockWord(fighterId,id,mastery):string
	local tree=SkillTrees[fighterId or ""]
	for _,node in tree and tree.Nodes or {} do
		for _,w in node.Without or {} do
			if w[1]=="tech."..tostring(id)..".Locked" then
				local need=TreeTiers.Need[node.Tier] or 0
				return if (tonumber(mastery) or 0)>=need then "ON YOUR TREE" else "LEVEL "..Masters.levelFor(need)
			end
		end
	end
	return "ON YOUR TREE"
end
local function frame(parent,position,size,color,transparency)
	return create("Frame",parent,{Position=position,Size=size,BackgroundColor3=color or palette.panel,BorderSizePixel=0,BackgroundTransparency=transparency or 0})
end
local function text(parent,value,position,size,fontSize,color,font,align)
	return create("TextLabel",parent,{Text=value,Position=position,Size=size,TextSize=fontSize or 16,Font=font or BODY_FONT,
		TextColor3=color or palette.text,BackgroundTransparency=1,TextXAlignment=align or Enum.TextXAlignment.Left,TextWrapped=true})
end
local function corner(parent,radius) return create("UICorner",parent,{CornerRadius=UDim.new(0,radius or 6)}) end
-- (DESIGN 27/11, François: « sur les interfaces un travail d'ombre doit être
-- fait ») A soft ink shadow under a box: three layers behind it, each a
-- little larger, lower and lighter, so the box sits on the image instead of
-- being pasted on it. Siblings of the box (a child would draw over it), they
-- follow its place, size, turn, scale and visibility. Returns the layers.
UI.SHADOW={dy=3,step=3,alpha={.78,.86,.92}}
local function shadow(gui,depth)
	if not gui or not gui.Parent then return {} end
	depth=depth or 1
	local S=UI.SHADOW
	local layers={}
	local round=gui:FindFirstChildOfClass("UICorner")
	local scaleOf=gui:FindFirstChildOfClass("UIScale")
	for i,a in S.alpha do
		local grow=(i-1)*S.step*depth
		local l=Instance.new("Frame")
		l.Name="Shadow";l.BorderSizePixel=0;l.BackgroundColor3=Color3.fromRGB(10,8,9);l.BackgroundTransparency=a
		l.Active=false
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,(round and round.CornerRadius.Offset or 4)+grow);c.Parent=l
		local sc=if scaleOf then Instance.new("UIScale") else nil
		if sc then sc.Parent=l end
		table.insert(layers,{f=l,grow=grow,scale=sc})
		l.Parent=gui.Parent
	end
	local function sync()
		for i,L in layers do
			local l=L.f
			local s=scaleOf and scaleOf.Scale or 1
			-- (23/12, seen in the game: a grey square behind the round map) no
			-- shadow under a box that is not drawn
			l.AnchorPoint=gui.AnchorPoint;l.Rotation=gui.Rotation;l.Visible=gui.Visible and (gui.BackgroundTransparency or 0)<.95
			l.ZIndex=math.max((gui.ZIndex or 1)-1,0)
			local dy=(S.dy+i*S.dy*.6)*depth
			l.Size=gui.Size+UDim2.fromOffset(L.grow*2/s,L.grow*2/s)
			l.Position=gui.Position+UDim2.fromOffset(-L.grow+dy*.35,-L.grow+dy)
			if L.scale then L.scale.Scale=s end
		end
	end
	sync()
	pcall(function()
		for _,prop in {"Position","Size","Visible","Rotation","AnchorPoint","ZIndex","BackgroundTransparency"} do gui:GetPropertyChangedSignal(prop):Connect(sync) end
		if scaleOf then scaleOf:GetPropertyChangedSignal("Scale"):Connect(sync) end
		gui.Destroying:Connect(function() for _,L in layers do L.f:Destroy() end end)
	end)
	return layers
end
local function stroke(parent,color,thickness) return create("UIStroke",parent,{Color=color or palette.ink,Thickness=thickness or 2}) end
-- (DESIGN 15/11) An image of the manga page (Shared/UIAssets) laid over a
-- frame, sliced when it is a frame; nil while it is not imported, the frame
-- under it is then the fallback.
local function picture(parent,name,props)
	local id=UIAssets.id(name)
	if not id then return nil end
	local img=Instance.new("ImageLabel")
	img.Name=name;img.BackgroundTransparency=1;img.BorderSizePixel=0;img.Image=id;img.Size=UDim2.fromScale(1,1)
	local slice=UIAssets.Slice[name]
	if slice then img.ScaleType=Enum.ScaleType.Slice;img.SliceCenter=slice end
	for k,v in props or {} do (img::any)[k]=v end
	img.Parent=parent
	return img
end
-- (User 03/11: "every banner and end screen needs one common identity".) The
-- house card: deep ink, rounded, a thin vermilion border and a vermilion
-- brush line along its top; the controls sheet, the result, the queue and
-- the tutorial panel are all this card.
-- (15/11, François: « c'était toujours les cadres IA »; DA v3, DESIGN,
-- validated 14/11) The house card is now a case of the manga page: solid
-- ink, square corners, a paper rim like the white between two panels, and a
-- short red brush stroke over its title instead of a glowing frame.
local CARD=MANGA.ink
local function inkCard(card,radius)
	card.BackgroundColor3=CARD;card.BackgroundTransparency=0
	create("UICorner",card,{CornerRadius=UDim.new(0,math.min(radius or 4,4))})
	-- (23/12, drawn beside the others, tools/ui: a thick cream frame, the manga's, on the
	-- last seven cards the ink skin does not reach) the ink's faint line (Client/InkSkin)
	create("UIStroke",card,{Color=MANGA.paper,Thickness=2,Transparency=.72,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local line=create("Frame",card,{Position=UDim2.fromOffset(18,-4),Size=UDim2.new(.32,0,0,8),BackgroundColor3=MANGA.red,BorderSizePixel=0,Rotation=-1})
	create("UICorner",line,{CornerRadius=UDim.new(0,4)})
	return card
end
local function inkTitle(label)
	create("UIStroke",label,{Color=palette.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	return label
end
local function button(parent,value,position,size,callback,color)
	local b=create("TextButton",parent,{Text=value,Position=position,Size=size,TextSize=24,Font=TITLE_FONT,TextColor3=palette.text,
		BackgroundColor3=color or palette.panel,BorderSizePixel=0,AutoButtonColor=true})
	corner(b,6)
	-- (UI pass 02/11) A dark button on the dark menu read as disabled
	-- (TRAINING, ONLINE DUEL, HOST): a light edge says it can be pressed.
	if not color then create("UIStroke",b,{Color=palette.muted,Transparency=.55,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}) end
	b.Activated:Connect(callback); return b
end
-- (14/11, a reader's report on PR #84) An overlay card always fits the
-- window: in a narrow or portrait window (390 x 844) the old floor of the
-- scale (0.4, 0.5) made the card wider than the screen and pushed its CLOSE
-- off the right edge, so the panel could not be closed without a keyboard.
-- The scale now follows the window down; when the card gets small (under
-- SMALL), a large close mark anchored in the window's corner closes it.
local SMALL=.6
local function fitScale(viewport,w,h,max)
	return math.max(.05,math.min(max or 1.2,viewport.X/w,viewport.Y/h))
end
local function cornerClose(root,onClose)
	-- under Roblox's top bar (58 px), in the window's top-right corner
	-- (14/11, Studio: the title font has no "✕": an empty box)
	local b=button(root,"X",UDim2.new(1,-84,0,70),UDim2.fromOffset(66,66),onClose,palette.red)
	b.TextSize=34;b.ZIndex=(root.ZIndex or 1)+20;b.Visible=false
	return b
end
-- (Lobby, 04/11) the same look for the players-online panel (Client/LobbyPanel).
-- (DESIGN 20/11, step 1) A rank's emblem: the image (Shared/UIAssets rank_*)
-- or, while it is not imported, a plate in the rank's colours with its name.
local function rankBadge(parent,key,size,position)
	local rank=UIAssets.rank(key) or UIAssets.Ranks[1]
	local holder=frame(parent,position or UDim2.new(),UDim2.fromOffset(size,size),rank.fill,1)
	holder.Name="RankBadge"
	local id=UIAssets.id("rank_"..rank.id)
	if id then
		local img=Instance.new("ImageLabel")
		img.BackgroundTransparency=1;img.BorderSizePixel=0;img.Size=UDim2.fromScale(1,1);img.Image=id;img.ZIndex=(holder.ZIndex or 1)+1;img.Parent=holder
	else
		holder.BackgroundTransparency=0;holder.Rotation=0
		corner(holder,math.floor(size*.18))
		create("UIStroke",holder,{Color=MANGA.ink,Thickness=math.max(2,math.floor(size/16)),ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local t=text(holder,rank.name,UDim2.fromScale(.06,0),UDim2.fromScale(.88,1),math.floor(size*.3),rank.ink,STRONG_FONT,Enum.TextXAlignment.Center)
		t.TextScaled=true;t.ZIndex=(holder.ZIndex or 1)+1
	end
	return holder
end
UI.rankBadge=rankBadge
-- (DESIGN 26/11) The street fight's line on the result (pure).
function UI.thugLine(thug)
	local r=thug.ryo or 0
	-- (19/12, Server/Thieves) the one who robbed him, found
	if thug.hunt then
		if thug.won then return string.format("YOUR RYŌ BACK, AND HIS BOUNTY: +%d RYŌ",math.max(0,r)) end
		return "HE GOT AWAY AGAIN, WITH YOUR RYŌ"
	end
	if thug.won then return string.format("YOU TOOK HIS PURSE: +%d RYŌ",math.max(0,r)) end
	return string.format("HE TOOK %d RYŌ OFF YOU",math.abs(math.min(0,r)))
end

-- (DESIGN 21/11) The coach's key for this player: the touch words on a
-- phone, the pad's button, else the keyboard's key (pure).
function UI.coachKey(tut,touch,pad)
	if type(tut)~="table" then return "" end
	if touch then return tut.touch or tut.pad or "" end
	if pad then return Controls.padText(tut.pad or "") end
	return Controls.localize(tut.key or "")
end
-- The coach's keycap width for `key` (pure): a key alone keeps the square
-- cap, a key with words (« Q AS HIS BLOW LANDS ») a wider one.
UI.COACH_CAP={150,230,290}
function UI.coachCapWidth(key)
	local n=utf8.len(tostring(key or "")) or #tostring(key or "")
	if n<=7 then return UI.COACH_CAP[1] elseif n<=13 then return UI.COACH_CAP[2] end
	return UI.COACH_CAP[3]
end
-- Where the lesson's line stands (pure, in the HUD's units): low in the middle, and
-- as far left as the scrolls ask (23/12, the playtest F32: it lay over the
-- ultimate's). On a phone high, under ROUND: the bottom is the thumbs'.
-- `bare`: his first duels, no ultimate's scroll at the head of the rope.
function UI.coachAt(width:number,shown:number,touch:boolean?,bare:boolean?)
	if touch then return {x=width/2,y=142,w=500,top=true} end
	local T=UI.TAG
	local row=if shown>0 then T.margin+shown*T.step+(if bare then 0 else T.ultW)+30 else 0
	return {x=math.min(width/2,width-row-280),y=UI.COACH_BOTTOM,w=560,top=false}
end
function UI:coachPrompt(tut,data)
	local coach=self.coach
	if not coach then return end
	if not tut then coach.Visible=false;self.coachId=nil;return end
	local n=#(data.human and data.human.techniques or {})
	-- (a first duel shows the one scroll the coach asks for, or none)
	local first=data.first~=nil
	if first then n=if data.firstSlot then math.max(0,n-data.firstSlot+1) else 0 end
	local at=UI.coachAt(self.hudWide or 1500,n,data.touch,first)
	coach.AnchorPoint=Vector2.new(.5,if at.top then 0 else 1)
	coach.Position=if at.top then UDim2.fromOffset(at.x,at.y) else UDim2.new(0,at.x,1,-at.y)
	coach.Size=UDim2.fromOffset(at.w,78)
	self.coachStep.TextSize=if at.top then 22 else 18
	local pad=if data.gamepad~=nil then data.gamepad else Controls.isGamepad(UIS:GetLastInputType())
	local fresh=tut.id~=self.coachId
	self.coachId=tut.id
	coach.Visible=true
	self.coachTitle.Text=Text.upper(tut.title or "")
	local key=UI.coachKey(tut,data.touch,pad)
	-- a phone's words are a sentence: no keycap, the sentence under the title
	self.coachCap.Visible=not data.touch
	self.coachKey.Text=Text.upper(key)
	if data.touch then self.coachTitle.Text=Text.upper(tut.title or "").."\n"..key end
	-- (26/11, seen in the forest: « Q AS HIS BLOW LANDS » squeezed in the
	-- keycap) a key with its moment gets a wider cap, the title what is left
	local capW=UI.coachCapWidth(key)
	self.coachCap.Size=UDim2.fromOffset(capW,62)
	self.coachTitle.Position=UDim2.fromOffset(if data.touch then 18 else capW+28,8)
	self.coachTitle.Size=UDim2.new(1,if data.touch then -36 else -(capW+42),1,-16)
	self.coachDone.Visible=tut.done==true
	-- a kit's training: « TRAINING • THE HARD WORKER • 2 / 7 » over it, how to skip under it
	local training=tut.coach~=true and tut.total~=nil
	local who=data.human and data.human.fighterId and KitTexts.name(data.human.fighterId) or ""
	self.coachStep.Text=if training then Text.upper("TRAINING  •  "..who.."  •  "..(tut.index or 1).." / "..tut.total) else ""
	self.coachSkip.Text=if not training then "" elseif data.touch then "" elseif pad then "TOUCHPAD: NEXT STEP  •  HOLD: LEAVE" else "BACKSPACE: NEXT STEP  •  HOLD: LEAVE"
	coach.BackgroundColor3=if tut.done then MANGA.red else MANGA.ink
	if fresh then
		self.coachScale.Scale=.82
		pcall(function() game:GetService("TweenService"):Create(self.coachScale,TweenInfo.new(.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play() end)
	end
end

-- (DESIGN 27/11, passe commune 4) H: the clean screen. Every screen of the
-- game under PlayerGui hides (the HUD, Konoha's bar, the names over the
-- masters), the filming tool's own (F4) stays; H again brings back what was
-- shown. A short « H: SCREEN BACK » shows for two seconds on its own layer.
-- (27/11, DEV: the release place must not name the dev tools, test_build_isolation)
-- A tool's screen that stays says so itself: attribute CleanKeep (F4's panel,
-- the dev panel).
UI.CLEAN_KEEP={NinjaCleanToast=true}
local function keeps(g)
	local ok,v=pcall(function() return g:GetAttribute("CleanKeep") end)
	return ok and v==true
end
function UI.cleanTargets(children,keep)
	keep=keep or UI.CLEAN_KEEP
	local out={}
	for _,g in children do
		if (g.ClassName=="ScreenGui" or g.ClassName=="BillboardGui") and g.Enabled and not keep[g.Name] and not keeps(g) then table.insert(out,g) end
	end
	return out
end
function UI:toggleClean()
	local Players=game:GetService("Players")
	local pg=Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not pg then return end
	if self.cleanHidden then
		for _,g in self.cleanHidden do pcall(function() g.Enabled=true end) end
		self.cleanHidden=nil
	else
		self.cleanHidden=UI.cleanTargets(pg:GetChildren())
		for _,g in self.cleanHidden do g.Enabled=false end
	end
	-- the toast, its own layer (outside the hidden screens)
	local toast=pg:FindFirstChild("NinjaCleanToast")
	if not toast then
		toast=Instance.new("ScreenGui");toast.Name="NinjaCleanToast";toast.ResetOnSpawn=false;toast.DisplayOrder=120;toast.IgnoreGuiInset=true
		local t=Instance.new("TextLabel");t.Name="Line";t.AnchorPoint=Vector2.new(.5,1);t.Position=UDim2.new(.5,0,1,-18);t.Size=UDim2.fromOffset(260,30)
		t.BackgroundColor3=MANGA.ink;t.BackgroundTransparency=.25;t.TextColor3=MANGA.paper;t.Font=Enum.Font.GothamBold;t.TextSize=15;t.Parent=toast
		local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,6);c.Parent=t
		toast.Parent=pg
	end
	local line=toast:FindFirstChild("Line")
	-- (31/12) with the DESIGN's screens: his night, his letters
	local Street=require(script.Parent.StreetInk)
	if line and Street.on() then
		if not line:GetAttribute("Inked") then
			line:SetAttribute("Inked",true)
			local corner=line:FindFirstChildOfClass("UICorner");if corner then corner:Destroy() end
			Street.night(line,46).ZIndex=0;Street.word(line,{17,"half",require(script.Parent.Ink).C.ivory,false})
		end
		line.Text=if self.cleanHidden then "Nothing on the screen. H brings it back" else "Everything is back"
	elseif line then line.Text=if self.cleanHidden then "CLEAN SCREEN  •  H: SCREEN BACK" else "SCREEN BACK" end
	toast.Enabled=true
	local stamp=os.clock();self.cleanStamp=stamp
	task.delay(2,function() if self.cleanStamp==stamp and toast.Parent then toast.Enabled=false end end)
end

-- (DESIGN 20/11) the rank line, from the server's ranked duel (Shared/Ranked:
-- {before, after, delta, rank={id,name,from}, rankUp}):
-- « GENIN  1240  (+18)  •  160 to CHUNIN », « NEW RANK: CHUNIN  1260  (+22) »
function UI.rankLine(r)
	if type(r)~="table" or type(r.rank)~="table" then return "" end
	local rating=math.floor(r.after or r.rating or 0)
	local line=string.format("%s%s  %d",if r.rankUp then "NEW RANK: " else "",r.rank.name or "",rating)
	if r.delta and r.delta~=0 then line..=string.format("  (%s%d)",if r.delta>0 then "+" else "",r.delta) end
	local nextRank
	for i,k in Ranked.Ranks do if k.id==r.rank.id then nextRank=Ranked.Ranks[i+1] end end
	if nextRank then line..=string.format("  •  %d to %s",math.max(0,nextRank.from-rating),nextRank.name) end
	return line
end
-- (24/12, DEC-070) A ranked duel's news, the first thing the card says (pure): the
-- rank and its points, what the duel moved, the way to the next rank before and
-- after (`from`, `to`, 0 to 1; a new rank starts its own way), and under it who he
-- went past on the ladder or who is just above him, then what is missing.
function UI.rankNews(r,rival)
	if type(r)~="table" or type(r.rank)~="table" then return nil end
	local after=math.floor(r.after or r.rating or 0)
	local before=math.floor(r.before or after)
	local mine,nextRank=nil,nil
	for i,k in Ranked.Ranks do if k.id==r.rank.id then mine,nextRank=k,Ranked.Ranks[i+1] end end
	local function share(v) return if mine and nextRank then math.clamp((v-mine.from)/(nextRank.from-mine.from),0,1) else 1 end
	local parts={}
	if (r.purse or 0)>0 then table.insert(parts,string.format("+%d RYŌ",r.purse)) end
	local passed=type(rival)=="table" and rival.passed or {}
	local ahead=type(rival)=="table" and type(rival.next)=="table" and rival.next or nil
	if #passed==1 then table.insert(parts,"YOU PASSED "..passed[1])
	elseif #passed==2 then table.insert(parts,"YOU PASSED "..passed[1].." AND "..passed[2])
	elseif #passed>2 then table.insert(parts,string.format("YOU PASSED %d OF THEM",#passed))
	elseif ahead and (ahead.rating or 0)>after then table.insert(parts,string.format("%d BEHIND %s",ahead.rating-after,ahead.name)) end
	if nextRank then table.insert(parts,string.format("%d MORE TO %s",math.max(1,nextRank.from-after),nextRank.name)) end
	return {name=(if r.rankUp then "NEW RANK: " else "")..(r.rank.name or ""),rating=after,delta=r.delta or 0,
		from=if r.rankUp or r.rankDown then (if r.rankUp then 0 else 1) else share(before),to=share(after),
		place=type(rival)=="table" and rival.place or nil,sub=table.concat(parts,"  •  "),up=r.rankUp==true}
end
-- (pure) The card's first button after a rival: the next one when he won, the same
-- one when he lost. Nil: the card's own words.
function UI.rivalButton(rival)
	if type(rival)~="table" then return nil end
	if rival.won and type(rival.next)=="table" then return "NEXT: "..tostring(rival.next.name) end
	return if rival.won then nil else "REVENGE"
end
-- (23/12, drawn with Roblox's own buttons, tools/ui: « THE 8 », « MARKET », the
-- tree's name lay under them on a phone) Roblox's buttons stand in front of every
-- page, top left. How far right a page's title starts, in the page's units, to stand
-- clear of them: `left`, `top` the page's corner and `scale` its size in the window
-- (px); `x`, `y` where the title would stand. (pure)
function UI.clearOf(barX:number,barY:number,left:number,top:number,scale:number,x:number,y:number):number
	if barX<=0 or top+y*scale>=barY-6 then return x end
	return math.max(x,math.ceil((barX+8-left)/math.max(.05,scale)))
end
-- (pure) A wide page on a desktop (1366 x 768: its name under the buttons too): when
-- its corner would meet them it goes down under the bar, a hair smaller if it must.
-- `s` the scale it asked for; gives its scale and how far down from the middle (px).
function UI.underOf(barX:number,barY:number,v,w:number,h:number,s:number):(number,number)
	if barX<=0 or (v.X-w*s)/2>=barX+8 or (v.Y-h*s)/2>=barY-6 then return s,0 end
	local small=math.min(s,(v.Y-barY-12)/h)
	return small,math.max(0,barY+6-(v.Y-h*small)/2)
end
local function barOf()
	local barX,barY=0,0
	pcall(function() local r=GuiService.TopbarInset;barX,barY=r.Min.X,r.Max.Y end)
	return barX,barY
end
local function clearBar(left,top,scale,x,y)
	local barX,barY=barOf()
	return UI.clearOf(barX,barY,left,top,scale,x,y)
end
local function underBar(v,w,h,s)
	local barX,barY=barOf()
	return UI.underOf(barX,barY,v,w,h,s)
end
-- (pure) A small page's scale: a phone gives it the whole window, a larger window
-- keeps Roblox's bar its room.
local function isPhone(v) return v.Y<560 and v.X>v.Y end
local function pageFit(v,w,h)
	if isPhone(v) then return fitScale(v,w+14,h+14,1.1) end
	return fitScale(Vector2.new(v.X,v.Y-58),w+24,h+24,1.1)
end
UI.pageFit=pageFit
UI.kit={palette=palette,create=create,clearBar=clearBar,underBar=underBar,pageFit=pageFit,isPhone=isPhone,frame=frame,text=text,corner=corner,shadow=shadow,inkCard=inkCard,inkTitle=inkTitle,button=button,
	TITLE_FONT=TITLE_FONT,BODY_FONT=BODY_FONT,STRONG_FONT=STRONG_FONT,VOICE_FONT=VOICE_FONT,NOTE_FONT=NOTE_FONT,MANGA=MANGA,CARD=CARD,fitScale=fitScale,cornerClose=cornerClose,SMALL=SMALL,rankBadge=rankBadge,Ranked=Ranked}
-- (27/12) Whether a press is still to be answered: a page that came or went in this frame has had it (Client/PageKit).
-- `page`: the DESIGN's page an older panel holds, else the panel itself; the controls over it, it does not answer.
UI.kit.free=function(page) local is=true;pcall(function() is=require(script.Parent.PageKit).free(page or UI.kit) end);return is end
local function accentOf(def) return Color3.fromRGB(table.unpack(def.Color)) end
-- (15/11, audit: a duel at a master's home still said « PRODIGY TOURNAMENT »)
-- What the duel's banner calls the place of the fight: the village's place
-- (a master's home, the street of a 1v1), the tournament, an online duel.
function UI.stageName(data)
	local site=data and data.site
	if site and type(site.place)=="string" and site.place~="" then
		-- (26/11, seen in the forest: « STREET DUEL • THE FOREST ») outside the
		-- gate, the way in
		if site.forest then return "OUTSIDE KONOHA  •  "..Text.upper(site.place) end
		-- (23/12, the playtest: the Ōtsutsuki's final was called a street duel)
		if site.final or (data and data.final) then return "THE FINAL  •  "..Text.upper(site.place) end
		return (if site.street then "STREET DUEL  •  " else "KONOHA  •  ")..Text.upper(site.place)
	end
	if data and data.cup then return "PRODIGY TOURNAMENT" end
	if data and data.online then return "ONLINE DUEL" end
	-- (19/11, OUTILLEUR in Studio: the first duel, at the gate, was called
	-- « PRODIGY TOURNAMENT ») only the tournament says tournament.
	if data and data.first then return "YOUR FIRST DUEL" end
	if data and data.master then return "AN INSPIRATION'S DUEL" end
	return "KONOHA  •  THE EXAM HALL"
end
-- (DEV 26/11) The result's last word from the other side (Server/Matches
-- lastWord: progress.challenge/thug/forest.say {who, line}), or nil.
function UI.lastWord(progress)
	if type(progress)~="table" then return nil end
	for _,k in {"final","rival","challenge","thug","forest"} do
		local p=progress[k]
		local say=type(p)=="table" and p.say or nil
		if type(say)=="table" and type(say.line)=="string" and say.line~="" then
			return (if type(say.who)=="string" and say.who~="" then say.who..": " else "").."“"..say.line.."”"
		end
	end
	return nil
end
-- Who the result names: « ADVANCES » only in the tournament's bracket, and
-- the final's winner wins it (OUTILLEUR 27/11: « ADVANCES » after a final).
-- `beaten` (23/12, seen on the page: VICTORY, « X WINS » and WIN, three times the
-- same news): the one he beat, named, when the winner is the player.
function UI.resultLine(data,name,beaten)
	if data and data.cup then
		local final=(data.cup.next and data.cup.next.round==3) or data.cup.eliminatedIn=="FINAL"
		if final then return name.."  WINS THE TOURNAMENT" end
		return if beaten then "YOU BEAT  "..beaten else name.."  ADVANCES"
	end
	-- (DESIGN 25/12, audit UI 30) the title already says VICTORY: the line names
	-- the rival, it does not say the result a second time
	return if beaten then "VS  "..beaten else name.."  WINS"
end
function UI.new(parent,send)
	-- (B1 lot 2) `simple`: the first roster a player sees is PLAY and the
	-- fighters, nothing else (ALL MODES opens the rest; any finished duel too).
	local self=setmetatable({player="Flashstep",bot=FirstMinute.rival("Flashstep") or "Mirage",send=send,selectionButtons={},introShown=nil,simple=true},UI)
	self.gui=create("ScreenGui",parent,{Name="NinjaDuelHUD",ResetOnSpawn=false,IgnoreGuiInset=true,ZIndexBehavior=Enum.ZIndexBehavior.Sibling})
	-- ------------------------------------------------------------ selection
	-- (UI redesign 02/11, user: "be original in everything, you can change
	-- everything".) The tournament's call-up board: two stages where the
	-- chosen prodigies stand as they fight (the duel's own rigs, posed:
	-- Server/Portraits), a vermilion brush stroke between them, one roster of
	-- name tablets underneath. A tablet goes to the stage being chosen (yours
	-- unless you pick the other stage). Canvas 1600x900, scaled to the screen.
	self.side="player"
	-- Keyboard and gamepad focus in the game's own hand: a gold brush frame,
	-- not the engine's blue glow.
	pcall(function()
		local focus=Instance.new("Frame")
		focus.Name="NinjaFocus";focus.BackgroundTransparency=1;focus.Size=UDim2.new(1,10,1,10);focus.Position=UDim2.fromOffset(-5,-5)
		create("UIStroke",focus,{Color=palette.gold or Color3.fromRGB(232,190,96),Thickness=3})
		create("UICorner",focus,{CornerRadius=UDim.new(0,8)})
		parent.SelectionImageObject=focus
	end)
	-- The fighters stand in a real 3D set (Client/MenuStage) the menu camera
	-- films: the board is drawn over it, transparent where they are.
	self.selection=frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,1)
	-- (Gradients only where the engine has them: the headless suites do not.)
	local hasSequences=ColorSequence~=nil and NumberSequence~=nil and NumberSequenceKeypoint~=nil
	pcall(function()
		-- The game's look on this screen (Client/WorldLook): light, grade, sky, ink lines.
		local lookModule=script.Parent:FindFirstChild("WorldLook")
		if lookModule then require(lookModule).start() end
		local stageModule=script.Parent:FindFirstChild("MenuStage")
		if stageModule then self.menuStage=require(stageModule).new() end
	end)
	local shell=frame(self.selection,UDim2.fromScale(.5,.5),UDim2.fromOffset(1600,900),palette.ink,1)
	shell.AnchorPoint=Vector2.new(.5,.5)
	self.shell=shell
	local scale=create("UIScale",shell,{Scale=1})
	local function resize() scale.Scale=math.min(1.25,workspace.CurrentCamera.ViewportSize.X/1600,workspace.CurrentCamera.ViewportSize.Y/900) end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize);resize()
	-- Ink at the bottom of the screen, under the roster and the actions.
	local base=frame(self.selection,UDim2.new(0,0,1,-300),UDim2.new(1,0,0,300),Color3.fromRGB(10,9,12),0)
	if hasSequences then create("UIGradient",base,{Rotation=-90,Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.62,.08),NumberSequenceKeypoint.new(1,1)})}) end
	base.ZIndex=0
	-- Title, top left; the hanging banner, right edge.
	-- (B0, 04/11) clear of Roblox's own buttons (top left: they covered the P)
	local title=text(shell,"PRODIGY TOURNAMENT",UDim2.fromOffset(150,18),UDim2.fromOffset(900,70),62,palette.paper,TITLE_FONT)
	create("UIStroke",title,{Color=palette.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	text(shell,"Eight future legends to start, more every update. Twelve to fourteen years old. One stage — before they become who they are meant to be.",
		UDim2.fromOffset(152,84),UDim2.fromOffset(1100,20),15,palette.muted,Enum.Font.BuilderSansMedium)
	local banner=frame(shell,UDim2.fromOffset(1534,0),UDim2.fromOffset(44,280),palette.paper,0)
	create("UIStroke",banner,{Color=palette.red,Thickness=2})
	-- (no kanji) the banner says it in our letters
	text(banner,"N\nI\nN\nJ\nA",UDim2.fromOffset(0,12),UDim2.fromOffset(44,240),30,palette.red,TITLE_FONT,Enum.TextXAlignment.Center).LineHeight=.95
	frame(shell,UDim2.fromOffset(1553,280),UDim2.fromOffset(6,40),palette.red,0)
	-- (OUTILLEUR 27/11: hidden under BACK TO KONOHA) under it, on its own line
	self.controlsButton=button(shell,"CONTROLS  (TAB)",UDim2.fromOffset(1300,82),UDim2.fromOffset(220,40),function() self:toggleControls() end)
	self.controlsButton.TextSize=20
	-- The two stages.
	local function stage(side)
		local right=side=="bot"
		local x=if right then 960 else 60
		local box=create("TextButton",shell,{Position=UDim2.fromOffset(x,104),Size=UDim2.fromOffset(550,500),BackgroundTransparency=1,Text="",AutoButtonColor=false})
		-- The fighter stands in the 3D set behind this area; a white flash
		-- greets a new pick, a line of his colour runs under his name.
		local flash=frame(box,UDim2.fromOffset(0,36),UDim2.fromOffset(550,384),palette.paper,1)
		corner(flash,10)
		local underline=frame(box,UDim2.fromOffset(if right then 550-300 else 0,420),UDim2.fromOffset(300,4),palette.red,0)
		local align=if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		-- The tag over the stage: YOU / OPPONENT, and which stage takes the next tablet.
		local tag=frame(box,UDim2.fromOffset(if right then 550-190 else 0,0),UDim2.fromOffset(190,30),palette.paper,0)
		local tagText=text(tag,if right then "OPPONENT (AI)" else "YOU",UDim2.fromOffset(10,0),UDim2.fromOffset(170,30),20,palette.ink,TITLE_FONT,align)
		tagText.TextScaled=true;create("UITextSizeConstraint",tagText,{MaxTextSize=20})
		local choosing=text(box,"◀ CHOOSING",UDim2.fromOffset(if right then 550-190-130 else 200,0),UDim2.fromOffset(120,30),16,palette.gold,TITLE_FONT,align)
		if not right then choosing.Text="CHOOSING ▶" end
		local name=text(box,"",UDim2.fromOffset(if right then -14 else 14,368),UDim2.fromOffset(550,54),52,palette.paper,TITLE_FONT,align)
		local nameScale=create("UIScale",name,{Scale=1})
		create("UIStroke",name,{Color=palette.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		local sub=text(box,"",UDim2.fromOffset(2,426),UDim2.fromOffset(546,18),14,palette.gold,BODY_FONT,align)
		local note=text(box,"",UDim2.fromOffset(2,446),UDim2.fromOffset(546,40),14,palette.text,Enum.Font.BuilderSansMedium,align)
		note.TextYAlignment=Enum.TextYAlignment.Top
		box.Activated:Connect(function() if not self.picking or side=="player" then self.side=side;self:refreshSelection() end end)
		return {box=box,flash=flash,underline=underline,nameScale=nameScale,tag=tag,tagText=tagText,choosing=choosing,name=name,sub=sub,note=note,shown=nil,right=right}
	end
	self.stages={player=stage("player"),bot=stage("bot")}
	self.opponentLabel=self.stages.bot.tagText
	-- VS, and the matchup line under it.
	-- A vermilion copy a few pixels behind gives the VS depth.
	local vsShadow=text(shell,"VS",UDim2.fromOffset(808,308),UDim2.fromOffset(240,150),128,palette.red,TITLE_FONT,Enum.TextXAlignment.Center)
	vsShadow.AnchorPoint=Vector2.new(.5,.5);vsShadow.Rotation=-9
	local vs=text(shell,"VS",UDim2.fromOffset(800,300),UDim2.fromOffset(240,150),128,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	local vsScale=create("UIScale",vs,{Scale=1})
	vs.AnchorPoint=Vector2.new(.5,.5);vs.Rotation=-9
	create("UIStroke",vs,{Color=palette.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.matchup=text(shell,"",UDim2.fromOffset(800,392),UDim2.fromOffset(360,40),18,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	self.matchup.AnchorPoint=Vector2.new(.5,0);self.matchup.Rotation=-9
	self.matchupNote=self.stages.player.note
	-- Idle life while the board shows: the VS breathes; the set's back lights
	-- and stroke (Client/MenuStage) live on their own; the fighters keep
	-- their places on any screen shape.
	pcall(function()
		local lastView=nil
		game:GetService("RunService").RenderStepped:Connect(function()
			if self.menuStage then self.menuStage:filmed(self.selection.Visible) end
			if not self.selection.Visible then return end
			local t=os.clock()
			vsScale.Scale=1+.035*math.sin(t*2.2)
			-- The stage button's edge breathes: the next thing to press.
			if self.startStroke then self.startStroke.Transparency=.15+.5*(.5+.5*math.sin(t*3)) end
			if self.menuStage then
				local view=workspace.CurrentCamera.ViewportSize
				if view~=lastView then lastView=view;self.menuStage:layout() end
				self.menuStage:step(t)
			end
		end)
	end)
	-- Your fighter's strings, over the roster.
	self.routeNote=text(shell,"",UDim2.fromOffset(60,602),UDim2.fromOffset(1480,18),14,palette.gold,BODY_FONT,Enum.TextXAlignment.Center)
	self.routeNote.TextScaled=true;create("UITextSizeConstraint",self.routeNote,{MaxTextSize=14})
	-- The roster (user 02/11: the top and the bottom repeated each other, the
	-- faces were wrong): name plates, two rows of ten, each with a cut of its
	-- fighter's colour; a plate rises under the pointer, the picks stand
	-- raised with their tag above them. The faces are on the stages.
	local playable=table.clone(Roster)
	self.tablets={}
	local W,H,GAP=132,38,8
	-- (Beta) one row when the roster fits in it, centred under the stages.
	local perRow=math.min(#playable,10)
	local left=(1600-(perRow*W+(perRow-1)*GAP))/2
	for index,id in playable do
		local def=Fighters[id]
		local accent=accentOf(def)
		local col=(index-1)%perRow;local row=math.floor((index-1)/perRow)
		local x,y=left+col*(W+GAP),664+row*(H+12)
		local tablet=create("TextButton",shell,{Name="Tablet"..id,Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(W,H),
			BackgroundColor3=Color3.fromRGB(22,19,25),BorderSizePixel=0,AutoButtonColor=false,Text="",ClipsDescendants=true})
		corner(tablet,5)
		local edge=create("UIStroke",tablet,{Color=accent,Thickness=1.5,Transparency=.55,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local glow=frame(tablet,UDim2.fromOffset(0,0),UDim2.new(0,6,1,0),accent,0)
		local label=text(tablet,KitTexts.name(id),UDim2.fromOffset(12,0),UDim2.fromOffset(W-16,H),22,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
		label.TextScaled=true;create("UITextSizeConstraint",label,{MaxTextSize=22})
		-- The pick's tag sits on the plate's top edge (above it, it covered the
		-- row above when a second-row plate was picked).
		local seal=text(shell,"",UDim2.fromOffset(x+W-52,y-7),UDim2.fromOffset(48,14),12,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
		seal.ZIndex=3
		seal.BackgroundColor3=palette.red;seal.BackgroundTransparency=1;corner(seal,4)
		-- (Beta loop) the kit's mastery, a thin gold line along the plate's foot.
		local bar=frame(tablet,UDim2.new(0,6,1,-3),UDim2.new(0,0,0,3),palette.gold,0)
		bar.Visible=false
		tablet.Activated:Connect(function() self:pick(self.side,id) end)
		local t={tablet=tablet,edge=edge,glow=glow,label=label,seal=seal,other=seal,accent=accent,x=x,y=y,w=W,hover=false,bar=bar}
		pcall(function()
			tablet.MouseEnter:Connect(function() t.hover=true;self:liftTablet(t) end)
			tablet.MouseLeave:Connect(function() t.hover=false;self:liftTablet(t) end)
		end)
		self.selectionButtons["slot"..id]=tablet
		self.tablets[id]=t
	end
	-- The action row: training, online, private duel by code, and the stage.
	local below=800
	self.startButton=button(shell,"ENTER THE STAGE",UDim2.fromOffset(1140,below),UDim2.fromOffset(400,58),function()
		if self.picking then
			-- (OUTILLEUR 27/11) the Enter that accepted a challenge does not
			-- also say READY: the pick is looked at for a second first
			if self.keyAnsweredAt and os.clock()-self.keyAnsweredAt<1.2 then return end
			send("Confirm");return
		end
		-- (Beta loop) the masters' path decides first: the first kit taken, a
		-- master's duel, a kit not learned yet tried in training.
		local act=MastersView.action(self.kits,self.player)
		if act.kind=="wait" then return
		elseif act.kind=="choose" then send("ChooseStarter",{player=self.player})
		elseif act.kind=="master" then send("MasterTrial",{player=act.via,master=self.player})
		elseif act.kind=="try" then send("Tutorial",{player=self.player,bot=self.bot})
		elseif self.simple then send("First",{player=self.player})
		else send("Start",{player=self.player,bot=self.bot,level=self.aiLevel}) end
	end,palette.red)
	-- (B1, 04/11) The AI's level for a duel, opposite the tournament: easy
	-- first (B0: an idle player lost 107 of 125 health in 15 s), the server
	-- keeps the choice for the rematches. The tournament sets its own.
	self.aiLevel="easy"
	local LEVEL_NEXT={easy="normal",normal="hard",hard="easy"}
	-- (23/12, the playtest: the skill tree's button was under PLAYERS ONLINE) one
	-- row of four, none over another: the tournament, the AI's level, the
	-- players (Client/LobbyPanel), his kit's tree or its price.
	self.levelButton=button(shell,"AI LEVEL  •  EASY",UDim2.fromOffset(UI.ROW.level,712),UDim2.fromOffset(UI.ROW.w,52),function()
		if self.picking then return end
		self.aiLevel=LEVEL_NEXT[self.aiLevel] or "easy"
		self.levelButton.Text="AI LEVEL  •  "..Text.upper(self.aiLevel)
	end)
	self.levelButton.TextSize=24
	-- (Beta loop, DEC-037) A kit not learned yet can be bought at once, when
	-- Roblox sells it (Config.Progression.Products); never a random draw.
	self.buyButton=button(shell,"BUY THIS KIT",UDim2.fromOffset(UI.ROW.tree,712),UDim2.fromOffset(UI.ROW.last,52),function()
		if self.picking then return end
		local act=MastersView.action(self.kits,self.player)
		if act.product then send("BuyKit",{player=self.player}) end
	end,palette.gold)
	self.buyButton.TextSize=24;self.buyButton.TextColor3=palette.ink;self.buyButton.Visible=false
	-- (DEC-038) In Konoha the roster is the proctor's board: back to the walk.
	self.boardClose=button(shell,"BACK TO KONOHA",UDim2.fromOffset(1300,24),UDim2.fromOffset(260,48),function()
		if self.onBoardClose then self.onBoardClose() end
	end)
	self.boardClose.TextSize=22;self.boardClose.Visible=false
	-- (DEC-038) A learned kit's skill tree: its points come from its mastery.
	self.treeButton=button(shell,"SKILL TREE",UDim2.fromOffset(UI.ROW.tree,712),UDim2.fromOffset(UI.ROW.last,52),function()
		if self.picking or not self.treePanel then return end
		self.treePanel:show(self.player,self.kits)
	end)
	self.treeButton.TextSize=24;self.treeButton.Visible=false
	create("UIStroke",self.treeButton,{Color=palette.gold,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	do
		local ok,TreePanel=pcall(function() return require(script.Parent.TreePanel) end)
		if ok and TreePanel then
			local made,panel=pcall(TreePanel.new,UI.kit,self.gui,send)
			if made then self.treePanel=panel end
		end
		-- (13/11) The shop: kits, weapon looks, style, passes, Ryō.
		local okShop,ShopPanel=pcall(function() return require(script.Parent.ShopPanel) end)
		if okShop and ShopPanel then
			local made,panel=pcall(ShopPanel.new,UI.kit,self.gui,send,function(kitId)
				if self.techniques and self.techniques(kitId) then return end
				if self.treePanel then self.treePanel:show(kitId,self.kits) end
			end)
			if made then self.shopPanel=panel end
		end
		-- (DEC-040) His ninja: the outfit over his own avatar.
		local okOutfit,OutfitPanel=pcall(function() return require(script.Parent.OutfitPanel) end)
		if okOutfit and OutfitPanel then
			local made,panel=pcall(OutfitPanel.new,UI.kit,self.gui,send,self)
			if made then self.outfitPanel=panel end
		end
		-- (DESIGN 20/11, step 1) the leaderboards (Client/Leaderboard)
		local okL,Leaderboard=pcall(function() return require(script.Parent.Leaderboard) end)
		if okL and Leaderboard then
			local made,panel=pcall(Leaderboard.new,UI.kit,self.gui)
			if made then self.leaderboard=panel end
		end
		-- (DESIGN 26/11, passe 2) the gate's creation (ui.creator:show(), the DEV at the gate)
		local okC,CreatorPanel=pcall(function() return require(script.Parent.CreatorPanel) end)
		if okC and CreatorPanel then
			local made,panel=pcall(CreatorPanel.new,UI.kit,self.gui,send)
			if made then self.creator=panel end
		end
		-- (DESIGN 23/11, step 5) SETTINGS: sound, camera, controls, REPORT
		local okS,SettingsPanel=pcall(function() return require(script.Parent.SettingsPanel) end)
		if okS and SettingsPanel then
			local made,panel=pcall(SettingsPanel.new,UI.kit,self.gui,send)
			if made then
				self.settings=panel
				panel.onControls=function() if not self:controlsShown() then self:toggleControls();self.fromSettings=self:controlsShown() end end
				panel.onCalm=function(low) self:calm(low) end
				panel.lobby=function() return self.lobbyPanel end
			end
		end
		-- (DESIGN 23/11, step 4) the tournament's entry: his build of 100 points
		local okE,CupEntry=pcall(function() return require(script.Parent.CupEntry) end)
		if okE and CupEntry then
			local made,panel=pcall(CupEntry.new,UI.kit,self.gui,send)
			if made then self.cupEntry=panel end
		end
		-- (23/12) the page of duels, over the village (the old roster stays for the
		-- online pick and a build without the village)
		local okD,DuelBoard=pcall(function() return require(script.Parent.DuelBoard) end)
		if okD and DuelBoard then
			local made,panel=pcall(DuelBoard.new,UI.kit,self.gui,send,self)
			if made then self.duelBoard=panel else warn("[NinjaDuel] DuelBoard: "..tostring(panel)) end
		end
		-- (DESIGN 19/11) MY NINJA: the wardrobe, every slot and every piece
		local okW,Wardrobe=pcall(function() return require(script.Parent.Wardrobe) end)
		if okW and Wardrobe then
			local made,panel=pcall(Wardrobe.new,UI.kit,self.gui,send,self)
			if made then self.wardrobe=panel end
		end
		if self.shopPanel and (self.wardrobe or self.outfitPanel) then
			self.shopPanel.onOutfit=function() if self.wardrobe then self.wardrobe:show(self.kits) else self.outfitPanel:show(self.kits) end end
		end
	end
	-- The shop from the roster (in Konoha it is on the HUD).
	self.shopButton=button(shell,"SHOP",UDim2.fromOffset(1040,24),UDim2.fromOffset(240,48),function()
		if self.shopPanel and not self.picking then self.shopPanel:show(self.kits) end
	end,palette.gold)
	self.shopButton.TextSize=24;self.shopButton.TextColor3=palette.ink;self.shopButton.Visible=false
	self.startButton.TextSize=32
	self.startStroke=create("UIStroke",self.startButton,{Color=palette.paper,Thickness=2.5,Transparency=.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	-- (04/11) The Prodigy Tournament against the AI (Server/Tournament).
	self.cupButton=button(shell,"TOURNAMENT  •  VS AI",UDim2.fromOffset(UI.ROW.cup,712),UDim2.fromOffset(UI.ROW.w,52),function()
		if self.picking then return end
		if self.cupEntry then
			self.cupEntry:show(self.player,self.kits and self.kits.trees and self.kits.trees[self.player])
		else send("CupStart",{player=self.player}) end
	end,palette.red)
	self.cupButton.TextSize=26
	self.tutorialButton=button(shell,"TRAINING",UDim2.fromOffset(60,below),UDim2.fromOffset(230,58),function()
		if self.picking then send("Cancel")
		elseif self.simple then self.simple=false;self:refreshSelection();if self.lastLobby then self:lobby(self.lastLobby) end
		else send("Tutorial",{player=self.player,bot=self.bot}) end
	end)
	-- Online 1v1 with the fighter chosen above: casual queue, or a private duel
	-- by code (host one, or type a friend's code and join).
	self.onlineRow=frame(shell,UDim2.fromOffset(302,below),UDim2.fromOffset(826,58),palette.ink,1)
	self.queueButton=button(self.onlineRow,"ONLINE DUEL",UDim2.fromOffset(0,0),UDim2.fromOffset(230,58),function() send("Queue",{player=self.player}) end)
	self.hostButton=button(self.onlineRow,"HOST PRIVATE DUEL",UDim2.fromOffset(242,0),UDim2.fromOffset(250,58),function() send("Host",{player=self.player}) end)
	local codeBox=create("TextBox",self.onlineRow,{Position=UDim2.fromOffset(504,0),Size=UDim2.fromOffset(196,58),Text="",PlaceholderText="FRIEND'S CODE",
		TextSize=24,Font=TITLE_FONT,TextColor3=palette.ink,PlaceholderColor3=Color3.fromRGB(120,112,100),BackgroundColor3=palette.paper,BorderSizePixel=0,ClearTextOnFocus=false})
	corner(codeBox,6)
	codeBox:GetPropertyChangedSignal("Text"):Connect(function()
		local clean=string.sub(string.gsub(string.upper(codeBox.Text),"[^A-Z0-9]",""),1,Protocol.CodeLength)
		if clean~=codeBox.Text then codeBox.Text=clean end
	end)
	self.codeBox=codeBox
	self.joinButton=button(self.onlineRow,"JOIN",UDim2.fromOffset(712,0),UDim2.fromOffset(114,58),function() send("Join",{player=self.player,code=codeBox.Text}) end)
	self.notice=text(shell,"",UDim2.fromOffset(60,776),UDim2.fromOffset(1480,18),14,palette.gold,BODY_FONT,Enum.TextXAlignment.Center)
	-- The prodigies themselves (Server/Portraits): they arrive a few seconds
	-- after the server starts; the stages and tablets fill in then.
	pcall(task.spawn,function()
		pcall(function()
			local folder=game:GetService("ReplicatedStorage"):WaitForChild("NinjaDuelPortraits",60)
			if not folder then return end
			-- The folder arrives first and its fighters stream in after it: each
			-- is framed once all of it is here (Server/Portraits counts them).
			local function complete(model)
				return model~=nil and #model:GetDescendants()>=(model:GetAttribute("Descendants") or 0)
			end
			local started=os.clock()
			while os.clock()-started<30 do
				local done=0
				for id in self.tablets do if complete(folder:FindFirstChild(id)) then done+=1 end end
				self.portraits=folder
				self:refreshSelection()
				if done>=#Roster then break end
				task.wait(.25)
			end
		end)
	end)
	-- ------------------------------------------------------------------ HUD
	self.hud=frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,1)
	local hudScale=create("UIScale",self.hud,{Scale=1})
	-- (Look pass 03/11) The fight screen's own grade, under every HUD element:
	-- a soft ink vignette at the edges; a red one that throbs in danger.
	-- (User 03/11: the speed lines streaming in from the screen edges at a
	-- run "drive me crazy". They showed while the dash recharged too, so
	-- nearly all the time: removed.)
	-- (23/12, seen at a phone's size: it stopped at the notch) on the glass itself
	self.glass=Glass.of(self.gui)
	self.screenFx=frame(self.glass or self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,1)
	self.screenFx.ZIndex=0
	local function edges(color,parent,strength)
		local out={}
		for k,spec in {{UDim2.fromScale(0,0),UDim2.fromScale(1,.16),90},{UDim2.fromScale(0,.84),UDim2.fromScale(1,.16),-90},{UDim2.fromScale(0,0),UDim2.fromScale(.1,1),0},{UDim2.fromScale(.9,0),UDim2.fromScale(.1,1),180}} do
			local f=frame(parent,spec[1],spec[2],color,0)
			if hasSequences then create("UIGradient",f,{Rotation=spec[3],Transparency=NumberSequence.new(1-strength,1)}) else f.BackgroundTransparency=1 end
			out[k]=f
		end
		return out
	end
	self.vignette=frame(self.screenFx,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,1)
	edges(Color3.fromRGB(10,8,14),self.vignette,.38)
	self.danger=create("CanvasGroup",self.screenFx,{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,GroupTransparency=1})
	edges(Color3.fromRGB(200,20,30),self.danger,.8)
	self.hudScale=hudScale
	-- (UI redesign 02/11) The duel plates in the menu's language: the fighter's
	-- face in an ink medallion with a ring of his colour at the outer corner,
	-- the name in brush capitals, a long health bar with an ink edge and a
	-- light cut along its top, chakra and the ultimate gauge (four notches)
	-- under it, the status line, the round seals under the medallion.
	local function plate(side)
		local right=side=="right"
		local box=frame(self.hud,if right then UDim2.new(1,-20,0,16) else UDim2.fromOffset(20,16),UDim2.fromOffset(UI.PLATE,124),palette.ink,1)
		box.AnchorPoint=Vector2.new(if right then 1 else 0,0)
		local align=if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		-- (23/12, F02 F164) the plate is as long as the screen allows (UI.bars): what
		-- hangs by the face is placed from its side, what hangs by the bar's end from
		-- the other, and what runs between the two stretches
		local function NEAR(x,w,y) return if right then UDim2.new(1,-x-w,0,y) else UDim2.fromOffset(x,y) end
		local function FAR(x,w,y) return if right then UDim2.fromOffset(x,y) else UDim2.new(1,-x-w,0,y) end
		local function RUN(x,e,y,h) return UDim2.fromOffset(if right then e else x,y),UDim2.new(1,-x-e,0,h) end
		-- The medallion.
		-- (HUD v3, DESIGN validated 14/11) a case of the manga page: ink inside,
		-- the white between two panels around it, a little tilt.
		-- (DESIGN 15/11, Mix-Duel) the face-cam's case: paper, a dot screentone,
		-- an ink frame; FaceCam films the head inside it.
		-- (DESIGN 27/11: « faut que ça soit visuel ») the head big: a 148 px case,
		-- a little lower than the bars so it reads as the plate's face
		local MW=UI.PORTRAIT
		local medallion=frame(box,NEAR(0,MW,-4),UDim2.fromOffset(MW,MW),MANGA.paper,0)
		medallion.ClipsDescendants=true
		create("UICorner",medallion,{CornerRadius=UDim.new(0,3)})
		-- (DESIGN 26/11, seen in the game) never turned: Roblox stops clipping a
		-- turned frame, and the face's eyes ran out of the case
		medallion.Rotation=0
		local ring=create("UIStroke",medallion,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		picture(medallion,"halftone_tile",{ScaleType=Enum.ScaleType.Tile,TileSize=UDim2.fromOffset(32,32),ImageTransparency=.78})
		local inkFrame=picture(medallion,"ink_frame_9s",{ZIndex=(medallion.ZIndex or 1)+6,Size=UDim2.new(1,8,1,8),Position=UDim2.fromOffset(-4,-4)})
		if inkFrame then ring.Transparency=1 end
		-- (27/12, DEV) the frame he bought for his face, sold since 21/11 and never drawn: its colour round the ink (UI.framed)
		local rim=frame(box,medallion.Position,medallion.Size,MANGA.ink,1);rim.Name="Rim";rim.ZIndex=math.max(1,(medallion.ZIndex or 1)-1)
		local rimStroke=create("UIStroke",rim,{Color=MANGA.ink,Thickness=0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local glow=frame(medallion,UDim2.fromScale(.5,.45),UDim2.fromScale(.9,.9),palette.red,1)
		glow.AnchorPoint=Vector2.new(.5,.5)
		-- The fighter's initial in brush capitals (a ViewportFrame cannot draw
		-- the faces: they are SurfaceGuis).
		local initial=text(medallion,"",UDim2.fromScale(0,.04),UDim2.fromScale(1,1),58,MANGA.ink,TITLE_FONT,Enum.TextXAlignment.Center)
		-- Name, title, substitution diamonds.
		local nameAt,nameSize=RUN(MW+14,UI.PLATE_SUBS,4,32)
		local name=text(box,"",nameAt,nameSize,28,MANGA.cream,STRONG_FONT,align)
		-- a long name shrinks before it reaches his substitutions
		-- (its least 11, not 14: in screen px on a phone, « THE PERFECT BROTHER » went to
		-- a second line over his life)
		name.TextScaled=true;create("UITextSizeConstraint",name,{MaxTextSize=28,MinTextSize=9})
		create("UIStroke",name,{Color=palette.ink,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		local titleAt,titleSize=RUN(MW+14,14,32,16)
		local title=text(box,"",titleAt,titleSize,13,palette.paper,STRONG_FONT,align)
		create("UIStroke",title,{Color=palette.ink,Thickness=1,Transparency=.3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		-- (HUD v3: « retiré du HUD : le sous-titre kit/maîtrise ») only an
		-- online opponent's name is said there (UI:render)
		title.Visible=false
		-- Health: ink edge, dark well, the trail of lost health, the fill.
		-- A soft ink shadow under the whole plate keeps it readable on the sky.
		-- (HUD v3) no dark plate behind: the ink of each piece carries it.
		-- Health is one brush stroke, cream for you and red for the opponent,
		-- the pink trail the blows just taken.
		local trackAt,trackSize=RUN(MW+12,12,42,24)
		local track=frame(box,trackAt,trackSize,MANGA.ink,0)
		corner(track,11)
		track.Rotation=if right then .8 else -.8
		create("UIStroke",track,{Color=MANGA.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local lag=frame(track,UDim2.fromScale(0,0),UDim2.fromScale(1,1),UI.TRAIL)
		corner(lag,11)
		local base=if right then MANGA.red else MANGA.cream
		local fill=frame(track,UDim2.fromScale(0,0),UDim2.fromScale(1,1),base)
		corner(fill,11)
		if right then lag.AnchorPoint=Vector2.new(1,0);lag.Position=UDim2.fromScale(1,0);fill.AnchorPoint=Vector2.new(1,0);fill.Position=UDim2.fromScale(1,0) end
		local chakraAt,chakraSize=RUN(MW+14,118,76,6)
		local chakraTrack=frame(box,chakraAt,chakraSize,MANGA.ink)
		corner(chakraTrack,3)
		local chakra=frame(chakraTrack,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.blue)
		if right then chakra.AnchorPoint=Vector2.new(1,0);chakra.Position=UDim2.fromScale(1,0) end
		-- (Stage 6) the ultimate gauge: it fills by hitting and being hit; full,
		-- it burns and the plate says how to fire it.
		local ultimateTrack=frame(box,NEAR(96,400,87),UDim2.fromOffset(400,6),MANGA.ink)
		-- (DESIGN 15/11) the ultimate lives on its red scroll only
		ultimateTrack.Visible=false
		local ultimate=frame(ultimateTrack,UDim2.fromScale(0,0),UDim2.fromScale(0,1),MANGA.red)
		if right then ultimate.AnchorPoint=Vector2.new(1,0);ultimate.Position=UDim2.fromScale(1,0) end
		-- (HUD v3: « les crans d'ultime en double » retirés)
		-- (23/12, the playtest: written over the round's dots) between the chakra
		-- bar and them
		local statusAt,statusSize=RUN(MW+14,14,84,16)
		local status=text(box,"",statusAt,statusSize,14,MANGA.cream,STRONG_FONT,align)
		create("UIStroke",status,{Color=palette.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		-- Neji's chakra points closed on this fighter: four pips at the far end of
		-- the chakra bar (both players read them), each lit as it closes.
		local points={}
		for k=1,4 do
			local pip=frame(box,FAR(45-(k-1)*13,9,79),UDim2.fromOffset(9,9),palette.track)
			pip.AnchorPoint=Vector2.new(.5,.5);pip.Visible=false
			corner(pip,5)
			points[k]=pip
		end
		-- Substitution charges: two diamonds at the far end of the name line.
		local pips={}
		for k=1,2 do
			local pip=frame(box,FAR(18+(k-1)*24,16,12),UDim2.fromOffset(16,16),palette.track)
			pip.Rotation=45;pip.ClipsDescendants=true
			local pfill=frame(pip,UDim2.fromScale(0,1),UDim2.fromScale(1,1),palette.paper)
			pfill.AnchorPoint=Vector2.new(0,1)
			pips[k]={pip=pip,fill=pfill}
		end
		-- (23/12, drawn, tools/ui: 10 px high, pale on a bright street)
		local subLabel=text(box,"SUB",FAR(64,44,11),UDim2.fromOffset(44,18),16,palette.paper,STRONG_FONT,
			if right then Enum.TextXAlignment.Left else Enum.TextXAlignment.Right)
		create("UIStroke",subLabel,{Color=palette.ink,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		-- Round wins: seals under the medallion.
		local medals={}
		for k=1,2 do
			-- (DESIGN 15/11) round wins: red ink dots under the case
			-- (23/12, the playtest F76: ringed in red, a round not won looked won)
			-- larger; empty: ink in a thin cream ring; won: full red, a cream heart
			local m=frame(box,NEAR(MW+12+(k-1)*30,22,102),UDim2.fromOffset(22,22),MANGA.ink)
			corner(m,11);create("UIStroke",m,{Color=MANGA.cream,Thickness=2,Transparency=.35,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			local heart=frame(m,UDim2.fromScale(.5,.5),UDim2.fromOffset(8,8),MANGA.cream,1)
			heart.AnchorPoint=Vector2.new(.5,.5);corner(heart,4)
			table.insert(medals,m)
		end
		-- The awakening while it burns: its name, the time left and what it
		-- changes in the fight (UI.awakening), under the plate.
		-- (23/12: it began on the portrait, 148 px since 27/11) beside the dots
		local awake=text(box,"",NEAR(MW+82,330,101),UDim2.fromOffset(330,28),24,palette.gold,TITLE_FONT,align)
		create("UIStroke",awake,{Color=palette.ink,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		-- (27/11) the case reacts: a red flash and a shake on a blow, grey and a
		-- red X at K.O., a gold ring when he wins
		local flash=frame(medallion,UDim2.fromScale(0,0),UDim2.fromScale(1,1),MANGA.red,1);flash.ZIndex=(medallion.ZIndex or 1)+5
		local koMark=text(medallion,"X",UDim2.fromScale(0,0),UDim2.fromScale(1,1),120,MANGA.red,TITLE_FONT,Enum.TextXAlignment.Center)
		koMark.ZIndex=(medallion.ZIndex or 1)+7;koMark.Visible=false;koMark.TextTransparency=.15
		create("UIStroke",koMark,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		local caseStroke=create("UIStroke",medallion,{Color=MANGA.ink,Thickness=0,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		return {run=RUN,rim=rim,rimStroke=rimStroke,flash=flash,koMark=koMark,caseStroke=caseStroke,home=medallion.Position,box=box,name=name,title=title,fill=fill,lag=lag,chakra=chakra,ultimate=ultimate,status=status,pips=pips,subLabel=subLabel,medals=medals,points=points,pointsShown=0,awake=awake,initial=initial,ring=ring,glow=glow,right=right,base=base,medallion=medallion}
	end
	self.hp=plate("left")
	self.enemy=plate("right")
	self.round=text(self.hud,"ROUND 1",UDim2.new(.5,-UI.ROUND_W/2,0,18),UDim2.fromOffset(UI.ROUND_W,42),36,MANGA.cream,TITLE_FONT,Enum.TextXAlignment.Center)
	-- (DESIGN 15/11, Mix-Duel) ROUND on a band of ink, a little tilted
	self.round.BackgroundColor3=MANGA.ink;self.round.BackgroundTransparency=0;self.round.Rotation=-2
	self.roundSub=text(self.hud,"PRODIGY TOURNAMENT",UDim2.new(.5,-190,0,55),UDim2.fromOffset(380,16),13,palette.paper,BODY_FONT,Enum.TextXAlignment.Center)
	-- (UI pass 02/11) Over the sky and the wall the grey subtitle disappeared.
	create("UIStroke",self.roundSub,{Color=palette.ink,Thickness=1.2,Transparency=.2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- (HUD v3: « le nom du tournoi » retiré du combat; the intro still says it)
	self.roundSub.Visible=false
	create("UIStroke",self.round,{Color=palette.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.cue=text(self.hud,"",UDim2.new(.5,-300,0,124),UDim2.fromOffset(600,40),30,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.cue,{Color=palette.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- (QA 12/11: « BUSY — STILL IN YOUR MOVE » read too loud mid-screen) the
	-- quiet line is a whisper: smaller, half see-through (never in autopilot,
	-- Matches:view sends no quiet reason for a fighter the player does not drive).
	-- (23/12, F74: too small to be read at all) a little larger, under the keys
	self.channel=text(self.hud,"",UDim2.new(.5,-250,0,212),UDim2.fromOffset(500,24),18,palette.paper,BODY_FONT,Enum.TextXAlignment.Center)
	self.channel.TextTransparency=.25
	self.statusLine=text(self.hud,"",UDim2.new(0,24,1,-44),UDim2.fromOffset(396,18),14,palette.paper)
	-- (User 03/11) No key list on the fight screen: the controls sheet has it.
	self.statusLine.Visible=false
	-- It ends before the jutsu slots (centre -440) and shrinks rather than run under them.
	self.statusLine.TextScaled=true;create("UITextSizeConstraint",self.statusLine,{MaxTextSize=14})
	-- (UI pass 02/11) Grey on the sand was unreadable: light text, ink outline.
	create("UIStroke",self.statusLine,{Color=palette.ink,Thickness=1.2,Transparency=.15,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- Combo counters: yours on the left, the opponent's on you on the right.
	local function counter(side)
		local right=side=="right"
		local box=frame(self.hud,if right then UDim2.new(1,-40,.36,0) else UDim2.new(0,40,.36,0),UDim2.fromOffset(220,90),palette.ink,1)
		box.AnchorPoint=Vector2.new(if right then 1 else 0,0)
		local align=if right then Enum.TextXAlignment.Right else Enum.TextXAlignment.Left
		local hits=text(box,"",UDim2.fromOffset(0,0),UDim2.fromOffset(220,56),54,palette.paper,TITLE_FONT,align)
		create("UIStroke",hits,{Color=palette.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		local detail=text(box,"",UDim2.fromOffset(0,56),UDim2.fromOffset(220,18),14,palette.gold,BODY_FONT,align)
		create("UIStroke",detail,{Color=palette.ink,Thickness=1.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		return {box=box,hits=hits,detail=detail,shown=0}
	end
	self.comboMine=counter("left")
	self.comboTheirs=counter("right")
	-- (HUD v3: « le grand compteur de combo » retiré) kept built, never shown
	UI.COMBO_COUNTER=false
	self.techniqueButtons={}
	-- (UI redesign 02/11) The jutsu cards leave the middle of the screen, where
	-- the camera puts the fighter's own body: a row in the bottom right corner,
	-- each card an ink slip with its key on a vermilion seal.
	-- (HUD v3, DESIGN validated 14/11) The jutsu are paper scrolls hung on a
	-- rope: the key on a red seal, the chakra cost in blue (the only blue of
	-- the screen besides the chakra bar); on cooldown the scroll burns from
	-- the bottom up, an ember line on the char, the seconds in Builder Sans.
	-- (DESIGN 15/11, Mix-Duel) The jutsu are paper scrolls (explosive tags)
	-- hung on a rope in the bottom right: tall and narrow, the key in an ink
	-- circle on top, the pictogram in the middle (Shared/UIAssets; the short
	-- name while it is not imported), the chakra cost in blue at the foot.
	-- On cooldown the scroll burns from the bottom up, an ember line on the
	-- char, the seconds over it. The ultimate is the tall red scroll at the
	-- head of the rope.
	local TAG=UI.TAG
	self.jutsuRope=frame(self.hud,UDim2.new(1,-TAG.margin-5*TAG.step-TAG.ultW,1,-(TAG.margin+TAG.ultH)-10),UDim2.fromOffset(5*TAG.step+TAG.ultW,3),MANGA.ink,0)
	for i=1,5 do
		local box=frame(self.hud,UI.tagPos(i,5),UDim2.fromOffset(TAG.w,TAG.h),MANGA.cream,0)
		box.Rotation=({-3,2,-1.5,3,-2})[i]
		-- (23/12, seen in the game: a cream box under the picture turned to ink made
		-- a grey card, its blue cost unreadable; all in ink, its black pictogram was
		-- lost) the scroll stays paper, as drawn: Client/InkSkin leaves it alone
		box.Name="PaperTag"
		box.ClipsDescendants=false
		create("UIStroke",box,{Color=MANGA.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local paper=picture(box,"paper_tag_9s",{ImageColor3=MANGA.cream})
		if paper then box.BackgroundTransparency=1 end
		-- the double red line of a tag
		local line=frame(box,UDim2.fromOffset(6,6),UDim2.new(1,-12,1,-12),MANGA.red,1)
		create("UIStroke",line,{Color=MANGA.red,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		-- the string it hangs by
		frame(box,UDim2.new(.5,-1,0,-12),UDim2.fromOffset(2,12),MANGA.ink,0)
		local seal=frame(box,UDim2.new(.5,-16,0,10),UDim2.fromOffset(32,32),MANGA.ink,0)
		corner(seal,16)
		local key=text(seal,"",UDim2.fromScale(0,0),UDim2.fromScale(1,1),18,MANGA.cream,STRONG_FONT,Enum.TextXAlignment.Center)
		-- (05/11) a word fits too (the chakra page's LMB, SPACE)
		key.TextScaled=true;create("UITextSizeConstraint",key,{MaxTextSize=18})
		local icon=create("ImageLabel",box,{Name="Pictogram",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.new(.5,-24,0,52),Size=UDim2.fromOffset(48,48),ImageColor3=MANGA.ink,Visible=false})
		local title=text(box,"",UDim2.fromOffset(6,48),UDim2.new(1,-12,0,52),16,MANGA.ink,STRONG_FONT,Enum.TextXAlignment.Center)
		title.TextWrapped=true;title.TextScaled=true;create("UITextSizeConstraint",title,{MaxTextSize=16})
		-- (23/12, seen in Studio: « 10 CHAKRA » as wide as its paper, over the red line) the
		-- narrow capitals, inside it
		-- (Client/InkSkin leaves the scrolls alone: their capitals are asked for here)
		local status=text(box,"",UDim2.fromOffset(10,TAG.h-34),UDim2.new(1,-20,0,24),18,UI.CHAKRA_INK,STRONG_FONT,Enum.TextXAlignment.Center)
		pcall(function() status.FontFace=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold) end)
		status.TextScaled=true;create("UITextSizeConstraint",status,{MaxTextSize=18})
		-- the char climbing from the bottom, its ember edge on top
		local cool=frame(box,UDim2.fromScale(0,1),UDim2.fromScale(1,0),UI.CHAR,.04)
		cool.AnchorPoint=Vector2.new(0,1)
		local ember=frame(cool,UDim2.fromScale(0,0),UDim2.new(1,0,0,4),UI.EMBER,0)
		ember.AnchorPoint=Vector2.new(0,.5)
		local top=(box.ZIndex or 1)+2
		title.ZIndex=top;status.ZIndex=top;icon.ZIndex=top-1;seal.ZIndex=top;key.ZIndex=top+1
		-- (25/12, François in a duel: « les attaques 1, 2, 3, 4 ne marchent pas
		-- toutes ») a jutsu not learned on his tree yet wears a padlock: the card
		-- showed its price in chakra like the others and the key did nothing
		local lock=UI.padlock(box,UDim2.new(.5,0,0,76),MANGA.ink,MANGA.cream,top+1)
		self.techniqueButtons[i]={box=box,paper=paper,key=key,title=title,status=status,cool=cool,ember=ember,icon=icon,seal=seal,lock=lock}
	end
	-- (DESIGN 15/11) the ultimate: the tall red scroll; dark while the gauge
	-- fills it from the bottom, red and READY once full, its key on top.
	do
		local box=frame(self.hud,UDim2.new(1,-TAG.margin-5*TAG.step-TAG.ultW,1,-(TAG.margin+TAG.ultH)),UDim2.fromOffset(TAG.ultW,TAG.ultH),UI.CHAR,0)
		box.Rotation=3;box.ClipsDescendants=false
		local edge=create("UIStroke",box,{Color=MANGA.ink,Thickness=2.5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		frame(box,UDim2.new(.5,-1,0,-12),UDim2.fromOffset(2,12),MANGA.ink,0)
		local fill=frame(box,UDim2.fromScale(0,1),UDim2.fromScale(1,0),MANGA.red,0)
		fill.AnchorPoint=Vector2.new(0,1)
		local line=frame(box,UDim2.fromOffset(7,7),UDim2.new(1,-14,1,-14),MANGA.cream,1)
		create("UIStroke",line,{Color=MANGA.cream,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		local seal=frame(box,UDim2.new(.5,-18,0,12),UDim2.fromOffset(36,36),MANGA.cream,0)
		corner(seal,18)
		local key=text(seal,"",UDim2.fromScale(0,0),UDim2.fromScale(1,1),18,MANGA.ink,STRONG_FONT,Enum.TextXAlignment.Center)
		key.TextScaled=true;create("UITextSizeConstraint",key,{MaxTextSize=18})
		local icon=create("ImageLabel",box,{Name="Pictogram",BackgroundTransparency=1,BorderSizePixel=0,Position=UDim2.new(.5,-30,0,62),Size=UDim2.fromOffset(60,60),ImageColor3=MANGA.cream,Image=UIAssets.id("icon_flash") or "",Visible=UIAssets.id("icon_flash")~=nil})
		local head=text(box,"ULTIMATE",UDim2.fromOffset(6,64),UDim2.new(1,-12,0,20),16,MANGA.cream,STRONG_FONT,Enum.TextXAlignment.Center)
		head.Visible=not icon.Visible
		local ready=text(box,"",UDim2.fromOffset(4,TAG.ultH-46),UDim2.new(1,-8,0,34),26,MANGA.cream,TITLE_FONT,Enum.TextXAlignment.Center)
		create("UIStroke",ready,{Color=MANGA.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
		local top=(box.ZIndex or 1)+1
		for _,g in {fill,head,ready,seal,icon,line} do g.ZIndex=top end
		key.ZIndex=top+1
		self.ultimateScroll={box=box,fill=fill,head=head,ready=ready,seal=seal,key=key,edge=edge,icon=icon}
	end
	-- (05/11, user on the pad) "R1 + □" did not fit the 28 px seal: on a pad
	-- each seal shows its face button and the row is prefixed by the R1 it
	-- needs, lit while R1 is held.
	self.jutsuCaption=text(self.hud,"R1 +",UDim2.new(1,-80,1,-74),UDim2.fromOffset(52,40),22,palette.paper,TITLE_FONT,Enum.TextXAlignment.Right)
	self.jutsuCaption.Visible=false
	-- (DEC-032) The hand-seal jutsu: a slip above the jutsu cards (the two
	-- seals, the name, the cooldown), lit while the seals are being woven; the
	-- seals woven so far are stamped in the middle of the screen.
	self.sealPanel=frame(self.hud,UDim2.new(1,-344,1,-268),UDim2.fromOffset(320,172),Color3.fromRGB(22,19,26),.35)
	corner(self.sealPanel,8)
	create("UIStroke",self.sealPanel,{Color=palette.paper,Thickness=1.5,Transparency=.75,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.sealHead=text(self.sealPanel,"HAND SEALS",UDim2.fromOffset(10,4),UDim2.fromOffset(300,22),16,palette.gold,TITLE_FONT)
	self.sealRows={}
	for i=1,5 do
		local row=text(self.sealPanel,"",UDim2.fromOffset(10,27+(i-1)*28),UDim2.fromOffset(300,24),15,palette.paper,BODY_FONT)
		row.TextScaled=true;create("UITextSizeConstraint",row,{MaxTextSize=15})
		self.sealRows[i]=row
	end
	-- (passe commune 4) under the fighters' feet, not across their bodies
	self.sealWeave=text(self.hud,"",UDim2.new(.5,-260,1,-UI.COACH_BOTTOM-150),UDim2.fromOffset(520,64),44,palette.paper,BODY_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.sealWeave,{Color=palette.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- The control sheet (first seconds of a duel, and the tutorial): bottom
	-- left over the status line, clear of the jutsu cards.
	self.help=text(self.hud,Controls.Help,UDim2.new(0,24,1,-104),UDim2.fromOffset(700,36),12,palette.paper,BODY_FONT)
	self.help.TextScaled=true;create("UITextSizeConstraint",self.help,{MaxTextSize=12})
	create("UIStroke",self.help,{Color=palette.ink,Thickness=1,Transparency=.3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.grammar=text(self.hud,Controls.Grammar,UDim2.new(0,24,1,-126),UDim2.fromOffset(700,18),12,Color3.fromRGB(230,200,140),BODY_FONT)
	self.grammar.TextScaled=true;create("UITextSizeConstraint",self.grammar,{MaxTextSize=12})
	create("UIStroke",self.grammar,{Color=palette.ink,Thickness=1,Transparency=.3,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- (23/12, the playtest F57: « T — AWAKEN minuscule, doré, au milieu de
	-- l'écran ») the key to press now: as large as the cue over it
	self.hint=text(self.hud,"",UDim2.new(.5,-320,0,170),UDim2.fromOffset(640,38),28,palette.gold,TITLE_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.hint,{Color=palette.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	-- (23/12, seen in Studio: stamped across the loser's face in the last blow's close
	-- shot) under their faces, over their chests
	self.ko=text(self.hud,"K.O.",UDim2.new(.5,-300,UI.KO_AT,0),UDim2.fromOffset(600,130),120,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.ko,{Color=palette.red,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.ko.Visible=false
	-- ---------------------------------------------------------------- intro
	-- (Partie 1 feedback) The names sit at the bottom edge and the round title
	-- at the top, like a fighting game's entrance: the middle of the screen is
	-- left to the close-up of each fighter's pose (Camera intro shots).
	self.intro=frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,1)
	-- (23/12, seen at a phone's size: they ended square at the notch) their ground is on
	-- the glass (UI:introBands), their words here
	self.introLeft=frame(self.intro,UDim2.new(0,0,1,-118),UDim2.new(.5,0,0,110),CARD,if self.glass then 1 else .08)
	self.introRight=frame(self.intro,UDim2.new(.5,0,1,-118),UDim2.new(.5,0,0,110),CARD,if self.glass then 1 else .08)
	if self.glass then
		self.introGround={}
		for i,x in {0,.5} do self.introGround[i]=frame(self.glass,UDim2.new(x,0,1,-118),UDim2.new(.5,0,0,110),CARD,.08);self.introGround[i].Visible=false end
	end
	-- The house brush line along the top of both bands.
	for _,band in self.introGround or {self.introLeft,self.introRight} do frame(band,UDim2.fromOffset(0,0),UDim2.new(1,0,0,5),palette.red,0) end
	-- (23/12, the playtest: a long name ran under the VS) each name stops 90 px
	-- short of the middle
	self.introLeftName=text(self.introLeft,"",UDim2.new(0,40,0,6),UDim2.new(1,-140,0,64),64,palette.paper,TITLE_FONT)
	inkTitle(self.introLeftName)
	-- (23/11, A06: the name cut at a round's start) one line, shrunk to fit
	self.introLeftName.TextWrapped=false;self.introLeftName.TextScaled=true
	create("UITextSizeConstraint",self.introLeftName,{MaxTextSize=64,MinTextSize=18})
	self.introLeftTitle=text(self.introLeft,"",UDim2.new(0,42,0,70),UDim2.new(1,-80,0,26),18,palette.muted)
	self.introRightName=text(self.introRight,"",UDim2.new(0,100,0,6),UDim2.new(1,-140,0,64),64,palette.paper,TITLE_FONT,Enum.TextXAlignment.Right)
	inkTitle(self.introRightName)
	-- (23/11, A06: the name cut at a round's start) one line, shrunk to fit
	self.introRightName.TextWrapped=false;self.introRightName.TextScaled=true
	create("UITextSizeConstraint",self.introRightName,{MaxTextSize=64,MinTextSize=18})
	self.introRightTitle=text(self.introRight,"",UDim2.new(0,40,0,70),UDim2.new(1,-82,0,26),18,palette.muted,BODY_FONT,Enum.TextXAlignment.Right)
	-- The menu's VS: paper capitals in an ink outline, tilted like the stroke.
	self.introVs=text(self.intro,"VS",UDim2.new(.5,-80,1,-118),UDim2.fromOffset(160,104),96,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	self.introVs.Rotation=-9
	create("UIStroke",self.introVs,{Color=palette.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.introRound=text(self.intro,"",UDim2.new(.5,-400,0,70),UDim2.fromOffset(800,40),30,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	inkTitle(self.introRound)
	self.introBegin=text(self.intro,"",UDim2.new(.5,-400,.38,-60),UDim2.fromOffset(800,120),120,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.introBegin,{Color=palette.red,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.intro.Visible=false
	-- --------------------------------------------------------------- result
	-- (DESIGN 19/11, plan § 2 and § 4: « après un duel, on voit mal ce qu'on
	-- a gagné ») The result is a page of the manga: the verdict on a band of
	-- ink (red for a win), a stamp beside it (WIN / LOSS, no kanji), then
	-- WHAT YOU EARNED: the Ryō (the day's first win doubled says so), the
	-- kit's mastery bar with this duel's share in red, and what comes next:
	-- the next tree point, the masters who want to meet you. Then two big
	-- buttons (at least 44 px on a phone: the card fits the window).
	self.result=frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),MANGA.ink,.35)
	local RW,RH=720,UI.RESULT_FULL
	local resultBox=frame(self.result,UDim2.fromScale(.5,.5),UDim2.fromOffset(RW,RH),MANGA.paper,0)
	resultBox.AnchorPoint=Vector2.new(.5,.5)
	create("UIStroke",resultBox,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.resultBox=resultBox
	self.resultScale=create("UIScale",resultBox,{Scale=1})
	self.resultFit=1
	-- (23/12, the playtest F08: « la carte VICTORY cache complètement le
	-- ninja ») in a wide window the page stands on the right, and the winner is
	-- filmed on the left (Client/Camera, Camera.winnerShot); a tall one keeps it
	-- in the middle, over its veil
	local function fitResult()
		local place=UI.resultPlace(workspace.CurrentCamera.ViewportSize)
		self.resultFit=place.scale
		self.resultScale.Scale=self.resultFit
		resultBox.AnchorPoint=place.anchor;resultBox.Position=place.at
		self.result.BackgroundTransparency=place.veil
		if self.ending then self.ending:veil() end
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitResult);fitResult()
	self.resultBand=frame(resultBox,UDim2.fromOffset(-8,22),UDim2.new(1,16,0,96),MANGA.ink,0)
	self.resultBand.Rotation=-1
	self.resultTitle=text(self.resultBand,"",UDim2.fromOffset(28,4),UDim2.new(1,-200,1,-8),72,MANGA.cream,TITLE_FONT,Enum.TextXAlignment.Left)
	self.resultTitle.TextScaled=true;create("UITextSizeConstraint",self.resultTitle,{MaxTextSize=72})
	-- the stamp: a red ring and a word (the stamp image once imported)
	self.resultSeal=text(resultBox,"",UDim2.fromOffset(RW-170,4),UDim2.fromOffset(132,132),40,MANGA.red,TITLE_FONT,Enum.TextXAlignment.Center)
	self.resultSeal.BackgroundColor3=MANGA.paper;self.resultSeal.BackgroundTransparency=0;self.resultSeal.Rotation=-12;corner(self.resultSeal,66)
	-- (23/12, seen: on ink its word was hardly read) paper and red, as a seal is
	self.resultSeal:SetAttribute("OwnColors",true)
	create("UIStroke",self.resultSeal,{Color=MANGA.red,Thickness=6,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.resultSealScale=create("UIScale",self.resultSeal,{Scale=1})
	self.resultName=text(resultBox,"",UDim2.fromOffset(30,132),UDim2.new(1,-60,0,32),28,MANGA.ink,STRONG_FONT,Enum.TextXAlignment.Center)
	self.resultNote=text(resultBox,"",UDim2.fromOffset(40,166),UDim2.new(1,-80,0,52),21,MANGA.brown,VOICE_FONT,Enum.TextXAlignment.Center)
	-- WHAT YOU EARNED
	local gains=frame(resultBox,UDim2.fromOffset(30,226),UDim2.new(1,-60,0,206),MANGA.cream,0)
	create("UIStroke",gains,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.resultGains=gains
	self.resultGainsHead=text(gains,"WHAT YOU EARNED",UDim2.fromOffset(18,9),UDim2.fromOffset(400,24),20,MANGA.red,STRONG_FONT)
	self.resultRyo=text(gains,"",UDim2.fromOffset(18,34),UDim2.fromOffset(300,50),46,MANGA.ink,TITLE_FONT)
	-- (23/12, the playtest: « HE GOT AWAY AGAIN, WITH YOUR RY… ») the whole
	-- sentence, smaller when it is long; the row to its end when nothing is
	-- beside it (UI:resultEarned)
	self.resultRyo.TextScaled=true
	create("UITextSizeConstraint",self.resultRyo,{MaxTextSize=46,MinTextSize=18})
	-- (23/11, DEV) the multiplier as the rule says it (Shared/Shop: ×3 since step 5)
	local okS,ShopRules=pcall(require,Shared.Shop)
	local firstWinX=okS and ShopRules.Ryo and ShopRules.Ryo.FirstWinOfDay or 3
	self.firstWinX=firstWinX
	self.resultFirstWin=text(gains,"FIRST WIN OF THE DAY  ×"..tostring(firstWinX),UDim2.new(1,-318,0,42),UDim2.fromOffset(300,36),20,MANGA.cream,STRONG_FONT,Enum.TextXAlignment.Center)
	self.resultFirstWin.BackgroundColor3=MANGA.red;self.resultFirstWin.BackgroundTransparency=0;self.resultFirstWin.Rotation=2
	self.resultKit=text(gains,"",UDim2.fromOffset(18,92),UDim2.new(1,-120,0,24),20,MANGA.ink,STRONG_FONT)
	self.resultGain=text(gains,"",UDim2.new(1,-118,0,92),UDim2.fromOffset(100,24),24,MANGA.red,TITLE_FONT,Enum.TextXAlignment.Right)
	-- (23/12) its empty part seen on the ink card (Client/InkSkin.WELL)
	local bar=frame(gains,UDim2.fromOffset(18,120),UDim2.new(1,-36,0,24),Color3.fromRGB(70,60,56),0)
	self.resultBarBefore=frame(bar,UDim2.fromOffset(3,3),UDim2.new(0,0,1,-6),MANGA.paper,0)
	self.resultBarGain=frame(bar,UDim2.fromOffset(3,3),UDim2.new(0,0,1,-6),MANGA.red,0)
	self.resultBar=bar
	self.resultNext=text(gains,"",UDim2.fromOffset(18,152),UDim2.new(1,-36,0,46),19,MANGA.mid,BODY_FONT)
	-- (19/11, DEV 5) with all it can say it may need three lines: smaller, never cut
	self.resultNext.TextWrapped=true;self.resultNext.TextScaled=true
	-- (23/12, seen at a phone's size: six lines at 12, the last one on the buttons)
	create("UITextSizeConstraint",self.resultNext,{MaxTextSize=22,MinTextSize=10})
	self.resultNext.RichText=true
	-- (DESIGN 20/11, step 1) the rank: its emblem and its line (rating, this
	-- duel's change, what is left to the next rank). Shown when the server
	-- sends `rank` with the result.
	-- (24/12, DEC-070) A ranked duel is about the rank: its row comes first, over
	-- what he earned: the emblem, the points and what the duel moved, the way to the
	-- next rank filling, who he went past.
	self.resultRankRow=frame(resultBox,UDim2.fromOffset(30,UI.RANK_ROW.y),UDim2.new(1,-60,0,UI.RANK_ROW.h),MANGA.ink,0)
	create("UIStroke",self.resultRankRow,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.resultRank=text(self.resultRankRow,"",UDim2.fromOffset(92,4),UDim2.new(1,-262,0,34),30,MANGA.cream,TITLE_FONT)
	self.resultRank.TextScaled=true;create("UITextSizeConstraint",self.resultRank,{MaxTextSize=30})
	self.resultDelta=text(self.resultRankRow,"",UDim2.new(1,-168,0,4),UDim2.fromOffset(150,34),30,palette.gold,TITLE_FONT,Enum.TextXAlignment.Right)
	local way=frame(self.resultRankRow,UDim2.fromOffset(92,42),UDim2.new(1,-110,0,12),Color3.fromRGB(70,60,56),0)
	corner(way,6)
	self.resultWay=frame(way,UDim2.fromOffset(0,0),UDim2.fromScale(0,1),palette.gold,0);corner(self.resultWay,6)
	self.resultRankSub=text(self.resultRankRow,"",UDim2.fromOffset(92,56),UDim2.new(1,-110,0,24),18,MANGA.cream,STRONG_FONT)
	self.resultRankSub.TextScaled=true;create("UITextSizeConstraint",self.resultRankSub,{MaxTextSize=18,MinTextSize=10})
	self.resultRankRow.Visible=false
	-- (Beta loop) the one-line summary stays for the tests and the logs
	self.resultProgress=text(resultBox,"",UDim2.fromOffset(30,0),UDim2.fromOffset(10,10),15,MANGA.ink,STRONG_FONT)
	self.resultProgress.Visible=false
	-- In a tournament the card continues the bracket instead of a rematch.
	self.rematchButton=button(resultBox,"REMATCH",UDim2.fromOffset(30,RH-112),UDim2.fromOffset(318,80),function() self:endAgain() end,MANGA.red)
	self.rosterButton=button(resultBox,"RETURN TO THE ROSTER",UDim2.fromOffset(RW-348,RH-112),UDim2.fromOffset(318,80),function() self:endLeave() end,MANGA.ink)
	-- what the two of them do, for a press and for his keys (UI:endKey)
	self.endAgain=function()
		if self.otherGone then return end
		if self.cupAgain then send("CupStart",{player=self.cupAgain})
		elseif self.nextRival then send("Rival",{id=self.nextRival})
		else send(if self.inCup then "CupBracket" else "Rematch") end
	end
	self.endLeave=function() send(if self.inCup then "CupLeave" else "Selection") end
	game:GetService("UserInputService").InputBegan:Connect(function(input,taken) pcall(self.endKey,self,input,taken) end)
	for _,bt in {self.rematchButton,self.rosterButton} do
		bt.TextColor3=MANGA.cream;bt.TextScaled=true;bt.TextWrapped=true
		create("UITextSizeConstraint",bt,{MaxTextSize=30})
		create("UIPadding",bt,{PaddingLeft=UDim.new(0,12),PaddingRight=UDim.new(0,12)})
		create("UIStroke",bt,{Color=MANGA.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	end
	-- ------------------------------------------------------------ controls
	-- (User 03/11: "the keys should be in a menu rather than on the screen
	-- all the time".) TAB (pad: START) opens the controls sheet over any
	-- screen: the moves grouped by what they are for, then the fighter's own
	-- strings and jutsu. A small chip on the HUD and a button on the roster say
	-- where it is; nothing else lists keys during a fight.
	-- (23/12: Client/ControlsSheet, for the device in hand; a phone opens it from
	-- the settings)
	self.controlsSheet=require(script.Parent.ControlsSheet).new(UI.kit,self.gui,{
		-- (27/12) « Back » is one step back: the settings, when he came from there; Tab goes out at once
		close=function()
			if not self:controlsShown() then return end
			local from=self.fromSettings
			self:toggleControls()
			if from and self.settings then self.settings:show(self.settings.where) end
		end,
		-- (B1 lot 3, B0 defect 8) EFFECTS FULL / LOW: fewer particles, no screen
		-- tint, a calmer lens (lighter phones; a duel judged with and without).
		effects=function()
			local low=not (FXKit and FXKit.calm)
			self:calm(low)
			return if low then "EFFECTS: LOW" else "EFFECTS: FULL"
		end})
	self.controls=self.controlsSheet.root
	-- The HUD chip that says where the sheet is.
	-- (23/12, the playtest F10: too small to be read, in an empty band)
	self.controlsChip=text(self.hud,"",UDim2.new(0,24,1,-60),UDim2.fromOffset(172,36),22,palette.paper,TITLE_FONT)
	self.controlsChip.BackgroundColor3=Color3.fromRGB(16,14,19);self.controlsChip.BackgroundTransparency=.25;corner(self.controlsChip,6)
	create("UIPadding",self.controlsChip,{PaddingLeft=UDim.new(0,10)})
	pcall(function()
		UIS.InputBegan:Connect(function(input,processed)
			if processed then return end
			local code=input.KeyCode
			if code==Enum.KeyCode.Tab or code==Enum.KeyCode.ButtonStart then self:toggleControls()
			-- (27/12) B or N closes it as it closes the others, but in a fight, where they are his fingers'. Over the card of a
			-- duel's end it held those keys and did nothing with them: he could not go back to the street. (The DESIGN's page
			-- hears its own.)
			elseif (code==Enum.KeyCode.B or code==Enum.KeyCode.N or code==Enum.KeyCode.ButtonB) and self.lastPhase~="Duel" and self:controlsShown() and not self:takesKeys() then
				local K=require(script.Parent.PageKit)
				if K.free() then K.turned();self:toggleControls() end
			end
			-- (DESIGN 27/11, passe commune 4) H: a clean screen, for everyone
			if input.KeyCode==Enum.KeyCode.H then self:toggleClean() end
		end)
	end)
	-- ---------------------------------------------------------------- wipe
	-- Between screens an ink brush stroke sweeps across (UI:wipe), the same
	-- angle as the menu's stroke, its leading edge vermilion.
	-- (23/12, on a phone the stroke stopped at the notch) on the glass, over the HUD
	self.wipe=frame(Glass.sheet(self.gui,"NinjaDuelWipe",1) or self.gui,UDim2.fromScale(-1.6,.5),UDim2.fromScale(1.6,3),Color3.fromRGB(10,9,12),0)
	self.wipe.AnchorPoint=Vector2.new(.5,.5);self.wipe.Rotation=-9;self.wipe.ZIndex=60;self.wipe.Visible=false
	local edge=frame(self.wipe,UDim2.new(1,-10,0,0),UDim2.new(0,14,1,0),palette.red,0);edge.ZIndex=61
	-- ---------------------------------------------------------- online queue
	self.queue=frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.ink,.25)
	local queueBox=inkCard(frame(self.queue,UDim2.new(.5,-300,.5,-150),UDim2.fromOffset(600,300),CARD,0))
	self.queueTitle=text(queueBox,"",UDim2.fromOffset(30,18),UDim2.fromOffset(540,56),48,palette.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	inkTitle(self.queueTitle)
	self.queueCode=text(queueBox,"",UDim2.fromOffset(30,80),UDim2.fromOffset(540,70),72,palette.gold,TITLE_FONT,Enum.TextXAlignment.Center)
	self.queueNote=text(queueBox,"",UDim2.fromOffset(30,154),UDim2.fromOffset(540,44),15,palette.muted,BODY_FONT,Enum.TextXAlignment.Center)
	self.cancelButton=button(queueBox,"CANCEL",UDim2.fromOffset(30,222),UDim2.fromOffset(540,52),function() send("Cancel") end)
	self.queue.Visible=false
	-- The genjutsu image carries no label: the world shows it (Presentation:illusion).
	-- (UI review 04/11, finding 7; seen in Studio v37) at the centre (84) it hid
	-- the inner ends of both health bars, under them (160) the partner's head:
	-- on the left, under the player's own plate, the middle stays the fight's.
	self.tutorialPanel=inkCard(frame(self.hud,UDim2.new(0,24,0,170),UDim2.fromOffset(520,90),CARD,0),10)
	self.tutorialTitle=text(self.tutorialPanel,"",UDim2.fromOffset(16,9),UDim2.fromOffset(490,30),24,palette.paper,TITLE_FONT)
	self.tutorialPrompt=text(self.tutorialPanel,"",UDim2.fromOffset(16,40),UDim2.fromOffset(490,40),14,palette.muted)
	-- (DESIGN 21/11, step 3: the first combat's coach, Server/Coach) one
	-- prompt at a time, near the fight: under the two fighters, a manga
	-- caption — the key on a paper keycap, what to do in the title font on an
	-- ink band, a red brush stroke under it. Done: a red « NICE! » stamp, and
	-- it goes. The line comes from the CM (Server/Coach, FirstMinute.Touch).
	-- (DESIGN 27/11, passe commune 4: « en duel, rien au centre ni sur les
	-- corps ») at the bottom centre (the jutsu row is on the right), under the fighters
	local coach=frame(self.hud,UDim2.new(.5,0,1,-UI.COACH_BOTTOM),UDim2.fromOffset(560,78),MANGA.ink,0)
	coach.AnchorPoint=Vector2.new(.5,1);coach.Rotation=0;coach.Visible=false;coach.ZIndex=40;coach.Name="Coach"
	self.coachScale=create("UIScale",coach,{Scale=1})
	local brush=frame(coach,UDim2.new(.12,0,1,2),UDim2.new(.76,0,0,8),MANGA.red,0);brush.ZIndex=39;corner(brush,4)
	local cap=frame(coach,UDim2.fromOffset(14,12),UDim2.fromOffset(150,62),MANGA.paper,0);cap.ZIndex=41
	create("UIStroke",cap,{Color=MANGA.red,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	corner(cap,6)
	self.coachKey=text(cap,"",UDim2.fromOffset(6,4),UDim2.new(1,-12,1,-8),30,MANGA.ink,TITLE_FONT,Enum.TextXAlignment.Center)
	self.coachKey.TextScaled=true;self.coachKey.ZIndex=42
	create("UITextSizeConstraint",self.coachKey,{MaxTextSize=30,MinTextSize=12})
	self.coachCap=cap
	self.coachTitle=text(coach,"",UDim2.fromOffset(178,8),UDim2.new(1,-192,1,-16),40,MANGA.paper,TITLE_FONT)
	self.coachTitle.TextScaled=true;self.coachTitle.ZIndex=41
	create("UITextSizeConstraint",self.coachTitle,{MaxTextSize=40,MinTextSize=16})
	self.coachDone=text(coach,"NICE!",UDim2.new(1,-150,0,-26),UDim2.fromOffset(150,56),40,MANGA.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	self.coachDone.BackgroundTransparency=0;self.coachDone.BackgroundColor3=MANGA.red;self.coachDone.Rotation=8;self.coachDone.ZIndex=44;self.coachDone.Visible=false
	create("UIStroke",self.coachDone,{Color=MANGA.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.coach=coach
	self.coachShadow=shadow(coach)
	self.coachStep=text(coach,"",UDim2.fromOffset(14,-30),UDim2.fromOffset(420,24),18,MANGA.paper,TITLE_FONT)
	create("UIStroke",self.coachStep,{Color=MANGA.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.coachSkip=text(coach,"",UDim2.new(0,14,1,10),UDim2.new(1,-28,0,20),15,MANGA.paper,STRONG_FONT or BODY_FONT,Enum.TextXAlignment.Center)
	create("UIStroke",self.coachSkip,{Color=MANGA.ink,Thickness=2,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	GuiService.AutoSelectGuiEnabled=true
	-- HUD scale follows the viewport so plates and slots never leave the screen.
	local function fitHud()
		local size=workspace.CurrentCamera.ViewportSize
		local s=UI.hudFit(size)
		-- Studio capture aid (see Camera): shrink the HUD into the visible region.
		if game:GetService("RunService"):IsStudio() and workspace:GetAttribute("NinjaDuelCaptureShift") then s*=.66 end
		hudScale.Scale=s
		self.hudK=s
		-- A UIScale also shrinks the frame it scales: size the HUD up by the
		-- same factor so its bottom row sits at the bottom of the screen (the
		-- slots and help used to float mid-screen on a small viewport).
		self.hud.Size=UDim2.fromScale(1/s,1/s)
		-- (Studio 03/11) The player's plate starts after Roblox's own buttons
		-- in the top-left corner (they covered his medallion and name).
		local inset=0
		pcall(function() inset=GuiService.TopbarInset.Min.X end)
		local left=math.max(20,(inset+8)/s)
		local span,middle=UI.bars(size.X/s,left)
		if self.hp and self.hp.box then self.hp.box.Position=UDim2.fromOffset(left,16);self.hp.box.Size=UDim2.fromOffset(span,124) end
		if self.enemy and self.enemy.box then self.enemy.box.Size=UDim2.fromOffset(span,124) end
		if self.round then self.round.Position=UDim2.fromOffset(middle-UI.ROUND_W/2,18) end
		for _,p in {self.hp,self.enemy} do if p.subLabel then p.subLabel.TextSize=math.clamp(math.ceil(12/s),16,20) end end
		-- (23/12, seen at a phone's size: why a button did nothing, in letters of 8 px)
		if self.channel then
			self.channel.TextSize=UI.whisper(s);self.channel.Size=UDim2.fromOffset(500,self.channel.TextSize+6)
		end
		-- (and K.O. on the body it was said of: under it there, the middle is free)
		if self.ko then self.ko.Position=UDim2.new(.5,-300,if isPhone(size) then UI.KO_PHONE else UI.KO_AT,0) end
		self.hudWide=size.X/s
	end
	workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fitHud);fitHud()
	pcall(function() GuiService:GetPropertyChangedSignal("TopbarInset"):Connect(fitHud) end)
	self:refreshSelection(); self:render({phase="Selection"})
	return self
end
function UI:refreshSelection()
	-- (27/12) two players choose on the DESIGN's page (Client/PickInk): the roster is not on the screen, nobody steps onto its stage
	if self.picking and self.chooser and self.chooser:shown() then return end
	-- During an online pick the right stage shows the opponent's live choice.
	local other=if self.picking and Fighters[self.opponentPick or ""] then self.opponentPick else self.bot
	if self.picking then self.side="player" end
	for id,t in self.tablets or {} do
		t.mine,t.theirs=id==self.player,id==other
		local picked=t.mine or t.theirs
		t.edge.Color=if t.mine then palette.red elseif t.theirs then palette.paper else t.accent
		t.edge.Thickness=if picked then 3 else 1.5
		t.edge.Transparency=if picked then 0 else .45
		t.seal.Text=if t.mine and t.theirs then "YOU • CPU" elseif t.mine then "YOU" elseif t.theirs then (if self.picking then "P2" else "CPU") else ""
		t.seal.BackgroundColor3=if t.mine then palette.red else palette.paper
		t.seal.TextColor3=if t.mine then palette.paper else palette.ink
		t.seal.BackgroundTransparency=if picked then 0 else 1
		t.tablet.BackgroundColor3=if picked then Color3.fromRGB(44,38,48) else Color3.fromRGB(22,19,25)
		-- (Beta loop) a kit not learned yet is dimmed and tagged; a learned one
		-- shows its mastery.
		local kit=MastersView.tablet(self.kits,id)
		t.label.TextTransparency=if kit.locked then .5 else 0
		if t.bar then
			t.bar.Visible=(kit.progress or 0)>0
			t.bar.Size=UDim2.new(kit.progress or 0,if kit.progress then -6 else 0,0,3)
		end
		-- (OUTILLEUR 27/11) YOU on a locked kit still says it is locked
		if t.mine and kit.locked and kit.tag~="" then t.seal.Text=(if t.theirs then "YOU • CPU" else "YOU").."  •  "..kit.tag end
		if not picked and kit.tag~="" then
			local bright=kit.status=="master" or kit.status=="starter"
			t.seal.Text=kit.tag
			t.seal.BackgroundTransparency=0
			t.seal.BackgroundColor3=if bright then palette.gold else Color3.fromRGB(44,40,48)
			t.seal.TextColor3=if bright then palette.ink else palette.muted
		end
		self:liftTablet(t)
	end
	local p,o=Fighters[self.player],Fighters[other]
	for side,id in {player=self.player,bot=other} do
		local st=self.stages and self.stages[side]
		local def=Fighters[id]
		if st and def then
			st.name.Text=KitTexts.fullName(id)
			st.name.TextColor3=accentOf(def):Lerp(palette.paper,.3)
			st.sub.Text=KitTexts.sub(id)
			-- (DEC-043) a prodigy's stage says why a player picks him (the CM's sheet)
			st.note.Text=(KitTexts.of(id) or {}).why or def.Description or ""
			-- (Beta loop) your stage says where this kit stands on your path.
			if side=="player" and self.kits and not self.picking then
				local act=MastersView.action(self.kits,id)
				if act.note then st.note.Text=act.note end
			end
			st.choosing.Visible=self.side==side and not self.picking
			local accent=accentOf(def)
			st.underline.BackgroundColor3=accent
			st.tag.BackgroundColor3=if self.side==side and not self.picking then palette.gold else palette.paper
			local model=self.portraits and self.portraits:FindFirstChild(id)
			if model and st.shown~=id and #model:GetDescendants()>=(model:GetAttribute("Descendants") or 0) then
				local first=st.shown==nil
				st.shown=id
				if self.menuStage then pcall(self.menuStage.show,self.menuStage,side,model,accent,not first) end
				if not first then self:enterStage(st) end
			end
		end
	end
	self.matchup.Text=KitTexts.name(self.player).."  VS  "..KitTexts.name(other)
	-- (Beta loop) the stage button says what it will do with this kit.
	if not self.picking and self.startButton then
		local act=MastersView.action(self.kits,self.player)
		self.startButton.Text=act.label or (if self.simple then "PLAY" else "ENTER THE STAGE")
	end
	if self.buyButton then
		local act=MastersView.action(self.kits,self.player)
		local roster=not self.picking and (self.lastLobby==nil or self.lastLobby.phase=="Selection")
		self.buyButton.Visible=act.product~=nil and roster
		-- (DEC-038) A learned kit with a tree: its points and nodes.
		local tree=self.kits and self.kits.trees and self.kits.trees[self.player]
		if self.treeButton then
			self.treeButton.Visible=tree~=nil and roster and not self.buyButton.Visible
			if tree then self.treeButton.Text=if (tree.free or 0)>0 then "SKILL TREE  •  "..tree.free.." POINTS" else "SKILL TREE" end
		end
	end
	self.routeNote.Text=if p.Routes then KitTexts.name(self.player).." STRINGS  "..Controls.localize(p.Routes) else ""
end
-- The calm screen (the controls' sheet, the settings): fewer sparks, no tint, a lens that keeps still.
function UI:calm(low:boolean)
	if FXKit then FXKit.setLow(low) end
	if self.onEffects then self.onEffects(low) end
end
-- The controls sheet (Client/ControlsSheet): opened over any screen, built for the
-- device in hand ("keys", "pad", "touch") and the fighter being played.
function UI:buildControls(device)
	-- The fighter in play (on the roster: the one picked): his strings, his jutsu.
	local h=self.lastHuman
	-- (Audit 04/11) his own fighter: in his own duel the one he plays, else
	-- the one picked (a watched match or the bracket showed someone else's).
	local own=h~=nil and not self.lastSpectate and (self.lastPhaseSeen=="Duel" or self.lastPhaseSeen=="Result")
	-- (23/12, seen in Studio: « THE LOUDMOUTH » on the page of one who plays THE HARD
	-- WORKER) in the village: the kit he walks with (Client/HubClient)
	local walks=if not own and not self.selection.Visible and self.walkKit then self.walkKit() else nil
	local id=walks or (if self.selection.Visible or not own then self.player else h.fighterId)
	self.controlsSheet:show(device,id,Fighters[id or ""],MoveGraphs[id or ""] or {})
end
function UI:controlsShown():boolean return self.controlsSheet~=nil and self.controlsSheet:shown() end
-- (27/12) A page of the DESIGN's takes his keys, over a duel too (Client/Input:leave).
function UI:takesKeys():boolean local page=self.controlsSheet and self.controlsSheet.page;return page~=nil and page~=false and page:shown() end
-- (DEC-032) The seal slip. (04/11, user: « une 2e page de jutsu ») The seal
-- jutsu are a second page of the four jutsu keys: keyboard C held + 1-5, pad
-- L2 + R1 held + □ △ ○ × (D-pad ↑ for a fifth; 05/11: it was R1 + L1, which
-- is the ultimate alone now). The slip lights up while the page is held; the
-- signs themselves are woven by the cast.
local function pageHeld(pad,flag)
	-- (Audit 04/11) The client's own page state (Input:sealPage) when it is
	-- sent; else the pad's L2 + R1 read here.
	if flag~=nil then return flag==true end
	local ok,held=pcall(function()
		if pad then
			local pressed={}
			for _,input in UIS:GetGamepadState(Enum.UserInputType.Gamepad1) do
				if input.UserInputState==Enum.UserInputState.Begin or input.Position.Z>.5 then pressed[input.KeyCode]=true end
			end
			return pressed[Controls.Gamepad.Modifier]==true and pressed[Controls.Gamepad.Chakra]==true
		end
		return UIS:IsKeyDown(Controls.Keyboard.WallDetach)
	end)
	return ok and held==true
end
function UI:sealHud(h,pad,page)
	local def=Fighters[h.fighterId or ""]
	local list=def and def.SealJutsu
	if not list then self.sealPanel.Visible=false;self.sealWeave.Text="";return end
	local held=not h.wall and pageHeld(pad,page)
	-- (HUD v3: « l'aide des mudras » retirée du combat) the list shows while
	-- the seal page is held, to weave; at rest the Controls sheet (Tab) has it
	self.sealPanel.Visible=held
	local key=if pad then Controls.PadFace else {"1","2","3","4","5"}
	self.sealHead.Text="HAND SEALS  •  "..(if pad then Controls.padText("HOLD L2 + R1") else "HOLD "..(Controls.KeyLabel.WallDetach or "C"))
	self.sealPanel.BackgroundTransparency=if held then .02 else .35
	local sealed=(h.sealed or 0)>0
	for i,row in self.sealRows do
		local spec=list[i]
		row.Visible=spec~=nil
		if spec then
			local state=h.sealReady and h.sealReady[i]
			local remaining=state and state.remaining or 0
			local glyphs={}
			for _,v in spec.Signs do table.insert(glyphs,SealJutsu.Glyphs[v]) end
			local ready=remaining==0 and h.chakra>=spec.Cost and not sealed
			row.Text=key[i].."   "..Text.upper(spec.Name).."  "..table.concat(glyphs,"")..(if remaining>0 then string.format("   %.1fs",remaining) elseif h.chakra<spec.Cost then "   NEED CHAKRA" else "")
			row.TextColor3=if ready and held then palette.gold elseif ready then palette.paper else palette.muted
		end
	end
	self.sealWeave.Text=""
end
-- (27/11) A sheet open over the duel that needs the cursor: the controls,
-- the settings.
function UI:overDuel()
	if self:controlsShown() then return true end
	local ok,shown=pcall(function() return self.settings and self.settings:shown() end)
	return ok and shown==true
end
-- (27/11, the OUTILLEUR's human robot: Tab opened CONTROLS under the gate's
-- creation card) The controls' sheet opens over the duel or the village walk,
-- not over a page that holds the screen (the creation, the way in's cards).
function UI:controlsAllowed()
	local ok,creating=pcall(function() return self.creator and self.creator:shown() end)
	if ok and creating then return false end
	return true
end
function UI:toggleControls()
	local open=not self:controlsShown()
	if open and not self:controlsAllowed() then return end
	self.fromSettings=nil
	if open then
		local device="keys"
		pcall(function()
			local last=UIS:GetLastInputType()
			if Controls.isGamepad(last) then device="pad" elseif last==Enum.UserInputType.Touch or UIS.TouchEnabled and not UIS.KeyboardEnabled then device="touch" end
		end)
		self:buildControls(device)
	else self.controlsSheet:hide() end
	-- (the DESIGN's page finds its own place for a pad)
	if self.controlsSheet.page and self.controlsSheet.page:shown() then return end
	local close=self.controlsSheet.close
	if open then pcall(function() GuiService.SelectedObject=close end)
	elseif GuiService.SelectedObject==close then pcall(function() GuiService.SelectedObject=nil end) end
end
-- The ink stroke crosses the screen (0.5 s): the new screen is already under
-- it, uncovered by its trailing edge.
-- (26/12, the OUTILLEUR's N5: after a win the forest stood on the screen with nobody in it, the time Roblox
-- takes to make his body) `wait`: as long as it says true, the stroke stays over the screen, HOLD s at most.
UI.HOLD=2.5
function UI:sweep(wait)
	pcall(function()
		local w=self.wipe
		local mine=(self.sweeping or 0)+1
		self.sweeping=mine
		self.sweepHeld=if wait then mine else nil
		w.Visible=true
		w.Position=UDim2.fromScale(-.9,.5)
		local function off(time,way)
			local tween=Tween:Create(w,TweenInfo.new(time,Enum.EasingStyle.Quint,way),{Position=UDim2.fromScale(1.9,.5)})
			tween.Completed:Connect(function() if self.sweeping==mine then w.Visible=false end end)
			tween:Play()
		end
		if not wait then off(.55,Enum.EasingDirection.InOut) return end
		Tween:Create(w,TweenInfo.new(.2,Enum.EasingStyle.Quint,Enum.EasingDirection.Out),{Position=UDim2.fromScale(.5,.5)}):Play()
		task.spawn(function()
			local t0=os.clock()
			task.wait(.2)
			while self.sweeping==mine and os.clock()-t0<UI.HOLD and wait() do task.wait() end
			if self.sweeping~=mine then return end
			self.sweepHeld=nil
			task.wait(.1) -- (set on his place, the frame after)
			off(.34,Enum.EasingDirection.In)
		end)
	end)
end
-- (pure) Whether the screen waits for his body: he walks Konoha again, a duel behind him.
function UI.comesBack(last,phase,walks) return walks==true and phase=="Selection" and (last=="Duel" or last=="Result") end
-- His own body in Konoha (Server/Hub.enter), not come yet: not there, or not whole and dressed (Client/Arrive).
function UI.bodyless()
	local ok,there=pcall(function()
		local c=game:GetService("Players").LocalPlayer.Character
		return c~=nil and c.Parent~=nil and c:GetAttribute("NinjaHubBody")==true and c:FindFirstChild("HumanoidRootPart")~=nil and not require(script.Parent.Arrive).holds(c)
	end)
	return not (ok and there)
end
-- (01/01/2027, read on every frame in Studio: between the street and a fight he was gone a fifth of a second before the stroke came, then
-- the two bodies stood there in pieces under its first half) He changes bodies: the one he had is gone, the one he gets is not
-- there, or not whole, or not the one of the screen he is on (`duel`: the fight's, and the other one's too).
function UI.between(duel:boolean):boolean
	local ok,there=pcall(function()
		local c=game:GetService("Players").LocalPlayer.Character
		if c==nil or c.Parent==nil or c:FindFirstChild("HumanoidRootPart")==nil then return false end
		local Arrive=require(script.Parent.Arrive)
		if Arrive.holds(c) then return false end
		local duels=workspace:FindFirstChild("NinjaDuels")
		local fights=duels~=nil and c.Parent.Parent==duels
		if fights~=duel then return false end
		if fights then for _,other in c.Parent:GetChildren() do if Arrive.holds(other) then return false end end end
		return true
	end)
	return not (ok and there)
end
-- Whether the screen he is on now waits for a body of his: a duel's, or the village's. (A tournament's table, two players who
-- choose, a duel's own server after the fight: he has none there.)
function UI:bodyWaits():boolean
	local phase=self.lastPhase
	if phase=="Duel" or phase=="Result" then return UI.between(true) end
	if (phase=="Selection" or phase=="Queue") and self.walks==true and workspace:FindFirstChild("NinjaDuelHub")~=nil then return UI.between(false) end
	return false
end
-- His body has just been taken from the world (Client/Main): the stroke starts with it, over whatever he sees, until the next one.
function UI:bodyGone()
	if self.sweepHeld then return end
	self:sweep(function() return self:bodyWaits() end)
end
-- The result card drops in and the judges' seal is stamped on it.
function UI:stampResult()
	pcall(function()
		self.resultScale.Scale=1.12*(self.resultFit or 1)
		Tween:Create(self.resultScale,TweenInfo.new(.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out,0,false,.2),{Scale=self.resultFit or 1}):Play()
		self.resultSealScale.Scale=2.6
		Tween:Create(self.resultSealScale,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,.55),{Scale=1}):Play()
	end)
end
-- A roster tile under the pointer rises; a picked one stands higher.
function UI:liftTablet(t)
	local rise=if t.mine or t.theirs then 10 elseif t.hover then 6 else 0
	-- (OUTILLEUR 27/11) a longer seal (YOU • LOCKED) widens to the left
	local sw=if #t.seal.Text>9 then 112 else 48
	t.seal.Size=UDim2.fromOffset(sw,14)
	local ok=pcall(function()
		Tween:Create(t.tablet,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(t.x,t.y-rise)}):Play()
		Tween:Create(t.seal,TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Position=UDim2.fromOffset(t.x+t.w-sw-4,t.y-7-rise)}):Play()
	end)
	if not ok then t.tablet.Position=UDim2.fromOffset(t.x,t.y-rise) end
	t.glow.Size=UDim2.new(0,if t.mine or t.theirs then 10 elseif t.hover then 8 else 6,1,0)
	if t.label then t.label.TextColor3=if t.hover and not (t.mine or t.theirs) then palette.gold else palette.paper end
end
-- A new prodigy steps onto a stage: he slides in from the outer edge out of a
-- white flash, his name lands a beat later.
function UI:enterStage(st)
	pcall(function()
		st.flash.BackgroundTransparency=.55
		Tween:Create(st.flash,TweenInfo.new(.3,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
		st.nameScale.Scale=1.3
		Tween:Create(st.nameScale,TweenInfo.new(.3,Enum.EasingStyle.Back,Enum.EasingDirection.Out,0,false,.08),{Scale=1}):Play()
	end)
end
-- A tablet chosen for a stage (side "player" or "bot"). In an online pick
-- your stage is the only one you fill; the other is the opponent's choice.
function UI:pick(side,id)
	if not Fighters[id] or not table.find(Roster,id) then return end
	if self.picking then
		if side=="player" then self:choose(id) end
		return
	end
	if self.simple then side="player";self.side="player" end
	if side=="bot" then self.bot=id
	else
		self.player=id
		if self.simple then self.bot=FirstMinute.rival(id) or self.bot end
		if self.bot==id then
			local roster=Roster
			for i,other in roster do if other==id then self.bot=roster[i%#roster+1] break end end
		end
	end
	self:refreshSelection()
end
-- Online pick: your fighter changes until you confirm; the server echoes it.
function UI:choose(id)
	if self.onlineInfo and self.onlineInfo.ready then return end
	-- (OUTILLEUR 27/11) an online duel is fought with a kit he has: a locked
	-- one says so and is not taken
	if self.kits and self.kits.state=="ready" and MastersView.tablet(self.kits,id).locked then
		if self.notice then self.notice.Text=KitTexts.name(id).." IS LOCKED  •  AN ONLINE DUEL IS FOUGHT WITH A KIT YOU HAVE" end
		return
	end
	self.player=id;self:refreshSelection();self.send("Pick",{player=id})
end
-- (27/12, the DESIGN's V8) Before a duel between two players each says with whom: on his page (Client/PickInk), behind his switch;
-- off, or if it fails, the roster does. True while it is the page.
function UI:chooses(data):boolean
	local on=data.phase=="Pick" and data.online~=nil and self:choicePage()~=nil
	local page=self.chooser
	if not page then return false end
	if not on then page:hide() return false end
	local ok,err=pcall(page.tell,page,data.online,self.kits)
	if not ok then warn("[PickInk] "..tostring(err));pcall(page.hide,page);self.chooser=false end
	return ok
end
-- That page, made once; nil: his screens are off, or it could not be made. Asked for ahead too, when someone wants a duel or he
-- waits for one (Client/LobbyPanel): he has fifteen seconds there, its pictures are ready when it opens.
function UI:choicePage():any?
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if not on then return nil end
	if self.chooser==nil then
		local ok,made=pcall(function()
			local Kit=require(script.Parent.PageKit)
			return require(script.Parent.PickInk).new(self.gui,Kit.glassOf(self.gui),{pick=function(id) self:choose(id) end,leave=function() self.send("Cancel") end,
				-- (OUTILLEUR 27/11) the Enter that accepted a challenge does not also say READY
				confirm=function() if self.keyAnsweredAt and os.clock()-self.keyAnsweredAt<1.2 then return false end;self.send("Confirm");return true end})
		end)
		if not ok then warn("[PickInk] "..tostring(made)) end
		self.chooser=ok and made or false
	end
	return self.chooser or nil
end
-- (Beta loop) the server's word on the player's kits (Progression.view, nil when
-- the path is off). The first time they are known, the roster stands on the
-- kit he last fought with, or on a starter for a new player.
function UI:setKits(kits)
	self.kits=kits
	if self.treePanel then self.treePanel:refresh(kits) end
	if self.shopPanel then self.shopPanel:refresh(kits) end
	if self.outfitPanel then self.outfitPanel:refresh(kits) end
	if self.wardrobe then self.wardrobe:refresh(kits) end
	if self.dressing then pcall(self.dressing.refresh,self.dressing,kits) end
	if self.dojo then pcall(self.dojo.refresh,self.dojo,kits) end
	if self.duelBoard then self.duelBoard:refresh(kits) end
	if type(kits)~="table" or kits.state~="ready" then return end
	local want=nil
	if kits.selected and kits.owned and kits.owned[kits.selected] then want=kits.selected
	elseif kits.needStarter and not Masters.isStarter(self.player) then want=Masters.Starters[1] end
	if want and not self.kitsSeeded then
		self.player=want
		if self.simple then self.bot=FirstMinute.rival(want) or self.bot end
		if self.bot==want then for i,other in Roster do if other==want then self.bot=Roster[i%#Roster+1] break end end end
	end
	self.kitsSeeded=true
end
-- (31/12, the DESIGN) He waits for another player. His screens on, no box: he walks the village meanwhile and one line says it
-- (Client/HubClient.sayWait); on a duel's own server there is no village to walk: the night, and that line.
UI.NIGHT=Color3.fromHex("#141A30")
function UI:showQueue(on:boolean)
	local inked=require(script.Parent.StreetInk).on()
	self.queue.Visible=on and not inked
	local night=on and inked and workspace:FindFirstChild("NinjaDuelHub")==nil
	if night and not self.waitNight then
		local sheet=Glass.sheet(self.gui,"NinjaDuelWaitNight",-1)
		self.waitNight=frame(sheet or self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),UI.NIGHT,0)
	end
	if self.waitNight then self.waitNight.Visible=night end
end
-- Roster, online waiting screen and online pick (the roster in versus mode).
function UI:lobby(data)
	local online=data.online
	if data.phase=="Selection" or data.kits~=nil then self:setKits(data.kits) end
	self.picking=data.phase=="Pick" and online~=nil
	if self.picking then
		if Fighters[online.me or ""] then self.player=online.me end
		self.opponentPick=online.them
		self.opponentLabel.Text="OPPONENT  •  "..Text.upper(online.opponent or "")..(if online.theirReady then "  •  READY" else "")
		self.startButton.Text=if online.ready then "READY  •  WAITING FOR OPPONENT" else "READY"
		self.tutorialButton.Text="LEAVE"
		self.notice.Text=string.format("ONLINE 1v1  •  THE DUEL STARTS IN %d s",math.ceil(online.remaining or 0))
	else
		self.opponentPick=nil
		-- (19/11) a code's answer is said in the shop's code card too
		if data.phase=="Selection" and self.shopPanel then self.shopPanel.codeNotice=if data.codeOk~=nil then {text=data.notice,ok=data.codeOk==true} else nil;if data.codeOk~=nil then self.shopPanel:heard() end end
		self.opponentLabel.Text=if self.simple then "YOUR RIVAL" else "OPPONENT (AI)"
		self.startButton.Text=if self.simple then "PLAY" else "ENTER THE STAGE"
		self.tutorialButton.Text=if self.simple then "ALL MODES" else "TRAINING"
		self.notice.Text=data.notice or (if self.kits and self.kits.needStarter then "CHOOSE YOUR INSPIRATION  •  "..KitTexts.name("Legion")..", "..KitTexts.name("Lion").." OR "..KitTexts.name("Leaf").."  •  EACH ONE LEADS YOU TO THE NEXT"
			elseif self.simple then "PICK YOUR NINJA, THEN PLAY  •  30 SECONDS ON THE FIELD, THEN YOUR FIRST DUEL" else "")
	end
	self.lastLobby=data
	local full=data.phase=="Selection" and not self.simple
	if self.boardClose then self.boardClose.Visible=data.phase=="Selection" and Config.Hub~=nil and Config.Hub.Enabled==true and self.onBoardClose~=nil end
	if self.shopButton then self.shopButton.Visible=data.phase=="Selection" and self.kits~=nil and self.shopPanel~=nil end
	-- the strings' notes are for the full roster (jargon on a first look)
	self.routeNote.Visible=not self.simple
	self.onlineRow.Visible=full
	-- (Audit 04/11) not during the online pick (it did nothing there).
	self.cupButton.Visible=full
	self.levelButton.Visible=full
	if data.phase=="Queue" then
		local private=online~=nil and online.mode=="private"
		self.queueTitle.Text=if private then "PRIVATE DUEL" else "SEARCHING FOR AN OPPONENT"
		self.queueCode.Text=if private then (online.code or "") else ""
		self.queueNote.Text=if private then "Send this code to your friend. They type it next to JOIN."
			else "Casual 1v1"
		-- (Lobby, 04/11) a challenge: on the way to the duel server, then waiting there.
		local mode=online and online.mode
		if mode=="travel" or mode=="challenge" then
			self.queueTitle.Text=if mode=="travel" then "LEAVING FOR THE DUEL" else "CHALLENGE"
			self.queueCode.Text=""
			self.queueNote.Text=if mode=="travel" then "Heading to the arena…" else "Waiting for your opponent…"
		end
	end
	self:refreshSelection()
end
-- (26/11, passe 2: « le nom du kit est toujours celui utilisé en duel ») the
-- server names a fighter who is not a prodigy (Matches.view `who`): the
-- player's own name, his kit under it; a rogue, the forest's bandit
local function fullName(actor)
	if actor.who then return actor.who end
	local def=Fighters[actor.fighterId]
	return if def then KitTexts.fullName(actor.fighterId) else Text.upper(actor.fighter or "")
end
UI.fullName=fullName
-- (pure) The name over a life bar: on a phone, where it has 100 px, without its THE.
function UI.plateName(name,phone)
	if not phone then return name end
	return (string.gsub(name or "","^THE ",""))
end
local function subtitle(actor)
	if actor.whoSub then return actor.whoSub end
	local def=Fighters[actor.fighterId]
	if not def then return "" end
	return KitTexts.sub(actor.fighterId)
end
UI.subtitle=subtitle
-- Server cues name keyboard keys; a pad player reads the pad button instead
-- (labels from Controls, so the copy cannot drift from the bindings).
function UI.padCue(cue)
	local P=Controls.PadLabel
	cue=cue:gsub("SPACE REBOUND",P.Jump.." REBOUND"):gsub("C DETACH",P.WallDetach.." DETACH")
	cue=cue:gsub("• E ","• "..P.Pursuit.." "):gsub("X TO ESCAPE",P.Substitute.." TO ESCAPE")
	cue=cue:gsub("• 1 = ","• "..Controls.TechniquePad[1].." = ")
	-- (05/11) "SEALED • 2 TO FOLLOW UP": a jutsu key is its pad chord.
	cue=cue:gsub("%f[%w]([1-5]) TO ",function(d) return (Controls.TechniquePad[tonumber(d)] or d).." TO " end)
	-- (Audit 04/11) the keyboard keys the server's cues name, on the pad.
	cue=cue:gsub("%f[%w]E TO ",P.Pursuit.." TO "):gsub("%f[%w]E PURSUE",P.Pursuit.." PURSUE"):gsub("%f[%w]E CHASE",P.Pursuit.." CHASE")
	cue=cue:gsub("%f[%w]Q ON ",P.Dodge.." ON "):gsub("%f[%w]Q TO ",P.Dodge.." TO ")
	cue=cue:gsub("HEAVY: ",P.Heavy..": ")
	return cue
end
-- (23/12, seen on a phone: « LMB — BREAK THE CHIDORI CHARGE », « E TO CHASE »)
-- The keys of a line become the words of a phone's buttons
-- (Client/TouchControls). Pure; `text` as the keyboard reads it.
function UI.touchCue(text)
	local K=Controls.KeyLabel
	local map={LMB="STRIKE",RMB="HEAVY",SPACE="JUMP"}
	-- (the last of two actions on one key wins: Q escapes by the dodge)
	for _,a in {{"Substitute","SUB"},{"Guard","GUARD"},{"Arm","KUNAI"},{"Tool","TOOL"},{"Grab","GRAB"},{"Awaken","AWAKEN"},{"Ultimate","ULTIMATE"},{"Lock","LOCK"},
		{"Light","STRIKE"},{"Heavy","HEAVY"},{"Dodge","DASH"},{"Jump","JUMP"},{"Pursuit","JUMP"}} do
		local key=K[a[1]]
		if type(key)=="string" and key~="" and not string.find(key," ",1,true) then map[key]=a[2] end
	end
	local function word(k) return map[k] or (if string.match(k,"^[1-5]$") then "JUTSU "..k else k) end
	text=string.gsub(text," / SPACE","")
	for _,after in {" — "," TO "," ON "} do
		text=string.gsub(text,"(%S+)"..after,function(k) return word(k)..after end)
	end
	return text
end
-- (23/12) The words on screen for a server cue: plain (Client/FightWords),
-- then with the keys of the hand that plays. Pure.
function UI.fightWord(cue,loud,pad)
	if not loud then return "" end
	local plain=require(script.Parent.FightWords).plain(cue)
	if pad then return UI.padCue(plain) end
	return (string.gsub(Controls.localize(plain),"%f[%w]HEAVY: ",function() return Controls.KeyLabel.Heavy..": " end))
end
-- (FEEL 05/11) The server's refusal reasons, in the player's words.
local QUIET={BUSY="FINISH YOUR MOVE FIRST",REACTING="YOU ARE STILL HIT",COOLDOWN="RECHARGING",["NEED CHAKRA"]="NOT ENOUGH CHAKRA",
	["NO TARGET"]="NO TARGET",["OUT OF RANGE"]="TOO FAR",["TOO FAR"]="TOO FAR",["NO LINE OF SIGHT"]="NOT IN SIGHT",
	["TOOL RECOVERING"]="NO KUNAI YET",["SUBSTITUTION RECOVERING"]="ESCAPE RECHARGING",["NOT YET"]="NOT YET",["TOO SOON"]="TOO SOON",
	["ULTIMATE NOT READY"]="ULTIMATE NOT READY",["NO SUBSTITUTION"]="NO ESCAPE LEFT"}
function UI.quietText(reason)
	return QUIET[reason] or reason
end
-- Whether the cue on screen already tells the player to chase.
function UI.cueNamesChase(cue)
	return type(cue)=="string" and (string.find(cue,"CHASE",1,true)~=nil or string.find(cue,"PURSUE",1,true)~=nil)
end
-- A plate's chakra network (Neji): four pips, lit per closed point (a fresh one
-- pops), shown whenever the opponent fights with the Gentle Fist; the chakra
-- bar dims with the recovery the points cost.
local HYUGA=Color3.fromRGB(190,208,255)
-- The substitution charges beside the name: full diamonds for the charges,
-- the next one filling while it comes back. (18/12, JOUEUR-002, seen in the
-- forest: « SUB ◆◆ » stood on both bars while a bare fight refuses the
-- substitution to both fighters) shown=false hides the label and diamonds.
function UI.subPips(widget,actor,shown:boolean)
	-- (a small screen: « SUB » is 6 px high there, the two diamonds say it alone)
	local camera=workspace.CurrentCamera
	widget.subLabel.Visible=shown and not (camera and camera.ViewportSize.Y<600)
	local charges=actor.subCharges or 0
	for k,pip in widget.pips do
		pip.pip.Visible=shown
		local level=if k<=charges then 1 elseif k==charges+1 and (actor.subRegen or 0)>0 then 1-math.clamp((actor.subRegen or 0)/9,0,1) else 0
		pip.fill.Size=UDim2.fromScale(1,level)
		pip.fill.BackgroundColor3=if k<=charges then palette.paper else palette.muted
	end
end

-- The result page's height: the full page (earnings, rank, two buttons), or,
-- with none of them (the forest's bandit), the verdict, the name and his word.
UI.RESULT_W=720
UI.RESULT_FULL=630
-- (24/12) the rank's row on it, over what he earned
UI.RANK_ROW={y=222,h=86}
-- Where the page stands (pure): right of the winner in a wide window (`aside`),
-- in the middle of a tall one; its scale, its corner, the veil under it.
UI.RESULT_ASIDE=.54
function UI.resultPlace(viewport)
	local aside=viewport.X/math.max(1,viewport.Y)>=1.3
	if not aside then
		return {aside=false,scale=fitScale(viewport,UI.RESULT_W+60,UI.RESULT_FULL+60,1),anchor=Vector2.new(.5,.5),at=UDim2.fromScale(.5,.5),veil=.35}
	end
	local scale=math.max(.05,math.min(1.2,viewport.Y/(UI.RESULT_FULL+60),viewport.X*UI.RESULT_ASIDE/(UI.RESULT_W+40)))
	return {aside=true,scale=scale,anchor=Vector2.new(1,.5),at=UDim2.new(1,-math.floor(24*scale+.5),.5,0),veil=.86}
end
-- The level bar's run (pure): from what he had to what he has. One stretch, or
-- two when a level was gained: the old one to its end, then the new one from
-- its start. (23/12, the playtest F134, F192: past 300 the old bar counted ten
-- by ten, and gains come by tens: empty after every duel.)
function UI.levelRun(after,gain)
	after=math.max(0,after or 0)
	local before=math.max(0,after-math.max(0,gain or 0))
	local a,b=Masters.level(before),Masters.level(after)
	local function into(v) return (v%Masters.LEVEL)/Masters.LEVEL end
	if a==b then return {{level=b,from=into(before),to=into(after)}} end
	return {{level=a,from=into(before),to=1},{level=b,from=0,to=into(after)}}
end
UI.RESULT_SHORT=236
function UI.resultHeight(gains:boolean,rank:boolean,buttons:boolean):number
	return if gains or rank or buttons then UI.RESULT_FULL else UI.RESULT_SHORT
end

function UI.network(widget,actor,foe)
	local count=#(actor.tenketsuPoints or {})
	if count==0 then count=actor.tenketsu or 0 end
	local shown=(foe and foe.fighterId=="GentleFist") or count>0
	local severe=actor.tenketsuSevere==true
	for k,pip in widget.points do
		pip.Visible=shown
		pip.BackgroundColor3=if k<=count then (if severe then palette.paper else HYUGA) else palette.track
		if k<=count and k>widget.pointsShown then
			pip.Size=UDim2.fromOffset(15,15)
			Tween:Create(pip,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(9,9)}):Play()
		end
	end
	widget.pointsShown=count
	local regen=math.clamp(actor.chakraRegen or 1,0,1)
	widget.chakra.BackgroundColor3=if regen<1 then palette.blue:Lerp(Color3.fromRGB(112,118,138),math.min(1,(1-regen)*1.4)) else palette.blue
end
-- What an awakening changes in the fight, said once as it begins, on the hint
-- line (large, under the fight), for AWAKE_SAY s. The plate keeps its name and
-- its seconds. (23/12, the playtest F206: the same rules ran in tiny letters
-- on the health bar, all along.)
UI.AWAKE_SAY=4.5
UI.AWAKENED={
	Flashstep="EACH JUMP LEAVES A RETURN SEAL BEHIND YOU",
	GentleFist="YOU SEE BEHIND YOU  •  ONE PALM CLOSES TWO POINTS",
	Mirage="HOLD YOUR GUARD: IT READS HIS BLOWS",
	Lion="YOUR KICKS KEEP HIM CLOSE  •  LAND BLOWS TO FEED IT",
	Sand="FASTER, HARDER  •  YOUR SHIELD GROWS BACK TWICE AS FAST",
	Leaf="A GATE EVERY 4 SECONDS  •  THEY BURN YOUR HEALTH",
	Legion="NO CLONES NOW: FASTER, HARDER",
	Copycat="YOUR JUTSU COST LESS  •  YOU READ HIS BLOWS",
}
-- (pure) `since`: seconds since it began (nil: not awake).
function UI.awakenedSays(fighterId,since)
	if not since or since>UI.AWAKE_SAY then return nil end
	return UI.AWAKENED[fighterId or ""]
end
function UI.awakening(actor)
	if (actor.awaken or 0)<=0 or (actor.health or 1)<=0 then return "" end
	local def=Fighters[actor.fighterId]
	local name=def and def.Awakening and def.Awakening.Name or "AWAKENED"
	local line=string.format("%s  %.1fs",name,actor.awaken)
	return if actor.curseHunger then line.."  •  LAND A BLOW" else line
end
-- The counter a read, a repel or a caught image opened: named, with the time
-- it stays open (it closes fast; the HUD says how fast).
local COUNTER_NAME={CounterPalm="COUNTER PALM",PalmThrust="TWIN PALM"}
function UI.counterPrompt(h,pad)
	local move=(MoveGraphs[h.fighterId] or {}).readCounter
	local name=COUNTER_NAME[move or ""] or "COUNTER"
	return string.format("%s — %s  %.1fs",if pad then Controls.PadLabel.Light else Controls.KeyLabel.Light,name,h.counter or 0)
end
-- Contextual prompts for a conversion that is open right now (nil: none):
-- after a teleport the arrival strike or Rasengan, after the Dancing Leaf the
-- air finisher.
function UI.conversion(h,pad)
	local light=if pad then Controls.PadLabel.Light else Controls.KeyLabel.Light
	local heavy=if pad then Controls.PadLabel.Heavy else Controls.KeyLabel.Heavy
	if h.flash then
		local line=light.." — ARRIVAL STRIKE  •  "..heavy..(if h.airborne then " — SLAM" else " — LAUNCH")
		for i,tech in h.techniques or {} do
			-- (Stage 6) at 13 the arrival is cashed in with the Lightning Strike.
			local label=if tech.id=="BurstStrike" then "RASENGAN" elseif tech.id=="LightningStrike" then "LIGHTNING STRIKE" else nil
			if label and tech.remaining==0 and h.chakra>=tech.cost and (h.sealed or 0)<=0 then
				line..="  •  "..(if pad then Controls.TechniquePad[i] else tostring(i)).." — "..label
			end
		end
		return line
	end
	if (h.lion or 0)>0 and h.airborne then
		local finisher=(MoveGraphs[h.fighterId] or {}).airFinisher
		return heavy.." — "..(if finisher then finisher.cue else "LION COMBO")
	end
	return nil
end
-- (Stage 6) the ultimate bar on a plate; full, it burns gold and (on the
-- player's own plate) says which buttons fire it.
-- (HUD v3) The red scroll of the ultimate, at the head of the rope: `shown`
-- jutsu scrolls after it.
-- (DESIGN 25/12) Client/PageHud when the screens after the audit are on (Client/PageKit), else nil.
-- (`again`: the switch was turned, Client/DevPages)
local pageHud=nil
function UI.pageHud(again)
	if again then pageHud=nil end
	if pageHud==nil then
		local ok,m=pcall(function() return require(script.Parent.PageKit).enabled() and require(script.Parent.PageHud) end)
		pageHud=ok and m or false
	end
	return pageHud or nil
end
-- (DEV 26/12, the DESIGN's V7) The fight's screen in the menu's language (Client/FightHud), behind the same switch: made at
-- the first duel drawn with it, kept after. nil: the one before it.
local fightHud=nil
function UI.fightHud(again)
	if again then fightHud=nil end
	if fightHud==nil then
		local ok,m=pcall(function() return require(script.Parent.PageKit).enabled("fight") and require(script.Parent.FightHud) end)
		if not ok then warn("[FightHud] "..tostring(m)) end
		fightHud=ok and m or false
	end
	return fightHud or nil
end
function UI:fightScreen()
	local Fight=UI.fightHud()
	if Fight and self.fight==nil then
		local ok,made=pcall(Fight.new,self)
		if not ok then warn("[FightHud] "..tostring(made)) end
		self.fight=ok and made or false
	end
	if self.fight then self.fight:turn(Fight~=nil) end
	return if Fight and self.fight then self.fight else nil
end
-- (26/12, V7) and the end of it (Client/FightEnd), with the same switch
function UI:endScreen()
	local on=UI.fightHud()~=nil
	if on and self.ending==nil then
		local ok,made=pcall(function() return require(script.Parent.FightEnd).new(self) end)
		if not ok then warn("[FightEnd] "..tostring(made)) end
		self.ending=ok and made or false
	end
	if self.ending then self.ending:turn(on) end
	return if on and self.ending then self.ending else nil
end
-- (26/12, V7) and what it opens on (Client/FightPoster)
function UI:openScreen()
	local on=UI.fightHud()~=nil
	if on and self.poster==nil then
		local ok,made=pcall(function() return require(script.Parent.FightPoster).new(self) end)
		if not ok then warn("[FightPoster] "..tostring(made)) end
		self.poster=ok and made or false
	end
	if self.poster then self.poster:turn(on) end
	return if on and self.poster then self.poster else nil
end
function UI.ultimateScroll(scroll,actor,pad,shown)
	if not scroll then return end
	local level=math.clamp((actor.ultimate or 0)/100,0,1)
	local ready=actor.ultimateReady==true
	scroll.box.Visible=true
	local T=UI.TAG
	scroll.box.Position=UDim2.new(1,-T.margin-(shown or 0)*T.step-T.ultW,1,-(T.margin+T.ultH))
	scroll.fill.Size=UDim2.fromScale(1,if ready then 1 else level)
	-- (26/12, a first evening played blind: READY, his key pressed three times,
	-- nothing and no word) His press shows on the scroll: it steps forward and
	-- burns while it waits to go (true), it shakes its head and says why when it
	-- could not (Ultimates.said), READY again after
	local say=ready and actor.ultimateSay or nil
	local why=if type(say)=="string" then say else nil
	scroll.ready.Text=if why then why elseif ready then "READY" else string.format("%d%%",math.floor(level*100))
	scroll.ready.TextSize=if why then (if #why>8 then 18 else 23) elseif ready then 28 else 22
	if say~=scroll.said then
		scroll.said=say
		if say then
			scroll.box.Rotation=if why then 12 else 3
			scroll.box.Size=UDim2.fromOffset(T.ultW*(if why then 1 else 1.12),T.ultH*(if why then 1 else 1.12))
			Tween:Create(scroll.box,TweenInfo.new(.45,Enum.EasingStyle.Elastic,Enum.EasingDirection.Out),{Rotation=3,Size=UDim2.fromOffset(T.ultW,T.ultH)}):Play()
		end
	end
	scroll.fill.BackgroundColor3=if say==true then MANGA.red:Lerp(UI.EMBER,.6) elseif why then UI.CHAR else MANGA.red
	scroll.key.Text=if pad then Controls.PadLabel.Ultimate else Controls.KeyLabel.Ultimate
	scroll.seal.Visible=true
	-- full, it smoulders: a slow ember on its edge
	local stroke=scroll.edge
	if stroke then stroke.Color=if ready then MANGA.ink:Lerp(UI.EMBER,.5+.5*math.sin(os.clock()*6)) else MANGA.ink end
	return ready
end
function UI.ultimate(widget,actor,pad,mine)
	if not widget.ultimate then return end
	local level=math.clamp((actor.ultimate or 0)/100,0,1)
	widget.ultimate.Size=UDim2.fromScale(level,1)
	local ready=actor.ultimateReady==true
	local pulse=.5+.5*math.sin(os.clock()*8)
	widget.ultimate.BackgroundColor3=if ready then Color3.fromRGB(255,190+math.floor(50*pulse),60) else Color3.fromRGB(255,150,40)
	-- (UI pass 02/11) Ready was only a word in the plate's smallest text.
	-- (DESIGN 15/11) the plate says nothing of it: the red scroll does
	widget.status.TextColor3=MANGA.cream
	if false and ready then
		widget.status.Text..="   •   ULTIMATE READY"..(if mine then " ("..(if pad then Controls.PadLabel.Ultimate else Controls.KeyLabel.Ultimate)..")" else "")
	end
end
-- (HUD v3, DESIGN validated 14/11; François 15/11: « une image animée du
-- visage ») Each case films its fighter's head live (Client/FaceCam), every
-- rendered frame (Main's camera step): `mine` and `theirs` are the two
-- fighters' models. Without a head (none yet, a body being rebuilt) the case
-- shows the fighter's initial as before.
-- (DESIGN 26/11, DEC-053: the CM's series) An inspiration's dare: first his
-- line in a manga bubble (the camera is on him), then the VS card — the two
-- heads live, big, in ink circles split by a red slash — then BEGIN. Read in
-- the snapshot's `dare` {kit, line, lineFor, vsFor, at} (at: server time).
function UI.serverNow():number
	local ok,now=pcall(function() return workspace:GetServerTimeNow() end)
	return if ok then now else 0
end
function UI.darePhase(dare,now)
	if type(dare)~="table" or not dare.at then return nil end
	local t=now-dare.at
	if t<0 then return nil end
	if t<(dare.lineFor or 1.6) then return "line",t end
	if t<(dare.lineFor or 1.6)+(dare.vsFor or 1.5) then return "vs",t-(dare.lineFor or 1.6) end
	return nil
end
-- (23/12, the playtest F126: his words on his own forehead, the tail in his eye) Where
-- a challenger's bubble stands (pure): over his head, its tail stopping above him; no
-- room up there (a phone, a tall one), beside him. `headX`, `headTop`: the top of his
-- head on the screen, `w`, `h` the bubble, `f` the screen's scale. -> its centre, its
-- foot, the tail from its centre (over him) or its side (beside him).
function UI.bubbleAt(view,headX:number,headTop:number,w:number,h:number,f:number)
	local above=view.Y*.135
	local foot=headTop-40*f
	if foot-h>=above then
		local x=math.clamp(headX-40*f,w/2+12,math.max(w/2+12,view.X-w/2-12))
		return {x=x,foot=math.min(foot,view.Y*.6),tail=math.clamp(headX-x,-w/2+70*f,w/2-70*f)}
	end
	local side=if headX>=view.X/2-1 then -1 else 1
	return {x=math.clamp(headX+side*(w/2+100*f),w/2+12,math.max(w/2+12,view.X-w/2-12)),foot=math.max(above+h,headTop+h*.75),side=side}
end
function UI:buildDare()
	if self.dareBubble then return end
	local gui=self.gui
	-- the bubble: upper left of the middle, its tail down to the challenger
	-- (its tail behind its page: a child stands over its parent, and the tail's
	-- upper half showed in the bubble as a lozenge, F04 F28)
	local holder=frame(gui,UDim2.new(.5,-40,.36,0),UDim2.fromOffset(560,150),MANGA.paper,1)
	holder.AnchorPoint=Vector2.new(.5,1);holder.ZIndex=70;holder.Visible=false;holder.Name="DareBubble"
	local bubble=frame(holder,UDim2.fromScale(0,0),UDim2.fromScale(1,1),MANGA.paper,0)
	bubble.ZIndex=71;bubble.Name="Page";corner(bubble,60)
	-- (23/12, the playtest, F223: turned to a clear ink like a menu, his horns in
	-- it and its tail a lozenge) someone who speaks has a bubble of paper, as in
	-- the street (Client/SayBubble)
	bubble:SetAttribute("OwnColors",true)
	create("UIStroke",bubble,{Color=MANGA.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	create("UIScale",holder,{Scale=1}).Name="Pop"
	local tail=frame(holder,UDim2.new(.62,0,1,-27),UDim2.fromOffset(46,46),MANGA.paper,0);tail.Rotation=45;tail.ZIndex=70;tail:SetAttribute("OwnColors",true)
	create("UIStroke",tail,{Color=MANGA.ink,Thickness=5,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.dareTail=tail
	self.dareWho=text(bubble,"",UDim2.fromOffset(40,14),UDim2.new(1,-80,0,26),22,MANGA.red,TITLE_FONT)
	self.dareWho.ZIndex=72
	self.dareLine=text(bubble,"",UDim2.fromOffset(40,42),UDim2.new(1,-80,1,-58),34,MANGA.ink,VOICE_FONT or TITLE_FONT,Enum.TextXAlignment.Center)
	self.dareLine.TextScaled=true;self.dareLine.ZIndex=72
	create("UITextSizeConstraint",self.dareLine,{MaxTextSize=36,MinTextSize=14})
	-- (the seam: a strip of the page's paper over the tail's own edge)
	local seam=frame(holder,UDim2.new(.62,0,1,-14),UDim2.fromOffset(40,11),MANGA.paper,0);seam.ZIndex=72;seam:SetAttribute("OwnColors",true)
	self.dareSeam=seam
	self.dareBubble=holder
	-- the VS card
	local vs=frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),MANGA.ink,0)
	vs.ZIndex=70;vs.Visible=false;vs.Name="DareVS"
	local slash=frame(vs,UDim2.fromScale(.5,.5),UDim2.new(0,46,1.6,0),MANGA.red,0);slash.AnchorPoint=Vector2.new(.5,.5);slash.Rotation=18;slash.ZIndex=71
	self.dareHeads={}
	for i,side in {{x=.27},{x=.73}} do
		local ring=frame(vs,UDim2.fromScale(side.x,.44),UDim2.fromOffset(300,300),MANGA.paper,0)
		ring.AnchorPoint=Vector2.new(.5,.5);ring.ZIndex=72;corner(ring,150)
		create("UIStroke",ring,{Color=if i==1 then MANGA.red else MANGA.paper,Thickness=8,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
		create("UIAspectRatioConstraint",ring,{AspectRatio=1})
		create("UISizeConstraint",ring,{MaxSize=Vector2.new(300,300),MinSize=Vector2.new(120,120)})
		ring.Size=UDim2.new(.3,0,.3,0)
		-- (23/12) clear of the red slash in the middle, whatever the window
		local name=text(vs,"",UDim2.fromScale(if i==1 then .07 else .6,.72),UDim2.new(.33,0,0,64),58,MANGA.paper,TITLE_FONT,Enum.TextXAlignment.Center)
		name.ZIndex=73;name.TextScaled=true
		create("UITextSizeConstraint",name,{MaxTextSize=58,MinTextSize=20})
		local sub=text(vs,"",UDim2.new(if i==1 then .07 else .6,0,.72,64),UDim2.new(.33,0,0,26),20,if i==1 then MANGA.redSoft or MANGA.red else MANGA.paper,STRONG_FONT,Enum.TextXAlignment.Center)
		sub.ZIndex=73
		self.dareHeads[i]={ring=ring,name=name,sub=sub}
	end
	local word=text(vs,"VS",UDim2.fromScale(.5,.44),UDim2.fromOffset(220,160),150,MANGA.paper,TITLE_FONT,Enum.TextXAlignment.Center)
	word.AnchorPoint=Vector2.new(.5,.5);word.ZIndex=74;word.Rotation=-8
	create("UIStroke",word,{Color=MANGA.red,Thickness=6,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	self.dareVS=vs
end
-- The DESIGN's linen in the bubble's place, or the bubble again (F3).
function UI:spokenLook(on:boolean)
	self.spokenOn=on;self.spokenSaid=nil
	for _,g in self.dareBubble:GetChildren() do if g:IsA("GuiObject") and not (self.spoken and g==self.spoken.page) then g.Visible=not on end end
	if on and not self.spoken then self.spoken=require(script.Parent.SpokenInk).new(self.dareBubble,71) end
	if self.spoken then self.spoken.page.Visible=on end
	if not on then self.dareBubble.Size=UDim2.fromOffset(560,150) end
end
-- The ground of the two bands of « VS », on the glass (Client/Glass): there when their
-- words are.
function UI:introBands()
	for i,ground in self.introGround or {} do ground.Visible=self.intro.Visible and (if i==1 then self.introLeft else self.introRight).Visible end
end
function UI:dare(data,mine,theirs,FaceCam,now)
	local dare=data.phase=="Duel" and data.dare or nil
	local phase=nil
	if dare then
		phase=UI.darePhase(dare,UI.serverNow())
	end
	-- (26/12, V7) the DESIGN's poster is there instead of the card
	local poster=self.poster and self.poster.on
	if poster and phase=="vs" then phase=nil end
	if not phase and not self.dareBubble then return end
	self:buildDare()
	-- (27/12) what he says, on the DESIGN's linen while his pages are on (Client/SpokenInk)
	if (poster==true)~=(self.spokenOn==true) then self:spokenLook(poster==true) end
	self.dareBubble.Visible=phase=="line"
	self.dareVS.Visible=phase=="vs"
	-- the bands of the usual intro wait behind the dare
	if self.introLeft then self.introLeft.Visible=phase==nil;self.introRight.Visible=phase==nil;self:introBands() end
	-- (23/12: its « VS » stayed, alone, at the challenger's feet)
	if self.introVs then self.introVs.Visible=phase==nil end
	-- (23/12, seen in Studio, the final: the bubble over « THE FINAL • THE STADIUM », its
	-- last letters coming out) the place is said once he has spoken
	if self.introRound then self.introRound.Visible=phase==nil end
	if not phase then return end
	-- (DEV 26/11) a dare may name its speaker (the forest's bandit is no prodigy)
	local who=Text.upper(dare.who or KitTexts.name(dare.kit) or "")
	if phase=="line" then
		self.dareWho.Text=who
		self.dareLine.Text=dare.line or ""
		local camera=workspace.CurrentCamera
		local f=UI.hudFit(camera.ViewportSize)
		local w,h=560,150
		if self.spokenOn then
			local said=who.."|"..(dare.line or "").."|"..f
			if self.spokenSaid~=said then
				self.spokenSaid=said
				local a,b=self.spoken:say(require(script.Parent.PageMenu).words(who),dare.line or "",f)
				self.dareBubble.Size=UDim2.fromOffset(a,b)
			end
			w,h=self.dareBubble.Size.X.Offset,self.dareBubble.Size.Y.Offset
		end
		local head=theirs and theirs:FindFirstChild("Head")
		if self.dareShown~=dare.at then
			self.dareShown=dare.at
			local pop=self.dareBubble:FindFirstChild("Pop")
			if pop then pop.Scale=.6*f;pcall(function() Tween:Create(pop,TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=f}):Play() end) end
			-- how high his hair or his horns stand over his head's middle
			self.dareOver=1.4
			if head then
				for _,d in theirs:GetDescendants() do
					if d:IsA("BasePart") and d.Transparency<1 and (d.Position-head.Position).Magnitude<2.5 then self.dareOver=math.clamp(d.Position.Y+d.Size.Y/2-head.Position.Y,self.dareOver,2.4) end
				end
			end
		end
		if head then
			local p,on=camera:WorldToViewportPoint(head.Position+camera.CFrame.UpVector*(self.dareOver or 1.4))
			if on then
				local at=UI.bubbleAt(camera.ViewportSize,p.X-self.gui.AbsolutePosition.X,p.Y,w*f,h*f,f)
				self.dareBubble.Position=UDim2.fromOffset(at.x,at.foot)
				if self.spokenOn then self.spoken:point(if at.side then nil else at.tail/f,at.side) return end
				-- its corner comes out by 27 px at scale 1, under the page or on its side
				self.dareTail.Position=if at.side then UDim2.new(if at.side<0 then 1 else 0,(if at.side<0 then -6 else 6)-23,.5,-23) else UDim2.new(.5,at.tail/f-23,1,-29)
				self.dareSeam.Size=if at.side then UDim2.fromOffset(9,44) else UDim2.fromOffset(44,9)
				self.dareSeam.Position=if at.side then UDim2.new(if at.side<0 then 1 else 0,if at.side<0 then -9 else 0,.5,-22) else UDim2.new(.5,at.tail/f-22,1,-9)
			end
		end
		return
	end
	-- the VS card: the challenger left (red ring), the avatar right
	local h,b=data.human,data.bot
	local sides={{model=theirs,actor=b,title=who},{model=mine,actor=h}}
	for i,side in sides do
		local head=self.dareHeads[i]
		head.name.Text=if i==1 then who else (if side.actor then fullName(side.actor) else "")
		-- (25/12) struck in the street he hits back; for a villager beaten up, he steps in
		head.sub.Text=if i==1 then (if dare.struck=="folk" then "STEPS IN" elseif dare.struck then "HITS BACK" else "DARES YOU") else (if side.actor then subtitle(side.actor) else "")
		if head.cam==nil and FaceCam then
			local built,cam=pcall(FaceCam.new,head.ring)
			head.cam=if built then cam else false
		end
		if head.cam and side.model then
			head.cam:watch(side.model,now)
			pcall(head.cam.express,head.cam,if i==1 then "focus" else "rage",now)
			head.cam:step(now)
		end
	end
end

UI.PORTRAIT=148
UI.PLATE=560        -- a fighter's plate at its longest: his face, then his bar
UI.PLATE_SUBS=112   -- kept at its far end for his two substitutions
UI.ROUND_W=160
-- The fight screen's scale (pure).
function UI.hudFit(size):number return math.clamp(math.min(size.X/1500,size.Y/860),.55,1.25) end
-- (23/12, the playtest F02 F164: « la barre de vie du joueur passe sous la plaque
-- ROUND ») Roblox's own buttons push his plate `left` from the corner: the first
-- blows he took and his two substitutions went under ROUND. Both plates are as long
-- as what is between them allows, one length for the two, and ROUND stands in the
-- middle of what is left. In the HUD's units: the plates' length, ROUND's centre.
function UI.bars(width:number,left:number):(number,number)
	local gap,right=10,20
	local room=width-left-right
	local span=math.clamp((room-UI.ROUND_W-2*gap)/2,340,UI.PLATE)
	return span,left+room/2
end
-- (DESIGN 27/11) How the case shows an expression (pure): its ring colour and
-- thickness, a flash (0..1), a shake (px), the K.O. mark.
function UI.portraitLook(expression,age)
	age=age or 0
	if expression=="hit" or expression=="guardbreak" then
		local k=math.max(0,1-age/.25)
		return {ring="red",thick=5,flash=.55*k,shake=6*k,ko=false}
	elseif expression=="ko" then return {ring="ink",thick=5,flash=0,shake=0,ko=true,grey=true}
	elseif expression=="victory" then return {ring="gold",thick=6,flash=0,shake=0,ko=false}
	elseif expression=="rage" then return {ring="red",thick=4,flash=0,shake=1.5,ko=false}
	end
	return {ring="ink",thick=0,flash=0,shake=0,ko=false}
end
-- (23/12, the playtest F106: the ultimate's black bars cut the portraits and
-- the scrolls) Under the bars of an ultimate (Client/UltimateFX.banner) the
-- duel's HUD steps aside; a K.O. brings it back. Pure.
function UI.hudShown(phase,intro,bars,ko)
	return phase=="Duel" and not intro and (not bars or ko==true)
end
function UI:ultimateBars()
	local ok,screen=pcall(function() local screens=self.gui.Parent;return screens and screens:FindFirstChild("NinjaUltimate") end)
	return if ok then screen else nil
end
-- (27/12, DEV) The frame each has round his face, from the looks he fights in; the plain ink adds nothing.
UI.RIM=9
function UI.framed(widget,actor)
	local worn=actor and actor.looks and actor.looks.frame or false
	if not widget.rimStroke or widget.framedBy==worn then return end
	widget.framedBy=worn
	local c=require(Shared.CatalogStyle).frame(actor and actor.looks)
	widget.rimStroke.Thickness=if c then UI.RIM else 0
	if c then widget.rimStroke.Color=c end
end
function UI:faceCams(data,mine,theirs)
	if not data or (data.phase~="Duel" and data.phase~="Result") then
		if self.dareBubble then self.dareBubble.Visible=false;self.dareVS.Visible=false end
		return
	end
	local ok,FaceCam=pcall(function() return require(script.Parent.FaceCam) end)
	if not ok then return end
	local now=os.clock()
	pcall(self.dare,self,data,mine,theirs,FaceCam,now)
	if self.ending then self.ending:bodies(data,mine,theirs) end
	if self.poster then self.poster:see(data,mine,theirs) end
	if self.fight and self.fight.on then self.fight:faces(data,mine,theirs,FaceCam,now) return end
	for _,pair in {{self.hp,mine},{self.enemy,theirs}} do
		local widget,model=pair[1],pair[2]
		if widget.faceCam==nil and widget.medallion then
			local built,cam=pcall(FaceCam.new,widget.medallion)
			widget.faceCam=if built then cam else false
		end
		if widget.faceCam then
			widget.faceCam:watch(model,now)
			-- (DESIGN 20/11, face-cam v2) the expression the duel calls for
			local actor=widget.actor
			local outcome=if data.phase=="Result" and actor and data.winner then (if data.winner==actor.id then "won" else "lost") else nil
			local expression=FaceCam.expression(actor,outcome)
			pcall(widget.faceCam.express,widget.faceCam,expression,now)
			local live=widget.faceCam:step(now)
			widget.initial.Visible=not live
			-- the case reacts with him
			if expression~=widget.lastExpression then widget.lastExpression=expression;widget.expressionAt=now end
			local look=UI.portraitLook(expression,now-(widget.expressionAt or now))
			if widget.flash then
				widget.flash.BackgroundTransparency=1-look.flash
				widget.koMark.Visible=look.ko
				widget.caseStroke.Thickness=look.thick
				widget.caseStroke.Color=if look.ring=="red" then MANGA.red elseif look.ring=="gold" then palette.gold else MANGA.ink
				local dx=if look.shake>0 then (math.random()*2-1)*look.shake else 0
				local dy=if look.shake>0 then (math.random()*2-1)*look.shake else 0
				widget.medallion.Position=widget.home+UDim2.fromOffset(dx,dy)
				widget.faceCam.view.ImageColor3=if look.grey then Color3.fromRGB(150,150,150) else Color3.new(1,1,1)
			end
		end
	end
end
function UI:render(data)
	self.lastSpectate=data.spectate==true;self.lastPhaseSeen=data.phase
	local pad=if data.gamepad~=nil then data.gamepad else Controls.isGamepad(UIS:GetLastInputType())
	-- (DESIGN 23/11, passe 1: TRY THIS KIT « buggés et mal faits ») a kit's
	-- training steps take the coach's caption too: one at a time near the
	-- fight, the step's number on it, how to skip under it
	local coaching=data.tutorial~=nil and data.phase=="Duel"
	self.tutorialPanel.Visible=data.tutorial~=nil and data.phase=="Duel" and not coaching
	self:coachPrompt(if coaching then data.tutorial else nil,data)
	-- (User 02/11, tutorial on screen) The cue band (124) and the hint (200)
	-- sat on the tutorial panel (84-174): "SPACE REBOUND / C DETACH" was printed
	-- across the step's own instruction. Under the panel while it shows.
	self.cue.Position=UDim2.new(.5,-300,0,124)
	self.hint.Position=UDim2.new(.5,-320,0,170)
	if data.tutorial then
		-- (DESIGN 19/11, OUTILLEUR on an iPhone 13: SKIP STEP sat on the
		-- step's title) on a phone the card starts right of SKIP STEP
		self.tutorialPanel.Position=if data.touch then UDim2.new(0,140,0,150) else UDim2.new(0,24,0,170)
		self.tutorialTitle.Text=data.tutorial.index.." / "..data.tutorial.total.."  "..data.tutorial.title
		-- (B1; UI review 04/11: a phone was told "WASD" and "BACKSPACE")
		local tut=data.tutorial
		local keys=if data.touch then (tut.touch or tut.pad) elseif pad then Controls.padText(tut.pad) else Controls.localize(tut.key)
		local skip=if data.touch then "SKIP STEP" elseif pad then Controls.padText("TOUCHPAD") else "BACKSPACE"
		self.tutorialPrompt.Text=keys.."  •  "..skip..(if tut.first then " skips (hold: straight to the duel)" else " skips the step (hold: leave)")
	end
	local introActive=data.phase=="Duel" and (data.intro or 0)>0
	self.onlineInfo=data.online
	-- (DEC-038) the tree is a roster screen: a duel closes it.
	if self.treePanel and data.phase~="Selection" and self.treePanel:shown() then self.treePanel:hide() end
	if self.shopPanel and data.phase~="Selection" and self.shopPanel:shown() then self.shopPanel:hide() end
	-- (DEC-038) In Konoha the roster is the proctor's board: shown only open.
	local chooses=self:chooses(data)
	self.selection.Visible=(data.phase=="Selection" and not self.hubWalk) or (data.phase=="Pick" and not chooses); self.result.Visible=data.phase=="Result"
	local bars=self:ultimateBars()
	-- the K.O. ends the sequence: its white flash takes the bars away
	if bars and data.ko and data.phase=="Duel" then pcall(function() bars:Destroy() end);bars=nil end
	-- (26/12, Server/LastJutsu) the round of one jutsu is announced with his techniques in sight: he picks one of them
	self.hud.Visible=UI.hudShown(data.phase,introActive and not data.lastJutsu,bars~=nil,data.ko)
	self:showQueue(data.phase=="Queue")
	if data.phase=="Queue" and self.chooser==nil then self:choicePage() end
	if self.screenFx then self.screenFx.Visible=data.phase=="Duel" and not introActive and not (FXKit and FXKit.calm) end
	local poster=if introActive or self.poster then self:openScreen() else nil
	if poster then
		local ok,err=pcall(poster.follow,poster,data,data.human,data.bot,UI.serverNow())
		if not ok and not self.posterSaid then self.posterSaid=true;warn("[FightPoster] "..tostring(err)) end
		if not ok then poster=nil end
	end
	self.intro.Visible=introActive and not poster;self:introBands()
	-- (26/12) the DESIGN's screen of a duel is made while he walks, not in the frame a duel begins
	if data.phase~="Duel" and self.fight==nil and not self.fightSoon and UI.fightHud() then
		self.fightSoon=true
		task.delay(4,function()
			local Fight=UI.fightHud()
			if Fight then pcall(Fight.prepare);self:fightScreen();self:endScreen();self:openScreen() end
		end)
	end
	-- Gamepad focus moves only after the matching screen is visible.
	if self.lastPhase~=data.phase then
		-- A change of screen passes under the ink stroke.
		-- (a duel's own server has no Konoha to walk)
		local walks=self.walks==true and workspace:FindFirstChild("NinjaDuelHub")~=nil
		-- (the page where two players choose comes by itself)
		-- (a stroke already over the screen stays, until his next body is whole: UI:bodyGone)
		if self.lastPhase~=nil and not chooses and not self.sweepHeld then
			self:sweep(if UI.comesBack(self.lastPhase,data.phase,walks) then UI.bodyless elseif data.phase=="Duel" and walks then function() return UI.between(true) end else nil)
		end
		if data.phase=="Result" then self.resultAt=os.clock();self:stampResult();self.simple=false end
		-- (UI review 04/11) a new screen closes the controls sheet.
		if self:controlsShown() then self:toggleControls() end
		local target=if chooses then nil elseif data.phase=="Selection" or data.phase=="Pick" then self.startButton elseif data.phase=="Result" then (if UI.noAgain(data) then self.rosterButton else self.rematchButton)
			elseif self.queue.Visible then self.cancelButton else nil
		-- Only a button that is on screen can take the focus (the engine warns
		-- "invalid GuiObject" otherwise): wait the frame the screen appears in.
		local phase=data.phase
		local function shown()
			if not target then return false end
			local node=target
			while node and not node:IsA("LayerCollector") do
				if node:IsA("GuiObject") and not node.Visible then return false end
				node=node.Parent
			end
			-- Laid out too (the very first screen is not, the frame it is made).
			return node~=nil and node:IsA("ScreenGui") and node.Enabled and target.AbsoluteSize.X>0
		end
		task.defer(function()
			for _=1,20 do
				if self.lastPhase~=phase then return end
				local ok,on=pcall(shown)
				if ok and on then pcall(function() GuiService.SelectedObject=target end);return end
				if not target then break end
				task.wait(.1)
			end
			-- (27/12, with a pad: home from a duel he opened the menu within two seconds, and this let go of the word he stood on)
			pcall(function() local on=GuiService.SelectedObject;if on and (not target or not require(script.Parent.PadFocus).alive(on)) then GuiService.SelectedObject=nil end end)
		end)
		self.lastPhase=data.phase
	end
	if data.phase~="Duel" and data.phase~="Result" then self:lobby(data);return end
	local h,b=data.human,data.bot
	if not h or not b then return end
	if introActive then
		self.introLeftName.Text=fullName(h);self.introLeftTitle.Text=subtitle(h)
		self.introRightName.Text=fullName(b);self.introRightTitle.Text=subtitle(b)
		self.introLeftName.TextColor3=accentOf(Fighters[h.fighterId]);self.introRightName.TextColor3=accentOf(Fighters[b.fighterId])
		self.introRound.Text=UI.stageName(data).."  —  ROUND "..(data.round or 1)..(if (data.round or 1)>1 and (data.wins and (data.wins.human==1 and data.wins.bot==1)) then (if data.lastJutsu then "  •  ONE JUTSU LEFT" else "  •  FINAL ROUND") else "")
		self.introBegin.Text=if data.intro<(Config.IntroBegin or .75) then "BEGIN!" else ""
		if self.introShown~=data.epoch then
			self.introShown=data.epoch
			for _,pair in {{self.introLeft,self.introRight},self.introGround or {}} do
				for i,band in pair do
					band.Position=UDim2.new(if i==1 then -.5 else 1,0,1,-118)
					Tween:Create(band,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Position=UDim2.new(if i==1 then 0 else .5,0,1,-118)}):Play()
				end
			end
		end
		-- (the round of one jutsu: his techniques are in sight, he is picking one)
		if not data.lastJutsu then return end
	end
	if not data.ko then self.koSaid=nil elseif not self.koSaid then
		self.koSaid=true
		-- The knockout whitens the screen for an instant.
		pcall(function()
			self.koFlash=self.koFlash or frame(self.glass or self.hud,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.paper,1)
			self.koFlash.ZIndex=0;self.koFlash.BackgroundTransparency=.35
			Tween:Create(self.koFlash,TweenInfo.new(.4,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
		end)
		self.ko.TextSize=170
		Tween:Create(self.ko,TweenInfo.new(.35,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{TextSize=120}):Play()
	end
	-- (27/12) with the DESIGN's pages the poster strikes it, in his letters (Client/FightPoster:fallen)
	self.ko.Visible=data.ko==true and not (self.poster and self.poster.on)
	self.round.Text=if data.matchPoint and data.ko then "MATCH" else "ROUND "..(data.round or 1)
	-- (in the tournament, the stage of the bracket under the round)
	self.roundSub.Text=if data.cup and data.cup.next and data.cup.next.roundName then data.cup.next.roundName else UI.stageName(data)
	-- (a match watched in the tournament: neither fighter is the player)
	local phone=isPhone(workspace.CurrentCamera.ViewportSize)
	self.hp.name.Text=UI.plateName(fullName(h),phone);self.hp.title.Text=if data.spectate then "AI  •  "..subtitle(h) else subtitle(h).."  •  YOU"
	self.enemy.name.Text=UI.plateName(fullName(b),phone);self.enemy.title.Text=(if data.online then Text.upper(data.online.opponent or "OPPONENT") else "AI").."  •  "..subtitle(b)
	-- (HUD v3) the only subtitle left: the player you are fighting
	self.enemy.title.Visible=data.online~=nil and b.who==nil -- (27/12: his name is already the one over his life)
	for _,pair in {{self.hp,h},{self.enemy,b}} do
		local widget,actor=pair[1],pair[2]
		widget.actor=actor
		UI.framed(widget,actor)
		-- The fighter's initial in the medallion, his colour on its ring.
		if widget.faceFor~=actor.fighterId and Fighters[actor.fighterId or ""] then
			local def=Fighters[actor.fighterId]
			local accent=accentOf(def)
			widget.faceFor=actor.fighterId
			widget.glow.BackgroundColor3=accent
			widget.initial.Text=KitTexts.initial(actor.fighterId)
		end
		local ratio=math.clamp(actor.health/actor.maxHealth,0,1)
		widget.fill.Size=UDim2.fromScale(ratio,1)
		-- (HUD v3) one colour per side, cream for you and red for him
		widget.fill.BackgroundColor3=widget.base or palette.gold
		-- In danger the bar throbs; with the ultimate full the medallion's ring burns.
		local t=os.clock()
		if ratio<=.25 and ratio>0 then widget.fill.BackgroundColor3=(widget.base or palette.red):Lerp(if widget.right then MANGA.paper else UI.TRAIL,.5+.5*math.sin(t*9)) end
		-- (DESIGN 15/11) the case keeps its ink: the ultimate is on its scroll
		-- (UI pass 02/11) The damage trail was re-tweened every frame with a
		-- 0.25 s delay: each new tween cancelled the last before it started, so
		-- the trail never drained and the lost health stayed drawn as a full
		-- light bar. Started once per change of health.
		if widget.lagTarget~=ratio then
			local healed=ratio>=(widget.lagTarget or 1)
			widget.lagTarget=ratio
			if widget.lagTween and widget.lagTween.Cancel then widget.lagTween:Cancel() end
			if healed then widget.lag.Size=UDim2.fromScale(ratio,1)
			else
				widget.lagTween=Tween:Create(widget.lag,TweenInfo.new(.6,Enum.EasingStyle.Quad,Enum.EasingDirection.In,0,false,.25),{Size=UDim2.fromScale(ratio,1)})
				widget.lagTween:Play()
			end
		end
		widget.chakra.Size=UDim2.fromScale(math.clamp(actor.chakra/actor.maxChakra,0,1),1)
		-- (DESIGN 15/11) no numbers under the bar: only what changes the fight
		widget.status.Text=""
		UI.ultimate(widget,actor,pad,actor==h and not data.spectate)
		-- Gentle Fist effects on this fighter: the closed points (pips), what
		-- they cost (the chakra bar dims, its recovery is spelled out) and the
		-- jutsu the 64 Palms sealed.
		UI.network(widget,actor,if actor==h then b else h)
		widget.awake.Text=UI.awakening(actor)
		local tone=Fighters[actor.fighterId] and Fighters[actor.fighterId].Awakening and Fighters[actor.fighterId].Awakening.Color
		-- (23/12, drawn, tools/ui: red letters in a black edge) half way to white: his
		-- colour still, and a line one reads in a fight
		widget.awake.TextColor3=if tone then Color3.fromRGB(table.unpack(tone)):Lerp(Color3.new(1,1,1),.5) else palette.gold
		if (actor.sealed or 0)>0 then widget.status.Text..=string.format("   •   JUTSU SEALED %.1fs",actor.sealed)
		elseif (actor.chakraRegen or 1)<1 then widget.status.Text..=(if actor.tenketsuSevere then "   •   CHAKRA ALMOST SEALED" else "   •   CHAKRA SLOWED") end
		-- Naruto: his shadow clones out (a route's own clone is not counted).
		local clones=0
		for _,body in data.bodies or {} do if body.owner==actor.id and body.kind=="clone" and not body.ephemeral then clones+=1 end end
		if clones>0 then widget.status.Text..="   •   CLONES "..clones end
		widget.status.Text=(string.gsub(widget.status.Text,"^%s*•%s*",""))
		if widget.status.Text~="" and widget.run then
			local sx,sy,letters=UI.statusAt(self.hudK or 1,widget.awake.Text~="")
			widget.status.Position,widget.status.Size=widget.run(sx,14,sy,letters+2)
			widget.status.TextSize=letters
		end
		local won=if actor==h then (data.wins and data.wins.human or 0) else (data.wins and data.wins.bot or 0)
		for k,m in widget.medals do
			m.Visible=(data.roundsToWin or 1)>1 and k<=(data.roundsToWin or 1)
			m.BackgroundColor3=if k<=won then MANGA.red else MANGA.ink
			pcall(function()
				local heart=m:FindFirstChildOfClass("Frame")
				if heart then heart.BackgroundTransparency=if k<=won then 0 else 1 end
				local ring=m:FindFirstChildOfClass("UIStroke")
				if ring then ring.Transparency=if k<=won then 0 else .35 end
			end)
		end
		UI.subPips(widget,actor,not data.bare)
	end
	-- Screen grade: the danger edges throb under a quarter of health.
	pcall(function()
		local t=os.clock()
		local ratio=math.clamp(h.health/math.max(h.maxHealth,1),0,1)
		-- (not on a match the player only watches: the danger is no one's)
		self.danger.GroupTransparency=if not data.spectate and ratio<=.25 and ratio>0 then .62+.28*(.5+.5*math.sin(t*3.6)) else 1
	end)
	-- Combo counters with the damage scale of the next hit.
	for _,pair in {{self.comboMine,b},{self.comboTheirs,h}} do
		local widget,victim=pair[1],pair[2]
		local hits=victim.comboHits or 0
		if hits>=2 then
			local scale=math.max(.35,1-.12*math.max(0,hits-1))
			widget.hits.Text=hits.." HITS"
			-- Paper, then gold, then vermilion as the string grows.
			widget.hits.TextColor3=if hits>=8 then Color3.fromRGB(255,96,80) elseif hits>=5 then palette.gold else palette.paper
			widget.hits.Rotation=-4
			widget.detail.Text=string.format("%d DMG  •  NEXT x%.2f",math.floor((victim.comboDamage or 0)+.5),scale)
			widget.box.Visible=UI.COMBO_COUNTER~=false
			if hits~=widget.shown then
				widget.shown=hits
				widget.hits.TextSize=64
				Tween:Create(widget.hits,TweenInfo.new(.18,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{TextSize=54}):Play()
			end
		else
			widget.box.Visible=false;widget.shown=0
		end
	end
	self.statusLine.Text=string.format("STAMINA %d   •   SUBSTITUTION %d   •   %s   •   %s",math.floor(h.stamina or 100),h.subCharges or 0,
		if h.wall then "WALL RUN" elseif h.dodge>0 then string.format("DASH %.1fs",h.dodge) else "DASH READY",
		-- Global kunai (DEC-030): whether a blade is drawn, and how to use it.
		(function()
			local weapon=Fighters[h.fighterId or ""] and Fighters[h.fighterId].Weapon
			local arm=if pad then Controls.PadLabel.Arm else Controls.KeyLabel.Arm
			local tool=if pad then Controls.PadLabel.Tool else Controls.KeyLabel.Tool
			if weapon then return if h.armed then weapon.Name.." DRAWN ("..arm.." sheathes it)" else arm..": draw "..string.lower(weapon.Name) end
			return if h.armed then "KUNAI DRAWN ("..tool.." throws it)" else arm..": draw kunai"
		end)())
	-- Only decisive moments speak; routine cues stay silent.
	-- (05/11) The server writes its cues with QWERTY keys: a pad reads the
	-- pad's buttons (UI.padCue), a keyboard its own letters. The two used to
	-- stack on a French Mac with a pad: "Q TO ESCAPE" became "A TO ESCAPE"
	-- before the pad's translation could find it.
	local cue=h.cue or ""
	local loud=cue:find("READ") or cue:find("PARRY") or cue:find("PERFECT") or cue:find("FLYING THUNDER") or cue:find("GUARD BREAK") or cue:find("WALL ")
		or cue:find("CLASH") or cue:find("SUBSTITUTION •") or cue:find("SEAL") or cue:find("COMBO LIMIT") or cue:find("GENJUTSU")
		or cue:find("PALMS") or cue:find("ROTATION") or cue:find("BYAKUGAN") or cue:find("SHARINGAN")
		or cue:find("FLOW") or cue:find("AWAKEN") or cue:find("THROW BREAK") or cue:find("KNOCK AWAY") or cue:find("RIPOSTE")
		-- Caught in wire or sand: the way out must be on screen.
		or cue:find("WIRED") or cue:find("BOUND")
		-- Sasuke's (and Lee's) continuations and risks must be read too: the
		-- Dancing Leaf, the Lion Combo, the curse, a Chidori and its miss.
		or cue:find("DANCING LEAF") or cue:find("LION") or cue:find("CURSE") or cue:find("CHIDORI") or cue:find("PUNISH") or cue:find("LOTUS")
		-- Naruto's clones (made, broken, swapped) and the barrage's instruction.
		or cue:find("CLONE") or cue:find("U-ZU-MA-KI")
		-- (05/11) how to get out of a blow (Combat.escapeOpen)
		or cue:find("TO ESCAPE")
		-- (06/11, Studio) the jutsu that meet (Interactions) and the steps of an
		-- awakening said nothing: steam, the water carrying lightning, the fire
		-- running the wire, Lee's gates, a summoning, a body switch.
		or cue:find("STEAM") or cue:find("WATER") or cue:find("SOAKED") or cue:find("DRAGON FLAME")
		or cue:find("GATE") or cue:find("SUMMONING") or cue:find("BODY SWITCH")
		-- (25/12) a jutsu he has not learned yet: why its key did nothing
		or cue:find("LEARN IT ON THE TREE")
	-- (23/12, the playtest: too many hard words) in the player's words
	cue=UI.fightWord(cue,loud~=nil and loud~=false,pad)
	self.cue.Text=cue
	loud=cue~=""
	-- (FEEL 05/11, AVANT defect 3) The quiet line: why the last button did
	-- nothing (the server's own reason, Combat:quiet), small and grey under the
	-- band, gone in half a second. Never over a loud cue.
	self.channel.Text=if h.quiet and not loud then UI.quietText(h.quiet) else ""
	-- (05/11, user on the pad: L2 pressed alone 26 times) The chakra button
	-- held: the row shows what it infuses, the fighter's own moves.
	local chakraPage=data.chakraPage==true and not data.first and not data.touch and not data.spectate
	local K0,P0=Controls.KeyLabel,Controls.PadLabel
	if chakraPage then
		local keys=if pad then {P0.Light,P0.Heavy,P0.Jump,P0.Dodge,P0.Tool} else {K0.Light,K0.Heavy,K0.Jump,K0.Dodge,K0.Tool}
		for i,slot in ChakraMoves.Slots do
			local ui=self.techniqueButtons[i]
			ui.box.Visible=true;ui.box.Position=UI.tagPos(i,5)
			ui.icon.Visible=false;ui.title.Visible=true
			ui.key.Text=keys[i];ui.key.TextColor3=MANGA.cream
			ui.title.Text=ChakraMoves.name(h.fighterId,slot);ui.title.TextColor3=MANGA.red
			ui.status.Text="CHAKRA";ui.status.TextColor3=UI.CHAKRA_INK;ui.box.BackgroundTransparency=if ui.paper then 1 else 0
			ui.cool.Size=UDim2.fromScale(1,0);ui.ember.Visible=false;ui.wasReady=nil
		end
	end
	-- (25/12, François: « ni les C ») C held (the pad's L2 + R1): the cards themselves turn to
	-- the second page, what 1 to 5 cast now. The list used to open over them.
	local own=Fighters[h.fighterId or ""]
	local second=own and own.SealJutsu
	local sealPage=second~=nil and not chakraPage and not h.wall and data.sealPage==true and not data.first and not data.touch and not data.spectate and not data.bare
	if sealPage then
		for i,spec in second do
			local ui=self.techniqueButtons[i]
			if not ui then break end
			local state=h.sealReady and h.sealReady[i]
			local left=state and state.remaining or 0
			local sealed=(h.sealed or 0)>0
			ui.box.Visible=true;ui.box.Position=UI.tagPos(i,math.min(#second,5))
			ui.icon.Visible=false;ui.title.Visible=true;ui.title.TextTransparency=0
			ui.key.Text=if pad then Controls.PadFace[i] or "" else tostring(i);ui.key.TextColor3=MANGA.cream
			ui.title.Text=UI.pageName(spec.Name)
			ui.status.Text=if sealed then "SEALED" elseif left>0 then string.format("%.1fs",left) elseif h.chakra<spec.Cost then "NEED CHAKRA" else spec.Cost.." CHAKRA"
			local ready=not sealed and left==0 and h.chakra>=spec.Cost
			ui.title.TextColor3=if ready then MANGA.red else UI.OFF
			ui.status.TextColor3=if ready then UI.CHAKRA_INK else MANGA.red
			ui.box.BackgroundTransparency=if ui.paper then 1 else 0
			ui.cool.Size=UDim2.fromScale(1,math.clamp(left/6,0,1));ui.ember.Visible=left>0;ui.wasReady=nil
			-- they turn as the key goes down
			if not self.sealTurned then
				ui.box.Size=UDim2.fromOffset(4,UI.TAG.h)
				Tween:Create(ui.box,TweenInfo.new(.16+i*.02,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(UI.TAG.w,UI.TAG.h)}):Play()
			end
		end
		for i=#second+1,5 do self.techniqueButtons[i].box.Visible=false end
	elseif self.sealTurned then
		for _,ui in self.techniqueButtons do ui.box.Size=UDim2.fromOffset(UI.TAG.w,UI.TAG.h) end
	end
	self.sealTurned=sealPage
	local otherPage=chakraPage or sealPage
	if otherPage then for _,ui in self.techniqueButtons do if ui.lock then ui.lock.Visible=false end end end
	for i,tech in (if otherPage then {} else h.techniques) do
		local ui=self.techniqueButtons[i]
		ui.box.Visible=true
		-- The row ends at the right edge whatever the kit's size.
		ui.box.Position=UI.tagPos(i,#h.techniques)
		-- (DESIGN 15/11) its pictogram, or its short name while not imported
		local picto=UIAssets.id(UIAssets.iconName(tech.id))
		ui.icon.Image=picto or "";ui.icon.Visible=picto~=nil;ui.title.Visible=picto==nil
		-- (05/11) the face button of each jutsu slot on a pad (R1 is the row's)
		ui.key.Text=if pad then Controls.PadFace[i] else string.format("%d",i)
		-- (QA 12/11: « NARUTO UZUMAKI RENDAN » went small on two lines) the
		-- card takes the jutsu's short name when it has one (Fighters `CardName`).
		ui.title.Text=Text.upper(tech.card or tech.name)
		-- Sealed by the 64 Palms: every jutsu greys out and says why.
		local sealed=(h.sealed or 0)>0
		local ready=tech.remaining==0 and tech.condition and h.chakra>=tech.cost and not sealed
		-- (05/11, "NEEDS A SEAL /" cut in its 150 px box) says which one.
		local missing=if tech.requires=="Anchor" then "NEEDS A SEAL" elseif tech.requires=="Target" then "OUT OF RANGE" else "NOT NOW"
		ui.status.Text=if sealed then string.format("SEALED  •  %.1fs",h.sealed) elseif tech.remaining>0 then string.format("%.1fs",tech.remaining) elseif not tech.condition then missing elseif h.chakra<tech.cost then "NEED CHAKRA" else tech.cost.." CHAKRA"
		-- (06/11) Kakashi's copy slot: the jutsu his Sharingan copied, in red.
		if tech.copied then ui.status.Text="COPY • "..ui.status.Text end
		-- (25/12) not learned yet: its padlock over its faded picture, and what opens it
		local shut=tech.locked==true or tech.closed==true -- (closed: for the round of one jutsu, Server/LastJutsu)
		ui.lock.Visible=tech.locked==true
		ui.icon.ImageTransparency=if shut then .78 else 0
		ui.title.TextTransparency=if shut then .6 else 0
		if shut then ready=false;ui.status.Text=if tech.closed then (if h.last and h.last.slot==i then "SPENT" else "CLOSED") else UI.lockWord(h.fighterId,tech.id,UI.mastery()) end
		if tech.id=="Flashstep" and #(h.seals or {})>0 and tech.remaining==0 and not sealed then
			local count=#(h.seals or {})
			ui.status.Text=count.." SEAL"..(if count>1 then "S" else "").."  •  "..ui.status.Text
		end
		-- (HUD v3) a scroll stays paper: what is not ready greys its words
		-- (23/12) the tag's picture is the card: no box painted under it
		ui.box.BackgroundTransparency=if ui.paper then 1 else 0
		ui.status.TextColor3=if shut then MANGA.ink elseif sealed or not tech.condition then MANGA.red elseif tech.remaining>0 then MANGA.ink elseif h.chakra<tech.cost then MANGA.red else UI.CHAKRA_INK
		-- (05/11) R1 held on a pad: the row it opens is lit (white paper).
		ui.key.TextColor3=MANGA.cream
		ui.box.BackgroundColor3=if data.jutsuPage then MANGA.paper else MANGA.cream
		if ready and ui.wasReady==false then
			pcall(function()
				ui.flash=ui.flash or (function() local f=Instance.new("Frame");f.BackgroundColor3=palette.paper;f.BorderSizePixel=0;f.Size=UDim2.fromScale(1,1);f.ZIndex=5;local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,8);c.Parent=f;f.Parent=ui.box;return f end)()
				ui.flash.BackgroundTransparency=.3
				Tween:Create(ui.flash,TweenInfo.new(.35,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
			end)
		end
		ui.wasReady=ready
		ui.title.TextColor3=if tech.copied then (if ready then MANGA.red else UI.OFF) elseif ready then MANGA.ink else UI.OFF
		-- its key pressed: the card shakes its head
		if shut and h.lockedPress and h.lockedPress~=ui.shook and h.lockedSlot==i then
			ui.shook=h.lockedPress
			local lean=({-3,2,-1.5,3,-2})[i]
			ui.box.Rotation=lean+9
			Tween:Create(ui.box,TweenInfo.new(.45,Enum.EasingStyle.Elastic,Enum.EasingDirection.Out),{Rotation=lean}):Play()
		end
		local burnt=math.clamp(math.max(tech.remaining/6,if sealed then h.sealed/5 else 0),0,1)
		ui.cool.Size=UDim2.fromScale(1,burnt)
		ui.ember.Visible=burnt>0
		-- the seconds over the char, light
		if tech.remaining>0 and burnt>.5 then ui.status.TextColor3=MANGA.cream end
	end
	if not otherPage then for i=#h.techniques+1,5 do self.techniqueButtons[i].box.Visible=false end end
	-- (DESIGN 25/12, audit UI 28) behind the switch: the price in its place, the symbol fills again
	local PageHud=UI.pageHud()
	if PageHud then
		if not UI.fightHud() then PageHud.cards(self,h,otherPage) end
		PageHud.ticks(self,data.tutorial)
	end
	-- the rope over the scrolls, as long as the row
	local shown=if chakraPage then #ChakraMoves.Slots elseif sealPage then math.min(#second,5) else #h.techniques
	self.jutsuRope.Visible=shown>0
	local T=UI.TAG
	self.jutsuRope.Position=UDim2.new(1,-T.margin-shown*T.step-T.ultW-6,1,-(T.margin+T.ultH)-10);self.jutsuRope.Size=UDim2.fromOffset(shown*T.step+T.ultW+6,3)
	UI.ultimateScroll(self.ultimateScroll,h,pad,shown)
	if h.last then self.ultimateScroll.box.Visible=false end -- (closed for this round)
	self:sealHud(h,pad,data.sealPage)
	if sealPage then self.sealPanel.Visible=false end
	local caption=self.jutsuCaption
	caption.Text=if chakraPage then (if pad then P0.Chakra else K0.Chakra).." +" elseif sealPage and not pad then (K0.WallDetach or "C").." +" else P0.Modifier.." +"
	caption.TextColor3=if data.jutsuPage or otherPage then palette.gold else palette.paper
	-- (B0, 04/11, seen on an emulated phone) on a touch screen the touch
	-- controls carry the jutsu and the seal page: the keyboard slots and the
	-- "HOLD C" slip sat under the buttons.
	if data.touch then
		for _,b in self.techniqueButtons do b.box.Visible=false end
		self.sealPanel.Visible=false;self.jutsuRope.Visible=false;self.ultimateScroll.box.Visible=false
	end
	-- (B1 lot 2) the first minute and its duel: the signature's slot only,
	-- no seal page; the rest shows from the next duel on.
	if data.first then
		-- (18/12, JOUEUR-005) the jutsu the coach asks for (the server's firstSlot)
		for i,b in self.techniqueButtons do if i~=data.firstSlot then b.box.Visible=false end end
		self.sealPanel.Visible=false;self.sealWeave.Text="";self.jutsuRope.Visible=false;self.ultimateScroll.box.Visible=false
	end
	-- (26/11, passe 2, seen in the forest: the ultimate's scroll « Y » stood
	-- alone in a fight without any technique) the bandit's fight: nothing of
	-- the ninja arts on the screen
	if data.bare then
		for _,b in self.techniqueButtons do b.box.Visible=false end
		self.sealPanel.Visible=false;self.sealWeave.Text="";self.jutsuRope.Visible=false;self.ultimateScroll.box.Visible=false
	end
	-- (Tournament) watching a match: none of these are the player's.
	if data.spectate then
		for _,b in self.techniqueButtons do b.box.Visible=false end
		self.sealPanel.Visible=false;self.sealWeave.Text="";self.jutsuRope.Visible=false;self.ultimateScroll.box.Visible=false
	end
	-- The caption sits left of the first card still shown (pad only).
	local leftmost=nil
	for i,b in self.techniqueButtons do if b.box.Visible then leftmost=leftmost or i end end
	caption.Visible=(pad or otherPage) and leftmost~=nil
	local count=if chakraPage then 5 else shown
	if leftmost then caption.Position=UDim2.new(1,-UI.TAG.margin-count*UI.TAG.step,1,-(UI.TAG.margin+UI.TAG.ultH)-54) end
	local techOpen=h.reaction=="WallSplat" and (h.splatElapsed or 9)<.34
	local conversion=UI.conversion(h,pad)
	local K,P=Controls.KeyLabel,Controls.PadLabel
	if (h.awaken or 0)>0 then self.awakeSince=self.awakeSince or os.clock() else self.awakeSince=nil end
	local awakeSays=UI.awakenedSays(h.fighterId,self.awakeSince and os.clock()-self.awakeSince)
	self.hint.Text=if techOpen then (if pad then P.Dodge else K.Dodge).." — LAND ON YOUR FEET"
		elseif conversion then conversion
		elseif b.reaction=="WallSplat" and h.pursuit>0 then (if pad then Controls.padText("× — CHASE  •  △ — BOUNCE HIM") else Controls.KeyLabel.Pursuit.." — CHASE  •  "..K.Heavy.." — BOUNCE HIM")
		elseif (h.counter or 0)>0 then UI.counterPrompt(h,pad)
		-- The Chidori's risk, from the other side: its charge can be broken.
		elseif b.castId=="Chidori" and b.state=="TechniqueChannel" then (if pad then Controls.PadLabel.Light else Controls.KeyLabel.Light).." — BREAK THE CHIDORI CHARGE"
		elseif h.awakenReady then (if pad then "D-PAD ↓ — AWAKEN" else K.Awaken.." — AWAKEN")
		elseif h.wall then (if pad then "× — LEAP OFF  •  "..P.WallDetach.." — DROP" else "SPACE — LEAP OFF  •  "..K.WallDetach.." — DROP")
		-- (Audit 04/11) the pad's feint is R1 + R2 and its throw break L1 + □.
		elseif h.state=="Startup" and h.attackName=="Heavy" then (if pad then P.Feint.." — FEINT" else K.Feint.." — FEINT")
		-- (26/12: not out of the arms of the one who takes him down, Server/Brawler.takeHold)
		elseif h.reaction=="Grabbed" and b.attackName~="Slam" then (if pad then P.Grab else K.Grab).." — BREAK FREE"
		-- (QA 12/11: « KNOCK AWAY • E TO CHASE » and « E / SPACE – CHASE » at
		-- once) the chase is said once: the cue says it, the hint stays quiet.
		elseif h.pursuit>0 and not UI.cueNamesChase(self.cue.Text) then (if pad then "× — CHASE" else Controls.KeyLabel.Pursuit.." / SPACE — CHASE")
		elseif awakeSays then awakeSays
		elseif (h.combo or 0)>=2 and h.state=="Recovery" and not h.airborne and (h.comboHits or 0)==0 and b.reaction then Controls.comboHelp(MoveGraphs[h.fighterId] or {},pad)
		-- (23/12) two blows in the air with the lens free: the key that locks on him (27/12, the DESIGN: not beside a lesson,
		-- which asks one thing at a time)
		elseif self.lockWord and not data.spectate and not data.tutorial and not data.lesson and self.lockWord() then (if data.touch then "LOCK" elseif pad then P.Lock else K.Lock).." — LOCK ON HIM"
		else ""
	-- (audit UI 28) a free duel is no exercise: the combo's keys are for the training
	if PageHud and not data.tutorial and (h.combo or 0)>=2 and self.hint.Text==Controls.comboHelp(MoveGraphs[h.fighterId] or {},pad) then self.hint.Text="" end
	if data.touch then self.hint.Text=UI.touchCue(self.hint.Text);self.cue.Text=UI.touchCue(self.cue.Text) end
	-- (23/12) a phone has room for one line up there: the lesson's, while there is one
	if data.touch and self.coach and self.coach.Visible then self.hint.Text="";self.cue.Text="" end
	-- (Tournament, audit 04/11) watching an AI match: its prompts are not his.
	if data.spectate then self.hint.Text="";self.cue.Text="" end
	-- (23/12, seen in Studio: « SHIFT — LOCK ON HIM » under K.O.) nothing left to press
	if data.ko or data.winner then self.hint.Text="";self.cue.Text="" end
	self.help.Text=if pad then Controls.HelpPad else Controls.Help
	self.grammar.Text=Controls.comboHelp(MoveGraphs[h.fighterId] or {},pad)
	-- (Reference quality) The control sheet is for the first seconds of a duel
	-- (and the tutorial), not a permanent band across the fight.
	if self.helpEpoch~=data.epoch then self.helpEpoch=data.epoch;self.helpUntil=os.clock()+10 end
	local helping=data.tutorial~=nil or os.clock()<(self.helpUntil or 0)
	-- (User 03/11) The keys live in the controls sheet (TAB), not on screen.
	self.help.Visible=false;self.grammar.Visible=false
	local _=helping
	self.lastHuman=h
	self.controlsChip.Text=(if pad then Controls.padText("OPTIONS") else "TAB").."   CONTROLS"
	self.controlsChip.Visible=(os.clock()<(self.helpUntil or 0) or data.tutorial~=nil) and not data.touch
	-- (26/12, the DESIGN's V7) behind the switch, the screen drawn over all this: it reads what is decided above
	local fight=self:fightScreen()
	if fight then
		local ok,err=pcall(fight.draw,fight,data,h,b,pad)
		if not ok and not self.fightSaid then self.fightSaid=true;warn("[FightHud] "..tostring(err)) end
	end
	local won=data.winner=="PlayerFighter"
	local winner=if won then h else b
	self.resultTitle.Text=(if won then "VICTORY" else "DEFEAT")..(if (data.roundsToWin or 1)>1 and data.wins then string.format("  %d–%d",data.wins.human or 0,data.wins.bot or 0) else "")
	self.resultTitle.TextColor3=MANGA.cream
	self.resultBand.BackgroundColor3=if won then MANGA.red else MANGA.ink
	self.resultSeal.Text=if won then "WIN" else "LOSS"
	-- (DESIGN 25/12, audit UI 30) his own result is said once, by the title; the
	-- stamp stays for a duel he watches (it names whose win it is)
	self.resultSeal.Visible=data.spectate==true
	self.resultName.Text=UI.resultLine(data,fullName(winner),if won and not data.spectate then fullName(b) else nil)
	self.resultNote.Text=if won then (if data.cup then "Next round. Don't cool off." else "Clean. Again?") else "Watch what he does before he swings. Again?"
	-- (Beta loop) the masters' path: what this duel earned.
	self.resultProgress.Text=MastersView.result(data.progress,self.kits) or ""
	self:resultEarned(data.progress,if data.phase=="Result" then data.epoch else nil)
	local rival=type(data.progress)=="table" and type(data.progress.rival)=="table" and data.progress.rival or nil
	self:resultRanked(type(data.progress)=="table" and data.progress.ranked or nil,rival,if data.phase=="Result" then data.epoch else nil)
	if data.master then
		self.resultName.Text="HIS DUEL"
		self.resultNote.Text=if won then "His kit is yours!" else "Not yet. Come back stronger."
	end
	-- (DEV 26/11, the CM's Shared/Banter) the other's last word: the forest's
	-- bandit, a rogue, an inspiration who dared him
	local last=UI.lastWord(data.progress)
	if last then self.resultNote.Text=last end
	-- (DEV 26/11, seen in the game) the forest's bandit: no rematch, no roster,
	-- the path comes back by itself (Server/Forest.RESULT)
	local forest=type(data.progress)=="table" and data.progress.forest~=nil
	self.rematchButton.Visible=not UI.noRematch(data.progress);self.rosterButton.Visible=not forest
	-- (18/12, JOUEUR-002, seen in Studio: the bandit's VICTORY on a 630 px page
	-- with two lines at its top) the page as tall as what it says
	self.resultBox.Size=UDim2.fromOffset(self.resultBox.Size.X.Offset,UI.resultHeight(self.resultGains.Visible,self.resultRankRow.Visible,not forest))
	-- (23/12, the playtest: four pieces of news run together on two lines, an
	-- empty band under them) no rank row: the box takes its place, a line each
	local roomy=not self.resultRankRow.Visible
	self.resultGains.Position=UDim2.fromOffset(30,if roomy then 226 else UI.RANK_ROW.y+UI.RANK_ROW.h+12)
	self.resultGains.Size=UDim2.new(1,-60,0,if roomy then 276 else 190)
	self.resultNext.Size=UDim2.new(1,-36,0,if roomy then 116 else 34)
	-- (24/12) under a rank, the one thing he can do now; the menu says the rest
	if self.resultLines then self.resultNext.Text=if roomy then table.concat(self.resultLines,"\n") else self.resultLines[1] or "" end
	self.resultNext.TextYAlignment=Enum.TextYAlignment.Top
	-- Online: a rematch needs both players; a forfeit says so.
	local online=data.online
	self.rematchButton.Text=if not online then "REMATCH" elseif online.opponentLeft then "OPPONENT LEFT" elseif online.rematch then "WAITING FOR OPPONENT…"
		elseif online.theirRematch then "REMATCH  •  OPPONENT IS READY" else "REMATCH"
	-- (27/12, two real players on the stage) the other is gone: that is said, it is no button any more, and Enter goes home
	local gone=UI.noAgain({online=online})
	if gone~=self.otherGone then
		self.otherGone=gone
		self.rematchButton.Active=not gone;self.rematchButton.Selectable=not gone;self.rematchButton.BackgroundColor3=if gone then MANGA.ink else MANGA.red
		if gone then pcall(function() local G=game:GetService("GuiService");if G.SelectedObject==self.rematchButton then G.SelectedObject=self.rosterButton end end) end
	end
	-- (24/12, DEC-070) the next fight is one button away
	self.nextRival=if rival and rival.won and type(rival.next)=="table" then rival.next.id else nil
	if rival then self.rematchButton.Text=UI.rivalButton(rival) or "REMATCH" end
	if online and online.forfeit then
		self.resultTitle.Text=(if won then "VICTORY" else "DEFEAT").."  •  FORFEIT"
		self.resultNote.Text="They ran. You win."
	end
	-- (Tournament) continue the bracket; a match watched names its winner.
	self.inCup=data.cup~=nil
	-- knocked out: straight back in, with the ninja he entered with
	self.cupAgain=if self.inCup and data.cup.out and not data.spectate then data.cup.seats and data.cup.seats[data.cup.me] or nil else nil
	self.rosterButton.Text=if self.inCup then "LEAVE THE TOURNAMENT" elseif Config.Hub and Config.Hub.Enabled then "BACK TO KONOHA" else "RETURN TO THE ROSTER"
	if self.inCup then
		self.rematchButton.Text=if self.cupAgain then "TRY AGAIN" else "CONTINUE  •  THE BRACKET"
		if data.spectate then
			local def=Fighters[winner.fighterId or ""]
			self.resultTitle.Text=(if def then KitTexts.name(winner.fighterId) else "")..(if (data.roundsToWin or 1)>1 and data.wins then string.format("  %d–%d",math.max(data.wins.human or 0,data.wins.bot or 0),math.min(data.wins.human or 0,data.wins.bot or 0)) else "")
			self.resultBand.BackgroundColor3=MANGA.red
			self.resultSeal.Text="WIN"
			self.resultNote.Text="One more name moves up the bracket."
		elseif won then
			self.resultNote.Text="You're through!"
		else
			-- (23/12, the playtest: the same words out in a quarter or in the
			-- final, and nothing says he can come back)
			self.resultNote.Text=if data.cup.eliminatedIn=="FINAL" then "The final. One duel from the title. Again?"
				else "Out this time. Three duels in a row, that's all it takes. Again?"
		end
	end
	-- (26/12, V7) behind the switch, the card in the menu's language, from all that is written above
	local ending=self:endScreen()
	if ending then
		local ok,err=pcall(ending.draw,ending,data,h,b)
		if not ok and not self.endingSaid then self.endingSaid=true;warn("[FightEnd] "..tostring(err)) end
	end
end
-- (DESIGN 19/11) WHAT YOU EARNED, from the server's word on the duel
-- (Matches: progress = mastery after, amount gained, need, points, ryo,
-- firstWin, learned). Says what comes next: the next point of the kit's
-- tree (Masters.PointEvery) and the masters who want to meet you
-- (MastersView.leadsTo, at Masters.Need).
-- (DESIGN 20/11) the leaderboards, from the server's boards (Client/Leaderboard)
function UI:showLeaderboard(boards)
	if self.leaderboard then self.leaderboard:show(boards) end
end
function UI:resultRanked(r,rival,epoch)
	local news=UI.rankNews(r,rival)
	self.resultRankRow.Visible=news~=nil
	if not news then return end
	if self.resultRankBadge then self.resultRankBadge:Destroy() end
	self.resultRankBadge=rankBadge(self.resultRankRow,r.rank.id,72,UDim2.fromOffset(10,7))
	self.resultRankRow.BackgroundColor3=if news.up then MANGA.red else MANGA.ink
	self.resultRank.Text=string.format("%s  %d%s",news.name,news.rating,if news.place then "   #"..news.place else "")
	self.resultRank.TextColor3=MANGA.cream
	self.resultDelta.Text=if news.delta==0 then "" else string.format("%s%d",if news.delta>0 then "+" else "",news.delta)
	self.resultDelta.TextColor3=if news.delta<0 then Color3.fromRGB(255,128,110) else palette.gold
	self.resultRankSub.Text=news.sub
	-- (once, when the card comes: the way fills from where he was; a new rank has its
	-- own moment)
	if epoch==nil or self.rankedEpoch==epoch then if not (self.rankMoving and os.clock()<self.rankMoving) then self.resultWay.Size=UDim2.fromScale(news.to,1) end return end
	self.rankedEpoch=epoch
	self.resultWay.Size=UDim2.fromScale(news.from,1)
	self.rankMoving=os.clock()+1.3
	pcall(function()
		local FX=require(script.Parent.GainFX)
		task.delay(.35,function()
			if self.rankedEpoch~=epoch or not self.result.Visible then return end
			Tween:Create(self.resultWay,TweenInfo.new(.8,Enum.EasingStyle.Quart,Enum.EasingDirection.Out),{Size=UDim2.fromScale(news.to,1)}):Play()
			if news.up then
				FX.play("rise",1,1.6)
				self.resultRankPop=self.resultRankPop or create("UIScale",self.resultRankRow,{Scale=1})
				self.resultRankPop.Scale=1.12
				Tween:Create(self.resultRankPop,TweenInfo.new(.5,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
			end
		end)
	end)
end
-- (26/12) A name put in capitals by a line of the card, kept as it is written: Client/FightEnd gives it its letters back.
UI.PROPER={}
function UI.loud(name:string):string local cap=Text.upper(name);UI.PROPER[cap]=name;return cap end
-- (pure, 24/12) What the duel gave beside its Ryō and its XP: the looks earned (a
-- rank's title, « GOD PUNCHER »), an aura unlocked by merit. nil: nothing.
function UI.wonLine(p)
	local parts={}
	for _,name in type(p)=="table" and type(p.earned)=="table" and p.earned or {} do table.insert(parts,"EARNED: "..UI.loud(tostring(name))..".") end
	local merit=type(p)=="table" and Merit.line(p.merit) or nil
	if merit then table.insert(parts,merit) end
	return if #parts>0 then table.concat(parts,"  ") else nil
end
-- (pure, 27/12) No second go at it: the forest's bandit (the path comes back by itself), and the tournament's host once he is
-- beaten, till next week: « fight again » sent him home without a word (Matches:finalFight).
-- (01/01/2027, seen in Studio: « Fight again » after a rogue, and the master whose moves he used stood there instead) a rogue
-- is gone once he is fought (Server/Thugs.leave), the thief with his purse too.
function UI.noRematch(progress):boolean
	return type(progress)=="table" and (progress.forest~=nil or progress.thug~=nil or (type(progress.final)=="table" and progress.final.won==true))
end
-- (pure) Nobody to fight again: that, or the other player has left.
function UI.noAgain(data):boolean return UI.noRematch(data.progress) or (type(data.online)=="table" and data.online.opponentLeft==true) end
-- (27/12, whole duels played with his keys, tests/VillageDuels: Enter did nothing here, he had to take the mouse) The DESIGN's
-- rule for every page (systeme/ECRANS.md, « Gestes »), on the end of a duel too, the card before his as well: Enter does the
-- red, B or N goes back. Nothing more is drawn.
local RED={Return=true,KeypadEnter=true}
local BACK={B=true,N=true,ButtonB=true}
UI.END_KEYS=.5 -- s before they are heard: he was fighting with them
function UI:endKey(input,taken)
	local code=input.KeyCode.Name
	if taken or not (RED[code] or BACK[code]) or self.lastPhase~="Result" or not self.result.Visible then return end
	-- (the settings, the controls: open over it, the key is theirs)
	local K=require(script.Parent.PageKit)
	if not K.free() or K.top()~=nil or self:overDuel() then return end
	-- a rank gained by this fight: that page first
	local pass=self.ending and self.ending.passage
	if pass and pass.shown then K.turned();pass:press();return end
	if os.clock()-(self.resultAt or 0)<UI.END_KEYS then return end
	if BACK[code] or self:endButton()==self.rosterButton then if self.rosterButton.Visible then K.turned();self.endLeave() end
	else K.turned();self.endAgain() end
end
-- The button the end of a duel holds out first.
function UI:endButton() return if self.rematchButton.Visible and not self.otherGone then self.rematchButton else self.rosterButton end
-- (pure) The look he is closest to with what he has now: what is missing, or
-- that he can have it. `kits`: his view in the street, before this duel and those he fought in a row before it; `won`: its
-- Ryō; `purse`: what he has now, the server's word (Matches: progress.purse).
function UI.wishLine(kits,won,purse)
	local ok,line=pcall(function()
		local Gains=require(Shared.Gains)
		if type(kits)~="table" or kits.state~="ready" then return nil end
		won=math.max(0,won or 0)
		local had,view=table.clone(kits),table.clone(kits)
		view.ryo=if type(purse)=="number" then purse else (kits.ryo or 0)+won
		had.ryo=math.max(0,view.ryo-won)
		local d=Gains.compare(Gains.picture(had),Gains.picture(view))
		for _,n in d.news do if n.kind=="wear" then return string.format("YOU CAN BUY %s: %d RYŌ.",UI.loud(n.name),n.price) end end
		for _,goal in Gains.nearest(Gains.picture(view)) do if goal.kind=="wear" and goal.share>=.5 then UI.loud(goal.name);return Gains.goalLine(goal).."." end end
		return nil
	end)
	return if ok then line else nil
end
-- His level, its bar at rest.
function UI:levelBar(who,level,from,to)
	self.resultKit.Text=string.format("%s  •  LEVEL %d",who,level)
	self.resultBarBefore.Size=UDim2.new(from,-6*from,1,-6)
	self.resultBarGain.Position=UDim2.new(from,3,0,3)
	self.resultBarGain.Size=UDim2.new(math.max(0,to-from),0,1,-6)
end
-- The figures roll once: the Ryō with their coins, the bar to its end, and the
-- level that comes with it. Two seconds, over before he reads the buttons (they
-- work meanwhile). Same marks as the village's (Client/GainFX).
function UI:earnShow(who,ryo,run)
	local first,last=run[1],run[#run]
	self:levelBar(who,first.level,first.from,first.from)
	local ok=pcall(function()
		local FX=require(script.Parent.GainFX)
		local token={};self.earning=token
		local function live() return self.earning==token and self.result.Visible end
		local at=.45
		if ryo>0 then
			self.resultRyo.Text="+0 RYŌ"
			task.delay(at,function()
				if not live() then return end
				FX.play("coin",1)
				FX.roll(function(v) if live() then self.resultRyo.Text=string.format("+%d RYŌ",math.floor(v+.5)) end end,0,ryo,.6)
				task.delay(.5,function() if live() then FX.play("coin",1.12) end end)
			end)
			at+=.75
		end
		local function fill(piece,seconds)
			Tween:Create(self.resultBarGain,TweenInfo.new(seconds,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.new(math.max(0,piece.to-piece.from),0,1,-6)}):Play()
		end
		task.delay(at,function() if live() then fill(first,.5) end end)
		at+=.55
		if last~=first then
			task.delay(at,function()
				if not live() then return end
				FX.play("rise",1,1.6)
				self:levelBar(who,last.level,0,0)
				self.resultKitScale=self.resultKitScale or create("UIScale",self.resultKit,{Scale=1})
				self.resultKitScale.Scale=1.45;self.resultKit.TextColor3=palette.gold
				Tween:Create(self.resultKitScale,TweenInfo.new(.45,Enum.EasingStyle.Back,Enum.EasingDirection.Out),{Scale=1}):Play()
				self.resultBarFlash=self.resultBarFlash or frame(self.resultBar,UDim2.fromScale(0,0),UDim2.fromScale(1,1),palette.gold,1)
				self.resultBarFlash.ZIndex=(self.resultBar.ZIndex or 1)+3
				self.resultBarFlash.BackgroundTransparency=.05
				Tween:Create(self.resultBarFlash,TweenInfo.new(.5,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
				fill(last,.55)
			end)
			at+=.6
		end
		self.earningUntil=os.clock()+at+.1
	end)
	if not ok then self.earningUntil=nil;self:levelBar(who,last.level,last.from,last.to);if ryo>0 then self.resultRyo.Text=string.format("+%d RYŌ",ryo) end end
end
function UI:resultEarned(progress,epoch)
	local p=if type(progress)=="table" then progress else nil
	-- (24/12, DEC-070) the host's purse is this duel's too
	local purse=p and type(p.final)=="table" and (p.final.ryo or 0) or 0
	local thug=p and type(p.thug)=="table" and p.thug or nil
	self.resultGains.Visible=p~=nil and (p.gained or p.learned or (p.ryo or 0)>0 or purse>0 or thug~=nil or p.lossCap~=nil)
	if not self.resultGains.Visible then return end
	local ryo=(p.ryo or 0)+purse
	-- (23/12, François: what is won is SEEN) the first time this card shows its
	-- figures they roll (UI:earnShow); meanwhile they are its own to write
	local show=epoch~=nil and self.earnedEpoch~=epoch
	if show then self.earnedEpoch=epoch end
	local rolling=not show and self.earningUntil~=nil and os.clock()<self.earningUntil
	self.earnedRyo=if thug then nil else ryo -- (what they roll to: Client/FightEnd)
	if not rolling then self.resultRyo.Text=if ryo>0 then string.format("+%d RYŌ",ryo) else "NO RYŌ THIS TIME" end
	-- (19/12, Shop.LossesPaid) past the day's paid defeats
	if p.lossCap and ryo<=0 then self.resultRyo.Text=string.format("DEFEATS PAY NOTHING MORE TODAY (%d PAID)",p.lossCap) end
	-- (DESIGN 26/11, passe 1) a thug's fight: his purse taken, or Ryō left behind
	-- (OUTILLEUR 27/11: « WHAT YOU EARNED » over « HE TOOK 20 RYŌ OFF ») a lost
	-- street fight says what it cost, the loss in red
	self.resultGainsHead.Text=if thug and not thug.won then "WHAT IT COST YOU" else "WHAT YOU EARNED"
	self.resultRyo.TextColor3=if thug and not thug.won then MANGA.red else MANGA.ink
	if thug then
		self.resultRyo.Text=UI.thugLine(thug)
	end
	self.resultFirstWin.Visible=p.firstWin==true
	self.resultRyo.Size=if p.firstWin==true then UDim2.new(1,-330,0,50) else UDim2.new(1,-36,0,50)
	-- (20/11, DEC-043) an aura unlocked by merit (the ladder has its own row,
	-- UI:resultRanked); (24/12) the looks earned on the way: a rank's title…
	local wonText=UI.wonLine(p)
	local id=p.fighter or p.learned
	local def=Fighters[id or ""]
	local who=if def then KitTexts.name(id) else "YOUR KIT"
	if p.learned then
		self.resultKit.Text=who.."'S KIT IS YOURS"
		self.resultGain.Text="";self.resultBar.Visible=false;self.resultLines=nil
		self.resultNext.Text="It's yours."..(if wonText then "  "..wonText else "")
		return
	end
	self.resultBar.Visible=true
	local known=self.kits and type(self.kits.mastery)=="table" and self.kits.mastery[id or ""] or nil
	local after=p.mastery or (type(known)=="number" and known) or 0
	local gain=p.amount or 0
	local need=p.need or Masters.Need
	local every=Masters.PointEvery or 10
	-- the bar is his level's (UI.levelRun)
	local run=UI.levelRun(after,gain)
	if show then self:earnShow(who,if thug then 0 else ryo,run)
	elseif not rolling then self:levelBar(who,run[#run].level,run[#run].from,run[#run].to) end
	self.resultGain.Text=if gain>0 then string.format("+%d XP",gain) else ""
	-- (23/12, seen: five lines of the same weight) what he got is gold, what he
	-- can do now is his chakra's, what is further stays quiet
	local Ink=require(script.Parent.InkLogic)
	local function tone(c,text) return string.format('<font color="#%02X%02X%02X">%s</font>',math.floor(c.R*255+.5),math.floor(c.G*255+.5),math.floor(c.B*255+.5),text) end
	local GOLD=Ink.GOLD
	local chakra=Ink.chakraOf(self.kits and self.kits.ninja and self.kits.ninja.nature)
	local lines={}
	local toPoint=every-(after%every)
	-- (19/11, DEV 6: the server sends what comes next, progress.ahead) the
	-- next node by its name, else the next tree point as before
	local node=p.ahead and p.ahead.node
	if node and node.name then
		local called=UI.loud(require(Shared.Gains).called(node.name))
		table.insert(lines,if (node.mastery or 0)<=0 then tone(chakra,string.format("YOU CAN LEARN %s: MENU, SKILL TREE.",called))
			else string.format("%d XP TO LEARN %s.",node.mastery,called))
	else
		table.insert(lines,string.format("%d XP for your next tree point.",toPoint))
	end
	-- (23/12) the look he is closest to, and by how much (Shared/Gains)
	local wish=UI.wishLine(self.kits,ryo+(if thug and thug.won then thug.ryo or 0 else 0),p.purse)
	if wish then table.insert(lines,if string.sub(wish,1,7)=="YOU CAN" then tone(chakra,wish) else wish) end
	local leads={}
	for _,master in MastersView.leadsTo(id) do
		-- (23/12, the playtest) nor the one he already met and beat (the eight)
		local eight=self.kits and type(self.kits.challenges8)=="table" and self.kits.challenges8.beaten or nil
		if not (self.kits and self.kits.owned and self.kits.owned[master]) and not (type(eight)=="table" and eight[master]) then
			-- (27/11, the OUTILLEUR's human robot: « Naruto, Itachi, Kakashi will
			-- want to meet you », the only screen with their real names) their titles
			table.insert(leads,if Fighters[master] then KitTexts.name(master) else master)
		end
	end
	if #leads>0 then
		local list=if #leads>1 then table.concat(leads,", ",1,#leads-1).." AND "..leads[#leads] else leads[1]
		-- (26/12, a first evening played blind: he had just beaten THE FATED GENIUS, who would « want to meet him at
		-- level 4 ») what the level opens is a kit to win
		local kits="THE KIT"..(if #leads>1 then "S" else "").." OF "..list
		table.insert(lines,if after>=need then tone(chakra,"YOU CAN WIN "..kits..": FIND "..(if #leads>1 then "THEM" else "HIM").." IN KONOHA.") else string.format("AT LEVEL %d: WIN %s.",Masters.levelFor(need),kits))
	end
	if wonText then table.insert(lines,1,tone(GOLD,wonText)) end
	-- (23/12, F80) what beating the one who dared him added to the figure above
	local dared=type(p.challenge)=="table" and p.challenge.won and (p.challenge.amount or 0) or 0
	if dared>0 then table.insert(lines,1,tone(GOLD,string.format("CHALLENGE WON: +%d XP OF IT.",dared))) end
	self.resultLines=lines
	self.resultNext.Text=table.concat(lines,"  ")
end
return UI
