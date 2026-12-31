-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/commandes*.svg, ECRANS.md « Commandes ») CONTROLS: what each
-- key does, for what he has in hand. A keyboard or a pad: four verbs, a key to a line, then a fighter's strings
-- (Client/ControlsKeys). A finger: his own buttons where his thumbs find them, over what he was doing, darkened; the strings are
-- another word (Client/ControlsThumbs). The page follows his hands.
-- The page is the duels' own (Client/DuelPage) without its row of words but under a finger. Client/ControlsSheet holds it.
--   C.open(sheet), page:show(kit), :hide(), :shown(), :back()
-- Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local P=setmetatable({},{__index=Page})
P.__index=P
-- the mock-ups' places: the duels' own; `more`: the third way out (its key, its word), as the others follow one another
P.WIDE=table.clone(Page.WIDE);P.WIDE.more={397.4,838,28,437.4,858,20};P.WIDE.also={700,838,28,12,858,20,44};P.WIDE.tabs={524,98,21,38,8,9}
P.PHONE=table.clone(Page.PHONE);P.PHONE.title={76,12,24};P.PHONE.tabs={272,32,15,24,6,6}
P.SPEC={name="ControlsPage",title="CONTROLS",first="keys",tabs={{id="thumbs",name="Your buttons"},{id="strings",name="Strings"}},
	new={keys="ControlsKeys",thumbs="ControlsThumbs",strings="ControlsThumbs"}}
P.VEIL=.80 -- the night over what he was doing, behind his buttons
P.KITS={} -- the order « Another fighter » goes round (Shared/Masters)
pcall(function() P.KITS=require(Shared.Masters).Kits end)

