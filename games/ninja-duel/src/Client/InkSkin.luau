-- (DESIGN 18/12, François: « il faut maintenant appliquer ça à tous les
-- systèmes du jeu ») The ink identity of Konoha's walk (Client/InkHud, version
-- 2 validated 18/12) carried over every other screen of the game: the duel,
-- the tree, the shop, the wardrobe, the creation, the masters' cards and
-- scenes, the racket, the settings, the big map, the results, the ranks, the
-- eight and the quests.
--
-- One skin, not a second set of screens: each screen keeps its structure and
-- its code; what changes is the matter, by the same rules everywhere:
--   * the aged paper of a card or a page becomes a wash of ink over the game
--     (text on it turns cream, its ink border a faint cream line);
--   * a button in ink keeps its ink, a little see-through, ringed with a thin
--     line of the player's chakra; a red button (the
--     action) takes his chakra with ink letters; the red stays for the seal,
--     the opponent and the damage;
--   * the brush capitals (Bangers) become the cut titles' face (Oswald Bold);
--   * the dot screentone and the manga ink frames go.
-- Small pieces (keycaps, bars, fills, pips under 30 px) are left as they are,
-- and so is anything under Client/InkHud. The pure rules: InkSkin.background,
-- InkSkin.text (tests/InkSkin.spec).
local Ink=require(script.Parent.InkLogic)

local S={}
S.INK=Color3.fromRGB(20,16,17)
S.CREAM=Color3.fromRGB(242,237,228)
S.SOFT=Color3.fromRGB(205,199,190)
S.RED_TEXT=Color3.fromRGB(255,138,122)
S.WASH=.24      -- a paper card's ink wash
-- (23/12, the playtest: the screen behind a page read through it) a page, not
-- a card: this wide and this tall (px), almost no wash.
S.PAGE={w=620,h=420,wash=.03}
-- (pure, 23/12: on a phone a page is under 420 tall, the street read through it)
-- `view`: the window's height.
S.view=nil
function S.isPage(w:number,h:number):boolean
	return w>=S.PAGE.w and h>=(if S.view then math.min(S.PAGE.h,S.view*.82) else S.PAGE.h)
end
-- An empty gauge (a frame named « Track ») on the ink: a well, darker than its
-- fill. Left cream it looked full.
S.WELL=Color3.fromRGB(70,60,56)
S.MIN=30        -- below this (px, either side) a piece keeps its colours

local function rgb(c) return c.R*255,c.G*255,c.B*255 end
function S.isPaper(c:Color3):boolean
	local r,g,b=rgb(c)
	return r>=200 and g>=188 and b>=165 and r-b<=70
end
function S.isInk(c:Color3):boolean
	local r,g,b=rgb(c)
	return math.max(r,g,b)<=62
end
function S.isRed(c:Color3):boolean
	local r,g,b=rgb(c)
	return r>=160 and g<=70 and b<=70
end
function S.isBrown(c:Color3):boolean
	local r,g,b=rgb(c)
	return r>=80 and r<=110 and g>=65 and g<=95 and b>=55 and b<=85
end

-- (pure) A background: its new colour and transparency, or nil to keep it.
-- `kind` is "button" or "frame"; `w`,`h` its size in px; `chakra` his colour.
-- (23/12, the playtest: in a small window the shop's tabs fell under MIN, some
-- cream and some in ink) A wide button is a button however low it is.
function S.small(kind:string,w:number,h:number):boolean
	return w<S.MIN or h<(if kind=="button" and w>=90 then 18 else S.MIN)
end
function S.background(color:Color3,transparency:number,kind:string,w:number,h:number,chakra:Color3)
	if transparency>=.6 or S.small(kind,w,h) then return nil end
	if S.isPaper(color) then
		return S.INK,math.max(transparency,if kind=="frame" and S.isPage(w,h) then S.PAGE.wash else S.WASH),"paper"
	end
	if kind=="button" and S.isRed(color) then
		return chakra,transparency,"action"
	end
	if kind=="button" and S.isInk(color) then
		return S.INK,math.max(transparency,.22),"ink"
	end
	return nil
end
-- (pure) A text's colour on a dark ground (`onAction`: on a chakra button).
function S.text(color:Color3,onAction:boolean?):Color3?
	if onAction then return S.INK end
	if S.isInk(color) then return S.CREAM end
	if S.isBrown(color) then return S.SOFT end
	if S.isRed(color) then return S.RED_TEXT end
	return nil
