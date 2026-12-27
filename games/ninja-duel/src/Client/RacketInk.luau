-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/choix*.svg, ECRANS.md « Un choix ») A thief bars his
-- way: the thief himself, near, fists up, what he says over his shoulder, three strokes of the brush (Client/ChoiceInk), and
-- a stroke that burns down in the time the server gives him. The street stays there, a little out of sight; he can still walk.
-- It takes the place of Client/RacketPanel's card, which keeps the offer, the answer and the clock: this one only shows them.
--   Racket.new(panel)      panel: {r, choose(choice), left(now) -> (s left, of how many), burn()}
--   page:show() page:hide() page:shown() page:holds()
-- Presentation only.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local UIS=game:GetService("UserInputService")
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Choice=require(script.Parent.ChoiceInk)
local C=I.C
local P={}
P.__index=P
-- the mock-ups' places: the thief's picture {its middle x, y, its height}; the stroke he speaks on; his words {x, baseline,
-- size}; the first of the three; the stroke that burns; what comes after it
P.WIDE={w=1600,h=900,him={462.8,540,972},stroke={516,81,660,116},say={576,145,29},first={880,330},fuse={820,772,560,22},after={820,826,19}}
P.PHONE={w=844,h=390,him={215.6,234,421.2},stroke={275.8,30.5,366,60},say={303.8,64.5,16.5},first={430,112},fuse={410,342,340,12},after={410,372,13.5}}
P.HIM=1.03 -- his picture's side, of his height (Client/FightBody leaves him a little room)
P.TURN=-9 -- he faces the one he stops, a little toward what is written
P.MOVES={{"Fist",0}}
P.TIME={come=.34,go=.24,late=1.5} -- `late`: the stroke is burnt and the server has not said the fight yet
P.BLUR,P.VEIL=5,.10
P.BACK=Color3.fromHex("#0B0F1E")
P.CHOICES={"fight","pay","run"} -- as they stand: 1, 2, 3; square, round, triangle
P.PADS={"ButtonX","ButtonB","ButtonY"}
P.NUMBERS={{"One","KeypadOne"},{"Two","KeypadTwo"},{"Three","KeypadThree"}}

-- ------------------------------------------------------------------ pure
function P.measures(x:number,y:number):(any,number)
	local M=if y<560 and x>y then P.PHONE else P.WIDE
	return M,math.min(x/M.w,y/M.h)
end
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- The three, as they are read. `r`: the server's offer (Server/Thugs.offer).
function P.rows(r:any):{any}
	local number=require(script.Parent.GainInk).comma
	local ask,win,lose,ryo=r.ask or 0,r.win or 0,r.lose or 0,r.ryo or 0
	local poor=ryo<ask
	return {
		{sign="duels",title="Fight him",sub="Win "..number(win).." Ryō, "..(if lose>0 then "or lose "..number(lose) else "nothing to lose")},
		{sign="shop",title="Pay",sub=if poor then (if ryo>0 then "He wants "..number(ask)..", you have "..number(ryo) else "You have no Ryō") else number(ask).." of your "..number(ryo).." Ryō",shut=poor},
		{sign="run",title="Run",sub="If you are fast enough"},
	}
