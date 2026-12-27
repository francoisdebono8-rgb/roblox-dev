-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/inscription*.svg, ECRANS.md « Inscription au tournoi ») THE
-- TOURNAMENT, before it: everyone enters with 100 points, all his techniques are open, he chooses what comes with him. « Ce qu'il
-- emporte pend sur le fil, ce qu'il laisse reste dans le noir. » The page is the duels' own (Client/DuelPage) without its row of
-- words; what hangs on it is Client/EntryPack's. Client/CupEntry holds it: who opens and closes it speaks to that one, the rules
-- are there.
--   P.open(entry), page:show(), :hide(), :shown(), :back()
-- It sends what that page sent (CupStart). Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Controls=require(Shared.Controls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Page=require(script.Parent.DuelPage)
local P=setmetatable({},{__index=Page})
P.__index=P
-- the mock-ups' places: the duels' own; its three ways: his best choice, empty it, back
P.WIDE=table.clone(Page.WIDE);P.WIDE.title={64,46,50};P.WIDE.back={960,818,28,1000,840,20};P.WIDE.other={820,818,28,860,840,20};P.WIDE.best={580,818,28,620,840,20}
P.PHONE=table.clone(Page.PHONE);P.PHONE.title={76,12,24};P.PHONE.best={300,366,15};P.PHONE.empty={470,366,15}
P.SPEC={name="EntryPage",title="TOURNAMENT",first="pack",tabs={{id="pack",name=""}},new={pack="EntryPack"},second="Y"}

function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
function P.open(entry)
	local gui=entry.gui
	local glass=K.glassOf(gui)
	local self=Page.new(gui,if glass~=gui then glass else nil,{back=function() entry:hide() end},P.SPEC,P)
	self.entry=entry
	self.root.ZIndex=78
	if glass==gui then self.ground.ZIndex=77 end
	self.backWord.TextColor3=Page.PALE
	self.bestKey=F.key(self.root,I.C.ivory,I.C.ink);self.bestWord=F.words(self.root,20,"half",I.C.ivory,{Name="Best",Text="Best choice for me",ZIndex=6})
	self.bestButton=self:press("Best",function() self:best() end)
	return self
end
function P:best() if self.part then self.part:best() end end
function P:second() if self.part then self.part:empty() end end
function P:turn(step:number) if self.part then self.part:turn(step) end end
function P:hide()
	if not self.open then return end
	Page.hide(self)
	K.sound("close")
end
function P:key(key,processed:boolean?)
	local E=Enum.KeyCode
	if key==E.ButtonB or key==E.Escape then self:back();return end
	if key==E.ButtonX then self:best();return end
	if key==E.ButtonY then self:second();return end
	if processed then return end
	if key==E.B or key==E.N then self:back() elseif key==E.X then self:best() elseif key==E.Y then self:second() elseif key==E.E then self.part:turn(1)
	elseif key==E.Return or key==E.KeypadEnter or key==E.Space then self.part:go()
	else
		local x=if key==E.Left or key==E.A then -1 elseif key==E.Right or key==E.D then 1 else 0
		local y=if key==E.Up or key==E.W then -1 elseif key==E.Down or key==E.S then 1 else 0
		if x~=0 or y~=0 then self.part:move(x,y) end
	end
end

-- ------------------------------------------------------------------ places
-- (a window wider or taller than the drawing: all of it stays together, in the middle; its ways out stay at the foot)
function P.shift(L):(number,number)
	if L.phone then return 0,0 end
	return math.max(0,(L.view.X-L.M.w*L.u)/2),math.max(0,(L.view.Y-L.M.h*L.u)/2)
end
function P:spread(L)
	Page.spread(self,L)
	local over,down=P.shift(L)
	local b=self.part.brush
	self.brush.Position=UDim2.fromOffset(L.off.X+over+L.px(b[2]*L.M.w),L.off.Y+down+L.px(b[3]*L.M.h))
end
P.UNDER=58 -- px: under Roblox's own buttons
function P:lay()
	if self.laid==self:seal() then return end
	Page.lay(self)
	local L=self.L
	local M,px,low=L.M,L.px,L.low
	local over=P.shift(L)
	-- its name: where it is drawn; no room beside Roblox's own buttons, under them
	local x,y=over+px(M.title[1])+(if over>L.push then 0 else L.push-over),px(M.title[2])
	if L.push>0 and x+self.name.width>self.part:starts(L)-px(12) then x,y=over+px(if L.phone then M.disc[1] else M.title[1]),math.max(y,P.UNDER) end
	self.name.gui.Position=UDim2.fromOffset(x,y)
	self.tabWords[1].word.Visible=false;self.tabWords[1].button.Visible=false;self.under.Visible=false
	local finger=L.hand=="touch"
	-- (the server knows the best for him: without it, nothing is offered)
	local offers=self.entry.bestNodes~=nil
	self.bestWord.Visible=offers;self.bestButton.Visible=offers
	self.bestKey.cap.Visible=offers and not L.phone and not finger
	local tall=math.max(px(48),44)
	if L.phone then
		-- (under a finger: two bare words)
		local B,N=M.best,M.empty
		local function bare(word,b,at,q)
			L.put(word,at,low(q[2]),L.size(q[3]))
			b.Position=UDim2.fromOffset(at-6,low(q[2])-L.size(q[3])*.36-22);b.Size=UDim2.fromOffset(math.max(word.TextBounds.X+12,44),44)
			return at+word.TextBounds.X
		end
		bare(self.bestWord,self.bestButton,L.right(B[1]),B)
		self.otherWord.Visible=true;self.otherButton.Visible=true
		bare(self.otherWord,self.otherButton,L.right(N[1]),N)
	else
		-- three ways at the foot, one after the other: on a small window each waits for the end of the one before
		local from=0
		for _,q in {{self.bestKey,self.bestWord,self.bestButton,M.best,"X"},{self.otherKey,self.otherWord,self.otherButton,M.other,"Y"},{self.backKey,self.backWord,self.backButton,M.back,"B"}} do
			local k,word,b,G=q[1],q[2],q[3],q[4]
			if not word.Visible then continue end
			local x=math.max(over+px(G[1]),from)
			local at=over+px(G[4])
			if k.cap.Visible then
				k.z=math.max(px(G[3]),Page.KEY);k.for_=nil;F.write(k,if L.hand=="pad" then Controls.face(q[5]) else Controls.cap(q[5]))
				k.cap.Position=UDim2.fromOffset(x,low(G[2]+G[3]/2)-k.z/2)
				at=x+k.cap.Size.X.Offset+px(G[4]-G[1]-G[3])
			else at=math.max(at,from);x=at end
			L.put(word,at,low(G[5]),L.size(G[6]))
			local to=at+word.TextBounds.X
			b.Position=UDim2.fromOffset(x-px(8),low(G[2]+G[3]/2)-tall/2);b.Size=UDim2.fromOffset(math.max(to-x+px(16),44),tall)
			from=to+px(18)
		end
	end
	self.laid=self:seal()
end
function P:seal():string
	local part=self.part
	return table.concat({Page.seal(self),math.floor(self.bestWord.TextBounds.X),part and part.measured and part:measured() or 0},"|")
end
function P:step(dt:number)
	Page.step(self,dt)
	local way=self.otherWord.TextTransparency
	if self.bestWord.TextTransparency~=way then self.bestWord.TextTransparency=way;self.bestKey.cap.BackgroundTransparency=way;self.bestKey.text.TextTransparency=way end
end
return P