end

-- ------------------------------------------------------------------ the watch
local TITLE=Font.new("rbxasset://fonts/families/Oswald.json",Enum.FontWeight.Bold)
-- The tools' own screens (dev panels, inspectors, clip assist) keep their
-- look: matched by their names' shape, so the normal place names none of them.
local function toolScreen(name)
	return string.find(name,"Dev",1,true)~=nil or string.find(name,"Inspector",1,true)~=nil or string.find(name,"ClipAssist",1,true)~=nil
end
local okA,UIAssets=pcall(function() return require(game:GetService("ReplicatedStorage").NinjaDuel.UIAssets) end)
local function asset(name) return okA and UIAssets.id and UIAssets.id(name) or nil end
local PAPER_IMAGES,GONE_IMAGES={},{}
for _,n in {"paper_9s","paper_tag_9s"} do local id=asset(n);if id then PAPER_IMAGES[id]=true end end
for _,n in {"halftone_tile","ink_frame_9s"} do local id=asset(n);if id then GONE_IMAGES[id]=true end end

function S.new()
	local self=setmetatable({done=setmetatable({},{__mode="k"}),grounds=setmetatable({},{__mode="k"}),sized=setmetatable({},{__mode="k"}),actions={},inks={}},{__index=S})
	self.chakra=Ink.chakraOf(nil)
	pcall(function()
		local cam=workspace.CurrentCamera
		local function view() S.view=cam.ViewportSize.Y end
		view();cam:GetPropertyChangedSignal("ViewportSize"):Connect(view)
	end)
	return self
end
-- (DESIGN 25/12) The screens after the audit keep their own colours (Client/PageKit), whatever hangs from them; so do the
-- street's ink HUD, the round minimap (Client/MiniMap's own ink style), the page of duels (painted by its own module) and the
-- jutsu's paper scrolls (black pictograms, their cost in blue).
-- (27/12, seen at 2560 x 1080: on a page that was not in this list, an ivory key, over MIN there, turned to ink on the night)
-- tests/InkSkin reads every page made with the DESIGN's kit and asks that it is here.
S.OWN={}
for _,n in {"InkHud","MiniMap","DuelBoard","PaperTag",
	"PageMenu","Dressing4","DressingCover","Dojo4","DojoCover","FightHud","FightEnd","FightEndGround","FightPoster",
	"FightPosterGround","RankUp","RankUpGround","RankPath","RankPathGround","GainLevelGround","NinjaDuelSay",
	"NinjaDuelInvite","NinjaDuelAsk","NinjaDuelAskGlass","NinjaDuelCurtain","NinjaDuelCurtainGlass","NinjaDuelTalk",
	"NinjaDuelTalkGlass","PickPage","PickPageGround","DuelPage","DuelPageGround","CreatorPage","CreatorGround","NinjaDuelRacket","NinjaDuelRacketGlass","NinjaDuelModel","DojoInk","DojoInkGround","MarketPage","MarketPageGround","SettingsPage","SettingsGround","NinjaDuelControls","NinjaDuelControlsGlass","ControlsPage","ControlsPageGround","EntryPage","EntryPageGround","CupPage","CupPageGround","ShopPage","ShopPageGround"} do S.OWN[n]=true end