function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
-- (pure) The one after `kit`, round the village.
function P.after(kit:string?):string
	local at=table.find(P.KITS,kit or "") or 0
	return P.KITS[at%#P.KITS+1]
end

function P.open(sheet)
	-- (it opens over any screen, a duel's too: a sheet of its own, over them all, under what someone says or asks him)
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelControls";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=91;gui.Enabled=false
	gui.Parent=sheet.root.Parent.Parent
	local self=Page.new(gui,require(script.Parent.Glass).sheet(gui,"NinjaDuelControlsGlass",-1),{back=function() if sheet.options.close then sheet.options.close() end end},P.SPEC,P)
	self.sheet=sheet
	self.moreKey=F.key(self.root,I.C.ivory,I.C.ink);self.moreWord=F.words(self.root,20,"half",Page.PALE,{Name="More",Text="",ZIndex=6})
	self.moreButton=self:press("Third",function() self:more() end)
	-- (31/12, the DESIGN) two keys of the village, after the ways out: said, not pressed
	self.also={}
	for i,q in {{"M","The map"},{"H","Hide the screen"}} do self.also[i]={key=F.key(self.root,I.C.ivory,I.C.ink),letter=q[1],word=F.words(self.root,20,"half",I.C.ivory,{Name="Also"..i,Text=q[2],ZIndex=6})} end
	return self
end
-- Its ground: the night, its dots, its ridges; under his buttons, only a veil.
function P:paper(ground)
	self.dots=I.draw(ground,"band",I.C.ivory,{ImageTransparency=1,ZIndex=1})
	self.ridges=I.draw(ground,"ridges",Page.RIDGES,{ImageTransparency=1,ZIndex=2})
end
function P:spread(L)
	I.band(self.dots,L.phone,L.u,L.glass.X)
	local g=L.M.ridges;self.ridges.Size=UDim2.fromOffset(L.glass.X,L.px(g[2]));self.ridges.Position=UDim2.fromOffset(0,L.off.Y+L.low(g[1]))
end
function P:dawn(t:number,_t1:number)
	-- (`night`: from the veil to the whole night, as he turns to the strings)
	local ease=Page.ease
	local k=self.night.x
	self.ground.BackgroundTransparency=1-(P.VEIL+(1-P.VEIL)*k)*ease(t,0,.16)
	self.dots.ImageTransparency=1-.08*k*ease(t,.1,.3);self.ridges.ImageTransparency=1-.26*k*ease(t,.04,.3)
end

-- ------------------------------------------------------------------ on, off
-- The word this hand is shown: a finger keeps the one it is at, and finds its buttons first when it opens the page.
function P:mine():string
	if Page.hand()~="touch" then return "keys" end
	return if self.tab=="strings" then "strings" else "thumbs"
end
function P:show(kit:string?)
	self.kit=if kit and table.find(P.KITS,kit) then kit else (self.kit or P.KITS[1])
	self.tab=nil
	local tab=self:mine()
	self.night={x=if tab=="thumbs" then 0 else 1,v=0}
	self.gui.Enabled=true
	Page.show(self,nil,tab)
end
function P:hide()
	if not self.open then return end
	Page.hide(self)
	self.gui.Enabled=false
	K.sound("close")
end
function P:second() self.kit=P.after(self.kit);K.sound("paper");self:refresh() end
function P:more() local part=self.part;if part and part.next and part.more then part:next(1) end end
function P:key(key,processed:boolean?)
	if key==Enum.KeyCode.ButtonB then self:back();return end
	if key==Enum.KeyCode.ButtonX then self:more();return end
	if not processed then
		if key==Enum.KeyCode.B or key==Enum.KeyCode.N then self:back();return end
		if key==Enum.KeyCode.E then self:more();return end
	end
	local x=if key==Enum.KeyCode.DPadLeft then -1 elseif key==Enum.KeyCode.DPadRight then 1 else 0
	if x~=0 and self.part.next then self.part:next(x);return end
	Page.key(self,key,processed)
end

-- ------------------------------------------------------------------ places
function P:lay()
	if self.laid==self:seal() then return end
	Page.lay(self)
	local L=self.L
	local words=self.tab~="keys"
	for _,q in self.tabWords do q.word.Visible=words;q.button.Visible=words end
	self.under.Visible=words
	-- the third way out: more of his strings
	local m=if L.phone then nil else P.WIDE.more
	local says=self.part.more
	local on=m~=nil and says~=nil
	self.moreWord.Visible=on;self.moreButton.Visible=on;self.moreKey.cap.Visible=on
	if on then
		local letter=if L.hand=="pad" then Controls.face("X") else Controls.cap("E")
		local kx=L.px(m[1])
		self.moreKey.z=math.max(L.px(m[3]),Page.KEY);self.moreKey.for_=nil;F.write(self.moreKey,letter);self.moreKey.cap.Position=UDim2.fromOffset(kx,L.low(m[2]+m[3]/2)-self.moreKey.z/2)
		local x=kx+self.moreKey.cap.Size.X.Offset+L.px(12)
		L.put(self.moreWord,x,L.low(m[5]),L.size(m[6]),says)
		local tall=math.max(L.px(48),48)
		self.moreButton.Size=UDim2.fromOffset(math.max(self.moreWord.TextBounds.X+x-kx+L.px(20),48),tall);self.moreButton.Position=UDim2.fromOffset(kx-L.px(8),L.low(m[2]+m[3]/2)-tall/2)
	end
	local a=if L.phone or L.hand~="keys" or self.tab~="keys" then nil else P.WIDE.also
	local x=a and math.max(L.px(a[1]),if on then self.moreButton.Position.X.Offset+self.moreButton.Size.X.Offset+L.px(20) else 0) or 0
	for _,q in self.also do
		q.key.cap.Visible=a~=nil;q.word.Visible=a~=nil
		if a then
			q.key.z=math.max(L.px(a[3]),Page.KEY);q.key.for_=nil;F.write(q.key,if q.letter=="M" then "M" else Controls.cap(q.letter));q.key.cap.Position=UDim2.fromOffset(x,L.low(a[2]+a[3]/2)-q.key.z/2)
			x+=q.key.cap.Size.X.Offset+L.px(a[4]);L.put(q.word,x,L.low(a[5]),L.size(a[6]));x+=q.word.TextBounds.X+L.px(a[7])
		end
	end
	self.laid=self:seal()
end
function P:seal():string
	local part=self.part
	return table.concat({Page.seal(self),tostring(self.kit),tostring(part and part.more),math.floor(self.moreWord.TextBounds.X),math.floor(self.also[1].word.TextBounds.X),part and part.measured and part:measured() or 0},"|")
end
function P:step(dt:number)
	-- another thing in his hands: its own page
	local tab=self:mine()
	if tab~=self.tab then self:turnTo(tab) end
	local to=if tab=="thumbs" then 0 else 1
	if self.night.x~=to then K.spring(self.night,to,if self.still then 0 else .2,dt);self.rested=nil end
	Page.step(self,dt)
	local way=self.backWord.TextTransparency
	if not self.L.phone and self.moreWord.TextTransparency~=way then self.moreWord.TextTransparency=way;self.moreKey.cap.BackgroundTransparency=way;self.moreKey.text.TextTransparency=way end
	if not self.L.phone and self.also[1].word.TextTransparency~=way then for _,q in self.also do q.word.TextTransparency=way;q.key.cap.BackgroundTransparency=way;q.key.text.TextTransparency=way end end
end
return P
