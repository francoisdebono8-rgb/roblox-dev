-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/tournoi*.svg, ECRANS.md « Tournoi ») THE TOURNAMENT, between
-- two of its duels: the hill, the eight at its foot, the gate at the end of the way. The page is the duels' own (Client/DuelPage)
-- without its row of words; the hill is Client/CupHill's. Client/CupScreen holds it: it is told what the server says there, and
-- what it asks for is what that page asked for (CupFight, CupLeave, CupStart, StoryFinal), with one more: CupOthers.
--   P.open(screen), page:tell(cup,waits), :hide(), :shown(), :back()
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local Page=require(script.Parent.DuelPage)
local P=setmetatable({},{__index=Page})
P.__index=P
P.WIDE=table.clone(Page.WIDE);P.WIDE.title={64,46,50};P.WIDE.other={322,838,28,362,858,20}
P.PHONE=table.clone(Page.PHONE);P.PHONE.title={76,12,24}
P.SPEC={name="CupPage",title="TOURNAMENT",first="hill",tabs={{id="hill",name=""}},new={hill="CupHill"}}
P.UNDER=58 -- px: under Roblox's own buttons (Client/EntryInk)

function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
function P.open(screen)
	local gui=screen.ui.gui
	local glass=K.glassOf(gui)
	local self=Page.new(gui,if glass~=gui then glass else nil,nil,P.SPEC,P)
	self.screen=screen
	return self
end
-- Its ground: the night, its dots, its ridges; the brush and the gate are the hill's.
function P:paper(ground)
	self.dots=I.draw(ground,"band",Page.PALE,{ImageTransparency=.92,ZIndex=1})
	self.ridges=I.draw(ground,"ridges",Page.RIDGES,{ImageTransparency=.74,ZIndex=2})
end
function P:spread(L)
	I.band(self.dots,L.phone,L.u,L.glass.X)
	local g=L.M.ridges;self.ridges.Size=UDim2.fromOffset(L.glass.X,L.px(g[2]));self.ridges.Position=UDim2.fromOffset(0,L.off.Y+L.low(g[1]))
end
function P:dawn(t:number,_t1:number)
	local ease=Page.ease
	self.ground.BackgroundTransparency=1-ease(t,0,.16)
	self.dots.ImageTransparency=1-.08*ease(t,.1,.3);self.ridges.ImageTransparency=1-.26*ease(t,.04,.3)
end
-- (pure) What is to be drawn of it: the same twice is not drawn again.
function P.tag(cup,waits:boolean?):string
	local out={tostring(cup.me),tostring(cup.seats and cup.seats[cup.me]),tostring(cup.over==true),tostring(cup.out==true),tostring(waits==true),tostring(cup.own and cup.own.match),tostring(cup.reward and cup.reward.ryo)}
	for m=1,7 do table.insert(out,tostring((cup.winners or {})[m])) end
	return table.concat(out,"|")
end
-- What the server says of it; `waits`: he has won, and its host waits for him.
function P:tell(cup,waits:boolean?)
	local tag=P.tag(cup,waits)
	self.cup,self.waits=cup,waits==true
	if not self.open then self.told=tag;self:show() elseif self.told~=tag then self.told=tag;self.part:fill() end
end
-- Out of it: asked first while he is still in it (Client/CupScreen).
function P:back() if not self.part.said or self.part.state.over or self.part.state.out then K.sound("close");self.screen.send("CupLeave",{}) else self.screen:press("leave") end end
function P:key(key,processed:boolean?)
	-- (while it asks whether he is sure, nothing under it hears: Client/PageAsk)
	if require(script.Parent.PageAsk).q then return end
	local E=Enum.KeyCode
	if key==E.ButtonB or ((key==E.B or key==E.N) and not processed) then self:back();return end
	Page.key(self,key,processed)
end
function P:lay()
	if self.laid==self:seal() then return end
	-- (what its words say is known before they are laid)
	Page.lay(self)
	local L=self.L
	local M,px=L.M,L.px
	self.tabWords[1].word.Visible=false;self.tabWords[1].button.Visible=false;self.under.Visible=false
	-- its name: no room beside Roblox's own buttons, it goes under them, and what is written under it with it
	local down=0
	if L.push>0 and px(M.title[1])+L.push+self.name.width>self.part:starts(L)-px(12) then
		down=math.max(0,P.UNDER-px(M.title[2]))
		self.name.gui.Position=UDim2.fromOffset(px(if L.phone then M.disc[1] else M.title[1]),px(M.title[2])+down)
	end
	if self.under_~=down then self.under_=down;self.part:lay(L) end
	self.laid=self:seal()
end
function P:seal():string
	local part=self.part
	return table.concat({Page.seal(self),part and part.measured and part:measured() or 0,if part and part.said then tostring(part.said.watch) else ""},"|")
end
return P