end
-- What he says when he stops someone: one of the CM's lines, always the same for the same thief.
function P.line(name:string?):string
	local lines=require(Shared.Banter).Thugs.stop
	local n=0
	for i=1,#(name or "") do n+=string.byte(name::string,i) end
	return "“"..lines[n%#lines+1].."”"
end
-- What is written on their keys, for what is in his hand.
function P.keys(hand:string):{string}?
	if hand=="touch" then return nil end
	if hand=="pad" then
		local Controls=require(Shared.Controls)
		return {Controls.face("X"),Controls.face("B"),Controls.face("Y")}
	end
	return {"1","2","3"}
end

-- ------------------------------------------------------------------ making
function P.new(panel:any):any
	local self=setmetatable({panel=panel},P)
	local home=Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local gui=Instance.new("ScreenGui")
	gui.Name="NinjaDuelRacket";gui.ResetOnSpawn=false;gui.IgnoreGuiInset=true;gui.ZIndexBehavior=Enum.ZIndexBehavior.Sibling;gui.DisplayOrder=60;gui.Enabled=false
	gui.Parent=home
	self.gui=gui
	local glass=require(script.Parent.Glass).sheet(gui,"NinjaDuelRacketGlass",-1)
	self.veil=K.make("Frame",glass or gui,{Name="Veil",BackgroundColor3=C.night,BackgroundTransparency=1,BorderSizePixel=0,Size=UDim2.fromScale(1,1),Visible=false,ZIndex=1})
	self.him=K.make("Frame",gui,{Name="Him",BackgroundTransparency=1,ZIndex=2})
	self.stroke=I.draw(gui,"stroke",C.night,{Name="Said",ZIndex=3})
	self.say=F.words(gui,29,"strong",C.ivory,{Name="Say",ZIndex=4})
	self.three=Choice.new(gui,function(i) self:answer(i) end,5)
	self.bar=require(script.Parent.InkBar).new(gui,C.ivory,P.BACK,5)
	self.after=F.words(gui,19,"half",C.ivory,{Name="After",Text="Then he swings first",ZIndex=5})
	self.halo=F.halo(self.after,2.5)
	self.blur=K.make("BlurEffect",game:GetService("Lighting"),{Name="NinjaRacketBlur",Size=0,Enabled=false})
	UIS.InputBegan:Connect(function(input,processed)
		if processed or not self:shown() or not K.free(self) then return end
		local name=input.KeyCode.Name
		for i=1,3 do if P.PADS[i]==name or table.find(P.NUMBERS[i],name) then self.three:press(i) end end
	end)
	RunService.RenderStepped:Connect(function(dt)
		if not self.gui.Enabled then return end
		local ok,err=pcall(self.step,self,dt)
		if not ok and not self.broke then self.broke=true;warn("[RacketInk] "..tostring(err)) end
	end)
	return self
end
-- The thief as this screen draws him (Client/KonohaRogueFX), else the one the server set there.
function P.model(id:any):any
	local found=nil
	pcall(function() for _,entry in require(script.Parent.KonohaRogueFX).live do if tostring(entry.key)==tostring(id) and entry.rig and entry.rig.Parent then found=entry.rig end end end)
	if found then return found end
	local hub=workspace:FindFirstChild("NinjaDuelHub")
	local thugs=hub and hub:FindFirstChild("Thugs")
	return thugs and thugs:FindFirstChild("Thug_"..tostring(id))
end

-- ------------------------------------------------------------------ on, off
function P:shown():boolean return self.open==true and self.leaving==nil end
-- (the village's own screen waits while it is there, going or not)
function P:holds():boolean return self.open==true end
function P:show()
	local r=self.panel.r
	if not r then return end
	self.open=true;self.leaving=nil;self.t0=os.clock();self.laid=nil;self.burnt=nil;K.turned(self,true)
	self.still=K.reduced()
	self.calm=false;pcall(function() self.calm=require(script.Parent.VfxKit).calm==true end)
	self.say.Text=P.line(r.name)
	self.three:fill(P.rows(r));self.three.open=true
	self.gui.Enabled=true;self.veil.Visible=true
	if self.body then self.body:gone();self.body=nil end
	-- (never in the frame the page comes in)
	task.defer(function()
		if self.panel.r~=r or not self.open then return end
		local ok,made=pcall(require(script.Parent.FightBody).new,self.him,P.model(r.id),{moves=P.MOVES,face="smug",turn=P.TURN,z=2})
		if not ok then warn("[RacketInk] "..tostring(made)) elseif self.panel.r==r and self.open then self.body=made or nil elseif made then made:gone() end
	end)
	K.sound("wood")
	self:step(0)
end
function P:hide()
	if not self:shown() then return end
	self.leaving=os.clock();self.three.open=false;K.turned(self,false)
end
function P:take()
	self.open=false;self.leaving=nil
	if self.body then self.body:gone();self.body=nil end
	self.gui.Enabled=false;self.veil.Visible=false;self.blur.Enabled=false
end
function P:answer(i:number)
	K.sound("brush")
	self.panel:choose(P.CHOICES[i])
end

-- ------------------------------------------------------------------ places
function P:seal(view):string return table.concat({view.X,view.Y,self.say.TextBounds.X,self.after.TextBounds.X},"|") end
function P:lay(view)
	local M,u=P.measures(view.X,view.Y);self.M,self.u=M,u
	-- the whole of it in the middle of the window; he stands on its foot
	local ox,oy=(view.X-M.w*u)/2,(view.Y-M.h*u)/2
	local function x(v) return ox+v*u end
	local function y(v) return oy+v*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,at) local z=size(at[3]);t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x(at[1]),y(at[2])-z*F.BASE/F.EM) end
	local z=M.him[3]*u*P.HIM
	self.him.Size=UDim2.fromOffset(z,z)
	-- (a wide window: he keeps to its left)
	self.home={math.max(x(M.him[1])-z/2-ox*.6,-z*.18),view.Y-M.h*u+M.him[2]*u-z/2}
	put(self.say,M.say)
	-- a longer line, a longer stroke
	local s=M.stroke
	local need=(M.say[1]-s[1])*u+self.say.TextBounds.X+s[4]*.55*u
	self.said={x(s[1]),y(s[2]),math.min(math.max(s[3]*u,need/.80),view.X-x(s[1])-8*u),s[4]*u}
	self.three:place(if M==P.PHONE then Choice.PHONE else Choice.WIDE,u,x(M.first[1]),y(M.first[2]))
	self.bar:lay(x(M.fuse[1]),y(M.fuse[2]),M.fuse[3]*u,M.fuse[4]*u)
	put(self.after,M.after)
	self.laid=self:seal(view)