function S:skipped(gui)
	local node=gui
	while node do
		if S.OWN[node.Name] then return true end
		node=node.Parent
	end
	-- (a piece that keeps its own colours: the result's stamp, paper and red)
	if gui.GetAttribute and gui:GetAttribute("OwnColors") then return true end
	-- (23/12, seen in the game: cream names on a cream map) the names written on
	-- the drawn village stay in ink, their paper edge round them
	if gui:IsA("TextLabel") and gui:FindFirstAncestor("Village") then return true end
	local sg=gui:FindFirstAncestorWhichIsA("ScreenGui")
	return sg~=nil and toolScreen(sg.Name)
end
-- The nearest ground behind a text: "dark", "action" or nil (over the game).
function S:groundOf(gui)
	local node=gui
	while node and node:IsA("GuiObject") do
		local mark=self.grounds[node]
		if mark=="action" then return "action" end
		if mark then return "dark" end
		if node.BackgroundTransparency<.5 then
			return if S.isInk(node.BackgroundColor3) then "dark" else nil
		end
		node=node.Parent
	end
	return nil
end
function S:paintText(gui)
	if not (gui:IsA("TextLabel") or gui:IsA("TextButton") or gui:IsA("TextBox")) then return end
	-- (23/12) a page paints every word it holds: the ones that keep their ink too
	if self:skipped(gui) then return end
	if gui.Font==Enum.Font.Bangers then pcall(function() gui.FontFace=TITLE end) end
	-- a text with its own paper ground stays as it is (a keycap)
	if gui.BackgroundTransparency<.5 and S.isPaper(gui.BackgroundColor3) and not self.grounds[gui] then return end
	local ground=self:groundOf(gui)
	if not ground then return end
	local c=S.text(gui.TextColor3,ground=="action")
	if c and c~=gui.TextColor3 then self.busy=true;gui.TextColor3=c;self.busy=false end
end
-- A painted inner border (a hollow frame lined in red or ink) inside a
-- ground now in ink: a faint cream line, not a manga frame.
local function soften(root)
	for _,f in root:GetChildren() do
		if f:IsA("Frame") and f.BackgroundTransparency>=.9 then
			for _,c in f:GetChildren() do
				if c:IsA("UIStroke") and (S.isRed(c.Color) or S.isInk(c.Color)) then
					c.Color=S.CREAM;c.Transparency=math.max(c.Transparency,.78);c.Thickness=math.min(c.Thickness,1.5)
				end
			end
		end
	end
end
S.soften=soften
-- The empty part of a gauge laid on a ground now in ink.
function S:paintTrack(gui)
	if gui.Name~="Track" or not gui:IsA("Frame") or not S.isPaper(gui.BackgroundColor3) or not gui.Parent then return end
	if self:groundOf(gui.Parent)~="dark" then return end
	self.busy=true;gui.BackgroundColor3=S.WELL;self.busy=false
end
-- A page is known by its size, and it has none until its screen is shown
-- (seen in the game 23/12: painted as a card, the street read through the
-- tree): its wash is settled again each time its size changes.
function S:settleWash(gui)
	if self.grounds[gui]~="paper" or not gui:IsA("Frame") then return end
	local size=gui.AbsoluteSize
	local page=S.isPage(size.X,size.Y)
	local alpha=gui.BackgroundTransparency
	local want=if page and math.abs(alpha-S.WASH)<.005 then S.PAGE.wash elseif not page and math.abs(alpha-S.PAGE.wash)<.005 then S.WASH else nil
	if want then self.busy=true;gui.BackgroundTransparency=want;self.busy=false end
end
function S:paintGround(gui)
	if gui.Name=="Track" then self:paintTrack(gui) return end
	if not gui:IsA("GuiObject") or gui:IsA("ScrollingFrame") and gui.BackgroundTransparency>=.6 then return end
	local size=gui.AbsoluteSize
	local kind=if gui:IsA("GuiButton") then "button" else "frame"
	local color,alpha,mark=S.background(gui.BackgroundColor3,gui.BackgroundTransparency,kind,size.X,size.Y,self.chakra)
	if color then
		self.busy=true
		gui.BackgroundColor3=color;gui.BackgroundTransparency=alpha
		self.busy=false
		self.grounds[gui]=mark
		if mark=="paper" and kind=="frame" and not self.sized[gui] then
			self.sized[gui]=true
			gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:settleWash(gui) end)
		end
		if mark=="action" then self.actions[gui]=true
		elseif mark=="ink" then
			-- its ring: a thin line of his chakra
			local ring=gui:FindFirstChild("InkRing")
			if not ring then
				for _,c in gui:GetChildren() do if c:IsA("UIStroke") and c.ApplyStrokeMode==Enum.ApplyStrokeMode.Border then ring=c break end end
			end
			if not ring then ring=Instance.new("UIStroke");ring.Name="InkRing";ring.ApplyStrokeMode=Enum.ApplyStrokeMode.Border;ring.Parent=gui end
			ring.Color=self.chakra;ring.Transparency=.35;ring.Thickness=2
			self.inks[gui]=ring
		end
		-- its ink border: a faint cream line
		for _,c in gui:GetChildren() do
			if mark~="ink" and c:IsA("UIStroke") and c.ApplyStrokeMode==Enum.ApplyStrokeMode.Border and S.isInk(c.Color) then
				c.Color=S.CREAM;c.Transparency=math.max(c.Transparency,.84);c.Thickness=math.min(c.Thickness,1.5)
			end
		end
		if mark~="action" then soften(gui) end
		for _,d in gui:GetDescendants() do
			self:paintText(d)
			if d.Name=="Track" and d:IsA("GuiObject") then self:paintTrack(d) end
		end
	end
	if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
		-- a pictogram drawn in ink, now on ink: cream
		if S.isInk(gui.ImageColor3) and not PAPER_IMAGES[gui.Image] and self:groundOf(gui.Parent)=="dark" then
			self.busy=true;gui.ImageColor3=S.CREAM;self.busy=false
		end
		if PAPER_IMAGES[gui.Image] then gui.ImageColor3=S.INK;gui.ImageTransparency=math.max(gui.ImageTransparency,S.WASH);self.grounds[gui]="paper"
			if gui.Parent then soften(gui.Parent) end
			for _,d in gui.Parent and gui.Parent:GetDescendants() or {} do
				self:paintText(d)
				if d~=gui and (d:IsA("ImageLabel") or d:IsA("ImageButton")) and S.isInk(d.ImageColor3) and not PAPER_IMAGES[d.Image] then d.ImageColor3=S.CREAM end
			end
		elseif GONE_IMAGES[gui.Image] then gui.ImageTransparency=1 end
	end
end
-- (23/12, seen in Studio: the stamp WIN, the week's « +25 », still in the old slanted
-- hand) What keeps its own colours takes the title's face all the same.
function S:face(gui)
	if (gui:IsA("TextLabel") or gui:IsA("TextButton")) and gui.Font==Enum.Font.Bangers and gui:GetAttribute("OwnColors") then
		pcall(function() gui.FontFace=TITLE end)
	end
end
function S:visit(gui)
	if self.done[gui] or not gui:IsA("GuiObject") then return end
	if self:skipped(gui) then self:face(gui) return end
	self.done[gui]=true
	self:paintGround(gui)
	self:paintText(gui)
	-- the screens set their colours again on a state change: skin them again
	gui:GetPropertyChangedSignal("BackgroundColor3"):Connect(function()
		if self.busy then return end
		self.grounds[gui]=nil;self.actions[gui]=nil;self.inks[gui]=nil
		self:paintGround(gui)
		-- (23/12) its own words too: TURN OFF kept the ink letters of LEARN, on ink
		self:paintText(gui)
	end)
	if gui:IsA("TextLabel") or gui:IsA("TextButton") then
		gui:GetPropertyChangedSignal("TextColor3"):Connect(function() if not self.busy then self:paintText(gui) end end)
	end
	if gui:IsA("ImageLabel") or gui:IsA("ImageButton") then
		gui:GetPropertyChangedSignal("Image"):Connect(function() self:paintGround(gui) end)
		gui:GetPropertyChangedSignal("ImageColor3"):Connect(function() if not self.busy then self:paintGround(gui) end end)
	end
	-- (a piece laid out later: its size decides)
	local first=gui.AbsoluteSize
	local kind=if gui:IsA("GuiButton") then "button" else "frame"
	if S.small(kind,first.X,first.Y) then
		local conn
		conn=gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			local sz=gui.AbsoluteSize
			if not S.small(kind,sz.X,sz.Y) then conn:Disconnect();if not self.grounds[gui] then self:paintGround(gui);self:paintText(gui) end end
		end)
	end
end
function S:watch(root)
	for _,d in root:GetDescendants() do task.defer(self.visit,self,d) end
	root.DescendantAdded:Connect(function(d) task.defer(self.visit,self,d) end)
end
-- His chakra on the buttons (Player attribute NinjaNature).
function S:paint(nature)
	local ck=Ink.chakraOf(nature)
	if ck==self.chakra then return end
	self.chakra=ck
	self.busy=true
	for g in self.actions do if g.Parent then g.BackgroundColor3=ck end end
	for g,ring in self.inks do if g.Parent and typeof(ring)=="Instance" then ring.Color=ck end end
	self.busy=false
end
-- Starts the skin over the player's screens (Client/Main).
function S.start()
	local Players=game:GetService("Players")
	local player=Players.LocalPlayer
	local pg=player:WaitForChild("PlayerGui")
	local skin=S.new()
	skin:paint(player:GetAttribute("NinjaNature"))
	player:GetAttributeChangedSignal("NinjaNature"):Connect(function() skin:paint(player:GetAttribute("NinjaNature")) end)
	skin:watch(pg)
	return skin
end
return S