end

-- ------------------------------------------------------------------ what moves
function P:step(dt:number)
	local now=os.clock()
	local view=self.gui.AbsoluteSize
	if view.X<2 then return end
	self.three:keys(P.keys(require(script.Parent.Say).hand()))
	if self.laid~=self:seal(view) then self:lay(view) end
	local t=if self.still then 9 else now-self.t0
	local v=if self.leaving then (if self.still then 0 else 1-math.clamp((now-self.leaving)/P.TIME.go,0,1)) else 1
	if v<=0 then self:take() return end
	local night=ease(t,0,P.TIME.come)*v
	self.veil.BackgroundTransparency=1-P.VEIL*night
	if not self.calm then self.blur.Enabled=true;self.blur.Size=P.BLUR*night end
	-- he comes up from the left, on the night; then what he says, then what can be done
	local up=ease(t,.02,.30)
	self.him.Position=UDim2.fromOffset(self.home[1]-(1-up)*60*self.u,self.home[2])
	if self.body then self.body:pose(t);self.body:show(up*v) end
	local said=ease(t,.12,.18)
	local a=self.said
	self.stroke.Position=UDim2.fromOffset(a[1],a[2]);self.stroke.Size=UDim2.fromOffset(a[3]*(.5+.5*said),a[4]);self.stroke.ImageTransparency=1-.95*said*v
	self.say.TextTransparency=1-ease(t,.16,.16)*v
	self.three:step(dt,t-.10,v)
	-- the time that is left, as the server counts it (answered: it stays where it was)
	local seen=ease(t,.30,.16)*v
	self.bar:see(seen);self.after.TextTransparency=1-seen;self.halo.Transparency=1-seen
	if self.leaving then return end
	local left,of=self.panel:left(now)
	self.bar:set(math.clamp(left/math.max(of,.01),0,1))
	if left<=0 then
		if not self.burnt then self.burnt=now;self.panel:burn() end
		if now-self.burnt>P.TIME.late then self:hide() end
	end
end
return P
