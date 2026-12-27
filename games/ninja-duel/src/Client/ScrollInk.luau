-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/dojo-apprise*.svg, dojo-style*.svg, dojo-arts*.svg) What
-- the techniques' page is made of (Client/DojoInk): a scroll hung from its rod, a line of the leaf beside them, a nature on the
-- thread, an art on its slip of linen. Each is told what it is (`fill`), laid at the page's scale (`lay`), shown (`see`, 0..1).
--   P.roll(parent,z,press)    r:fill(roll)  r:lay(u,M,w,h)  r:at(x,y,deg)  r:open(k): 0 rolled up under its rod, 1 hanging
--   P.line(parent,z,press)    l:fill(line)  l:lay(u,M,x,y,w,h,sub)  l:mark(k): the brush under the one he looks at
--   P.nature(parent,z,press)  n:fill(art)  n:lay(u,M,x,y,k,look)     `k`: how much of it is grown (his own: 1)
--   P.slip(parent,z,press)    s:fill(art)  s:lay(u,M,x,y,deg)
-- What is on each: Shared/Scrolls. Presentation only.
local Scrolls=require(game:GetService("ReplicatedStorage").NinjaDuel.Scrolls)
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local Pan=require(script.Parent.InkPan)
local C=I.C
local P={}
local hex=Color3.fromHex
P.LINEN,P.DARK,P.SHADE=hex("#EEE4CE"),hex("#2A3563"),hex("#0B0F1E")
P.WOOD,P.ROD=hex("#6E4028"),hex("#1C2447")
P.SOFT,P.PALE,P.FAINT,P.MUTE=hex("#3A332D"),hex("#C9D3F0"),hex("#6C7AB4"),hex("#8C99C8")
P.TINT,P.PEBBLE,P.STONE,P.GLOW,P.EYED=hex("#CFD9F2"),hex("#B9C6EC"),hex("#2E3A6E"),hex("#3B549F"),hex("#6F8BD2")
P.SIDE=8.13 -- a diamond's side (the mock-up's, at 1)

-- ------------------------------------------------------------------ what a piece is drawn with
-- {thing, property, how much of it when all of it is there}: `see(k)` shows that much of everything.
local Many={}
Many.__index=Many
function P.many() return setmetatable({list={},k=-1},Many) end
function Many:add(o,prop:string,a:number?) local e={o,prop,a or 1};table.insert(self.list,e);self.k=-1;return e end
function Many:set(e,a:number) if e[3]~=a then e[3]=a;self.k=-1 end end
function Many:see(k:number)
	if self.k==k then return end
	self.k=k
	for _,e in self.list do if e[2]=="see" then e[1]:see(e[3]*k) else e[1][e[2]]=1-e[3]*k end end
end
-- A word on its baseline (the mock-up's own way to place it): `x` its left, its middle or its right, as it is held.
function P.put(t,x:number,baseline:number,z:number,words:string?)
	if words then t.Text=words end
	t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(x,baseline-z*F.BASE/F.EM)
end
P.MID={TextXAlignment=Enum.TextXAlignment.Center,AnchorPoint=Vector2.new(.5,0)}
P.END={TextXAlignment=Enum.TextXAlignment.Right,AnchorPoint=Vector2.new(1,0)}
local function held(how,z,name) local o=table.clone(how);o.ZIndex=z;o.Name=name;return o end
local function size(v:number,u:number):number return math.max(v*F.EM*u,K.LEAST.read) end
P.size=size
-- One sign for what he looks at: of the fight's (Client/FightHud.SIGNS), of the techniques', or one of the small icons.
function P.mark(parent,z:number)
	local m={g=I.sign(parent,"techniques",10,C.ink,{ZIndex=z}),color=C.ink}
	function m.show(q)
		local sign=if q.icon then nil else (q.sign or F.sign(q.tech))
		if q.icon then
			if m.of~=q.icon then
				if m.i then m.i:Destroy() end
				m.i=I.icon(parent,q.icon,10,m.color,{ZIndex=z,ImageTransparency=m.g.ImageTransparency});m.of=q.icon
				m.i.Size,m.i.Position=m.g.Size,m.g.Position
			end
		else F.resign(m.g,sign) end
		m.g.Visible=q.icon==nil
		if m.i then m.i.Visible=q.icon~=nil end
	end
	function m.lay(x,y,s) for _,g in {m.g,m.i} do g.Size=UDim2.fromOffset(s,s);g.Position=UDim2.fromOffset(x,y) end end
	function m.tint(c) m.color=c;for _,g in {m.g,m.i} do g.ImageColor3=c end end
	-- (as one thing: Many's `see`)
	function m:see(k) for _,g in {self.g,self.i} do g.ImageTransparency=1-k end end
	return m
end
-- A diamond: full (on), its outline (learned, put out), a trace (not his yet).
function P.how(status:string):string return if status=="active" then "on" elseif status=="off" then "off" else "no" end
function P.dot(parent,color:Color3,z:number)
	local f=K.make("Frame",parent,{Name="Dot",AnchorPoint=Vector2.new(.5,.5),Rotation=45,BackgroundColor3=color,BorderSizePixel=0,ZIndex=z})
	f:SetAttribute("OwnColors",true)
	local edge=K.make("UIStroke",f,{Color=color,Thickness=1.7,LineJoinMode=Enum.LineJoinMode.Miter,ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Enabled=false})
	local d={f=f,edge=edge,how="on",dim=1}
	function d.lay(x,y,k)
		local off=d.how=="off"
		local s=if off then (8.49-1.7)*k else P.SIDE*k
		f.Position=UDim2.fromOffset(x,y);f.Size=UDim2.fromOffset(s,s);edge.Enabled=off;edge.Thickness=math.max(1.2,1.7*k)
	end
	function d:see(k)
		self.f.BackgroundTransparency=1-(if self.how=="on" then 1 elseif self.how=="off" then 0 else .22)*k*self.dim
		self.edge.Transparency=1-.75*k*self.dim
	end
	return d
end
local function pressed(parent,name,z,press)
	local b=K.make("TextButton",parent,{Name=name,Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=false,ZIndex=z})
	b.Activated:Connect(press)
	return b
end
local function clamp(v) return math.clamp(v,0,1) end

-- ------------------------------------------------------------------ a scroll
-- the mock-ups' own (`roll` in tools/design/atelier_v6/dojo10.py): its size, the one he looks at, its sign (part of its width),
-- the letters of a row of its name and their size, where its foot stands
P.ROLL={
	wide={w=124,h=350,big={142,392},sign=.60,wrap=10,name=17,first=30,price={20,16},dots={26,18,1.15},lock={40,20},rod=12},
	phone={w=88,h=212,big={96,240},sign=.56,wrap=9,name=13,first=17,price={13,13},dots={17,12,.8},lock={28,16},rod=9},
}
local Roll={}
Roll.__index=Roll
function P.roll(parent,z:number,press)
	local box=K.make("Frame",parent,{Name="Scroll",AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	local r=setmetatable({box=box,rows={},dots={},rods={},k=1,sel=0},Roll)
	r.shade=Pan.new(box,P.SHADE,1,"tall");r.cloth=Pan.new(box,P.LINEN,2,"tall")
	r.pebble=I.draw(box,"disc",P.PEBBLE,{Name="Pebble",ZIndex=3});r.sign=P.mark(box,4)
	for i=1,3 do r.rows[i]=F.words(box,17,"strong",C.ink,held(P.MID,4,"Name"..i)) end
	r.foot=F.words(box,16,"strong",P.SOFT,held(P.MID,4,"Foot"));r.lock=I.sign(box,"padlock",10,P.PALE,{ZIndex=4})
	for i=1,4 do r.dots[i]=P.dot(box,C.ink,4) end
	for i=1,2 do r.rods[i]=K.make("Frame",box,{Name="Rod",BackgroundColor3=P.WOOD,BorderSizePixel=0,ZIndex=5});K.make("UICorner",r.rods[i],{CornerRadius=UDim.new(.5,0)});r.rods[i]:SetAttribute("OwnColors",true) end
	r.button=pressed(box,"Press",8,press)
	return r
end
-- `q`: Shared/Scrolls.wall's; what its foot says: its price, how far he is, or a padlock.
function Roll:fill(q)
	self.q=q
	local lit,his=Scrolls.lit(q),Scrolls.his(q)
	self.lit,self.his=lit,his
	self.cloth:tint(if lit then P.LINEN else P.DARK)
	for _,f in self.rods do f.BackgroundColor3=if lit then P.WOOD else P.ROD end
	self.sign.tint(if lit then C.ink else P.FAINT);self.sign.show(q);self.shone=nil
	self.pebble.ImageColor3=if lit then P.PEBBLE else P.GLOW
	for _,t in self.rows do t.TextColor3=if lit then C.ink else P.PALE end
	self.lock.Visible=not lit
	local many=#q.lines
	self.foot.Visible=lit and (not his or many>4)
	self.foot.Text=if not his then Scrolls.points(q.cost or 0) else q.have.." of "..many
	-- (as on the leaf: full, put out, not his yet)
	for i,d in self.dots do d.f.Visible=lit and his and many<=4 and i<=many;d.how=if i>many then "no" else P.how(q.lines[i].status) end
	self.laid=nil
end
function Roll:lay(u:number,M:any,w:number,h:number)
	local key=string.format("%.4f|%.4f|%.4f|%.4f",u,w,h,self.k)
	if self.laid==key or not self.q then return end
	self.laid=key
	local box=self.box
	box.Size=UDim2.fromOffset(w*u,h*u)
	-- (what hangs of it: it rolls up from its foot to its rod)
	local open=.06+.94*self.k
	local tall=h*open
	self.cloth:lay(0,0,w*u,tall*u);self.shade:lay(4*u,8*u,w*u,tall*u)
	for i,f in self.rods do f.Position=UDim2.fromOffset(-7*u,(if i==1 then -8 else tall-4)*u);f.Size=UDim2.fromOffset((w+14)*u,math.max(3,M.rod*u)) end
	local z=w*M.sign
	self.sign.lay((w/2-z/2)*u,(h*.075+z*.22)*u,z*u)
	self.pebble.Size=UDim2.fromOffset(z*1.44*u,z*1.44*u);self.pebble.Position=UDim2.fromOffset((w/2-z*.72)*u,h*.075*u)
	local rows=K.wrap(self.q.name,M.wrap)
	local fs=size(M.name,u)
	local y0=h*.075+z*1.44+M.first
	local room=w*.94*u
	for i,t in self.rows do
		t.Visible=rows[i]~=nil
		if rows[i] then
			t.Text=rows[i];t.TextSize=fs
			local v=if t.TextBounds.X>room then math.max(K.LEAST.read,fs*room/t.TextBounds.X) else fs
			P.put(t,w/2*u,y0*u+(i-1)*math.max(fs/F.EM*1.15,M.name*1.15*u),v)
		end
	end
	P.put(self.foot,w/2*u,(h-M.price[1])*u,size(M.price[2],u))
	local n=#self.q.lines
	for i,d in self.dots do d.lay((w/2+(i-(n+1)/2)*M.dots[2])*u,(h-M.dots[1])*u,M.dots[3]*u) end
	local l=math.max(M.lock[2]*u,14)
	self.lock.Size=UDim2.fromOffset(l,l);self.lock.Position=UDim2.fromOffset(w/2*u-l/2,(h-M.lock[1])*u)
	self.button.Position=UDim2.fromOffset(-6*u,-8*u);self.button.Size=UDim2.fromOffset((w+12)*u,(h+16)*u)
end
-- Its own corner at (x, y) px, leaning `deg` about it.
function Roll:at(x:number,y:number,deg:number)
	local w,h=self.box.Size.X.Offset/2,self.box.Size.Y.Offset/2
	local c,s=math.cos(math.rad(deg)),math.sin(math.rad(deg))
	self.box.Position=UDim2.fromOffset(x+w*c-h*s,y+w*s+h*c);self.box.Rotation=deg
end
function Roll:open(k:number) k=clamp(k);if self.k~=k then self.k=k;self.laid=nil end end
-- `v`: how much of it is there; `sel`: how much he looks at it.
function Roll:see(v:number,sel:number)
	local key=v.."|"..sel.."|"..self.k
	if self.seen==key then return end
	self.seen=key
	local k=self.k
	-- (rolled up, there is only its rod)
	local body=v*clamp(k/.12)
	self.box.Visible=v>.004
	self.cloth:see(body);self.shade:see(body)
	for i,f in self.rods do f.BackgroundTransparency=1-(if i==1 then v else body) end
	-- what is on it, as it unrolls past it
	local sign,name,foot=v*clamp((k-.40)/.25),v*clamp((k-.55)/.25),v*clamp((k-.80)/.2)
	-- (on night linen its sign lights up while he looks at it)
	if not self.lit and self.shone~=sel then self.shone=sel;self.sign.tint(P.FAINT:Lerp(P.PALE,sel)) end
	self.sign:see(sign);self.pebble.ImageTransparency=1-.75*sign*sel
	for _,t in self.rows do t.TextTransparency=1-name end
	self.foot.TextTransparency=1-foot;self.lock.ImageTransparency=1-foot
	for _,d in self.dots do d:see(foot) end
end

-- ------------------------------------------------------------------ a line
-- (`rowline`) its diamond, its name, what it changes, what is written at its end; the padlock of what waits
P.LINE={
	wide={dot={12,1.35},name={36,19},sub={23,16},right=18,wait={28,15.5},lock={20,10,20},wash={-18,-3,40,8}},
	phone={dot={8,1},name={24,14},sub={16,13},right=14,wait={20,13},lock={15,8,15},wash={-10,-2,20,4}},
}
local Line={}
Line.__index=Line
function P.line(parent,z:number,press)
	local box=K.make("Frame",parent,{Name="Line",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	local l=setmetatable({box=box,ink=P.many(),marked=0},Line)
	l.wash=I.draw(box,"stroke",P.TINT,{Name="Wash",ZIndex=1,ImageTransparency=1})
	l.dot=P.dot(box,C.ink,3)
	l.name=F.words(box,19,"strong",C.ink,{Name="Name",ZIndex=3});l.sub=F.words(box,16,"body",P.SOFT,{Name="Sub",ZIndex=3})
	l.right=F.words(box,18,"strong",C.ink,held(P.END,3,"State"));l.wait=F.words(box,15.5,"half",P.SOFT,held(P.END,3,"Wait"))
	l.lock=I.sign(box,"padlock",10,P.SOFT,{ZIndex=3})
	l.button=pressed(box,"Press",5,press)
	l.eName=l.ink:add(l.name,"TextTransparency");l.eSub=l.ink:add(l.sub,"TextTransparency");l.eRight=l.ink:add(l.right,"TextTransparency")
	l.eDot=l.ink:add(l.dot,"see");l.ink:add(l.wait,"TextTransparency",.8);l.ink:add(l.lock,"ImageTransparency",.8)
	return l
end
function Line:fill(q)
	self.q=q
	self.waits=q.status=="tier" or q.status=="locked"
	self.dim=self.waits or q.status=="off"
	self.dot.how=P.how(q.status)
	self.name.Text=q.name;self.sub.Text=q.short
	local ink=if self.dim then P.SOFT else C.ink
	self.name.TextColor3=ink;self.right.TextColor3=ink
	self.right.Visible=not self.waits;self.wait.Visible=self.waits;self.lock.Visible=self.waits
	self.right.Text=q.right;self.wait.Text=q.right
	self:shade()
	self.laid=nil
end
-- (one put out, or that waits, is pale; less so while he looks at it)
function Line:shade()
	local a=if not self.dim then 1 else .72+.23*self.marked
	self.ink:set(self.eName,a);self.ink:set(self.eRight,a);self.ink:set(self.eSub,(if self.dim then .8 else 1)*(self.said or 1))
end
-- `sub`: how much of what it changes is said (0..1).
function Line:lay(u:number,M:any,x:number,y:number,w:number,h:number,sub:number)
	local key=string.format("%.3f|%.2f|%.2f|%.2f|%.2f|%.3f",u,x,y,w,h,sub)
	if self.laid==key or not self.q then return end
	self.laid=key
	self.box.Position=UDim2.fromOffset(x*u,y*u);self.box.Size=UDim2.fromOffset(w*u,h*u)
	self.wide=w;self.tall=h;self.u=u;self.M=M
	local m=h/2+(h*.36-h/2)*sub
	self.dotAt={M.dot[1]*u,m*u,M.dot[2]*u};self:pop(self.popped or 0)
	local n=size(M.name[2],u)
	local base=m*u+n/F.EM*.35
	P.put(self.name,M.name[1]*u,base,n);P.put(self.right,w*u,base,size(M.right,u))
	P.put(self.sub,M.name[1]*u,base+math.max(M.sub[1]*u,n/F.EM*1.14),size(M.sub[2],u))
	local L=M.lock
	local s=math.max(L[3]*u,13)
	self.lock.Size=UDim2.fromOffset(s,s);self.lock.Position=UDim2.fromOffset((w-L[1]/2)*u-s/2,(m-L[2]+L[3]/2)*u-s/2)
	P.put(self.wait,(w-M.wait[1])*u,m*u+size(M.wait[2],u)/F.EM*.37,size(M.wait[2],u),self.q.right)
	-- (« First Dancing Leaf Launcher » beside a long name: as many of its words as there is room for; the leaf's foot has it whole)
	if self.waits then
		local room=(w-M.wait[1]-M.name[1]-10)*u-self.name.TextBounds.X
		local said={};for word in string.gmatch(self.q.right,"%S+") do table.insert(said,word) end
		while self.wait.TextBounds.X>room and #said>0 do table.remove(said);self.wait.Text=if #said>1 then table.concat(said," ").."…" else "" end
	end
	-- (a finger's height at least, and never into the next one: the page gives it, `reach`)
	local reach=math.max(self.reach or h*u,h*u)
	self.button.Position=UDim2.fromOffset(-10*u,(h*u-reach)/2);self.button.Size=UDim2.fromOffset((w+20)*u,reach)
	if self.said~=sub then self.said=sub;self:shade() end
	self.sub.Visible=sub>.01
	self:mark(self.marked,true)
end
-- Its diamond grows and comes back when its state has just changed.
function Line:pop(k:number) self.popped=k;local d=self.dotAt;if d then self.dot.lay(d[1],d[2],d[3]*(1+.55*k)) end end
-- The brush under the one he looks at: drawn from its left (`k`), gone when he looks away.
function Line:mark(k:number,again:boolean?)
	if self.marked==k and not again then return end
	self.marked=k
	if self.u then
		local W,u=self.M.wash,self.u
		self.wash.Position=UDim2.fromOffset(W[1]*u,W[2]*u);self.wash.Size=UDim2.fromOffset((self.wide+W[3])*u*k,(self.tall+W[4])*u)
		self.wash.ImageRectSize=Vector2.new(720*k,132)
	end
	self.wash.Visible=k>.01
	self:shade()
end
function Line:see(k:number)
	self.ink:see(k);self.box.Visible=k>.004
	self.wash.ImageTransparency=1-.95*k
end

-- ------------------------------------------------------------------ a nature on the thread
P.NATURE={wide={z=128,grown=1.18,rest=.92,name={30,20}},phone={z=62,grown=1.18,rest=.92,name={19,14}}}
local Nature={}
Nature.__index=Nature
function P.nature(parent,z:number,press)
	local box=K.make("Frame",parent,{Name="Nature",BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	local n=setmetatable({box=box,ink=P.many()},Nature)
	-- (the ring of the one he keeps is ivory; the one he looks at has one of the night's blue)
	n.ring=I.draw(box,"disc",C.ivory,{Name="Ring",ZIndex=2,AnchorPoint=Vector2.new(.5,.5)});n.stone=I.draw(box,"disc",P.STONE,{Name="Stone",ZIndex=3,AnchorPoint=Vector2.new(.5,.5)})
	n.sign=P.mark(box,4);n.name=F.words(box,20,"strong",P.PALE,held(P.MID,4,"Name"))
	n.button=pressed(box,"Press",6,press)
	n.eRing=n.ink:add(n.ring,"ImageTransparency",0);n.ink:add(n.stone,"ImageTransparency");n.ink:add(n.sign,"see");n.ink:add(n.name,"TextTransparency")
	return n
end
function Nature:fill(q)
	self.q=q
	self.on=q.status=="active"
	self.stone.ImageColor3=if self.on then hex(q.color) else P.STONE
	self.sign.tint(if self.on then Color3.new(1,1,1) else P.PALE);self.sign.show(q)
	self.name.Text=q.name;self.name.TextColor3=if self.on then C.ivory else P.PALE
	self.ring.ImageColor3=if self.on then C.ivory else P.EYED
	self.laid=nil
end
-- `k`: how much of it is grown; `look`: how much he looks at it.
function Nature:lay(u:number,M:any,x:number,y:number,k:number,look:number)
	local key=string.format("%.3f|%.2f|%.2f|%.3f|%.3f",u,x,y,k,look)
	if self.laid==key or not self.q then return end
	self.laid=key
	local z=M.z*(M.rest+(M.grown-M.rest)*k)
	self.box.Position=UDim2.fromOffset(x*u,y*u)
	self.ring.Size=UDim2.fromOffset(z*1.14*u,z*1.14*u);self.stone.Size=UDim2.fromOffset(z*u,z*u)
	self.sign.lay(-z*.29*u,-z*.29*u,z*.58*u)
	local nz=size(M.name[2],u)
	P.put(self.name,0,(z*.5+M.name[1])*u,nz)
	self.ink:set(self.eRing,if self.on then 1 else look)
	self.name.TextColor3=if self.on then C.ivory else P.PALE:Lerp(C.ivory,look)
	local w=math.max(M.z*1.30*u,44)
	self.button.Position=UDim2.fromOffset(-w/2,-M.z*.55*u);self.button.Size=UDim2.fromOffset(w,(M.z*1.05+M.name[1]+8)*u)
end
function Nature:see(k:number) self.ink:see(k);self.box.Visible=k>.004 end

-- ------------------------------------------------------------------ an art on its slip of linen
P.SLIP={
	wide={w=216,h=132,shade={4,6},sign={18,18,46},name={18,26,19,15},dot={26,30,1.5},price={16,38,16},lock={38,18,22},wash={-4,.10,1.02,.80}},
	phone={w=106,h=88,shade={2,4},sign={8,8,30},name={8,10,13,15},dot={14,16,1.0},price={8,20,14},lock={22,8,15},wash={-2,.10,1.02,.80},wrap=11},
}
P.LEAN={-.8,.6,-.5,.9}
local Slip={}
Slip.__index=Slip
function P.slip(parent,z:number,press)
	local box=K.make("Frame",parent,{Name="Art",AnchorPoint=Vector2.new(.5,.5),BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),ZIndex=z})
	local s=setmetatable({box=box,rows={},ink=P.many(),marked=0},Slip)
	s.shade=Pan.new(box,P.SHADE,1);s.cloth=Pan.new(box,P.LINEN,2)
	s.wash=I.draw(box,"stroke",P.TINT,{Name="Wash",ZIndex=3,ImageTransparency=1})
	s.sign=P.mark(box,4)
	for i=1,2 do s.rows[i]=F.words(box,19,"strong",C.ink,{Name="Name"..i,ZIndex=4});s["e"..i]=s.ink:add(s.rows[i],"TextTransparency") end
	s.dot=P.dot(box,C.ink,4);s.price=F.words(box,16,"strong",P.SOFT,held(P.END,4,"Price"));s.lock=I.sign(box,"padlock",10,P.PALE,{ZIndex=4})
	s.button=pressed(box,"Press",6,press)
	s.ink:add(s.shade,"see");s.ink:add(s.cloth,"see");s.eSign=s.ink:add(s.sign,"see");s.ink:add(s.dot,"see");s.ink:add(s.price,"TextTransparency");s.ink:add(s.lock,"ImageTransparency")
	return s
end
function Slip:fill(q)
	self.q=q
	local lit=q.status~="locked"
	local off=q.status=="off"
	self.cloth:tint(if lit then P.LINEN else P.DARK)
	self.sign.tint(if lit then C.ink else P.MUTE);self.sign.show(q)
	self.ink:set(self.eSign,if off then .55 else 1)
	for i,t in self.rows do t.TextColor3=if lit then C.ink else P.PALE;self.ink:set(self["e"..i],if off then .7 else 1) end
	self.dot.f.Visible=q.status=="active" or off;self.dot.how=if off then "off" else "on"
	self.price.Visible=q.status=="learn" or q.status=="short"
	self.lock.Visible=not lit
	self.laid=nil
end
function Slip:lay(u:number,M:any,x:number,y:number,deg:number)
	local key=string.format("%.3f|%.2f|%.2f",u,x,y)
	if self.laid==key or not self.q then return end
	self.laid=key;self.u,self.M=u,M
	local w,h=M.w,M.h
	self.box.Size=UDim2.fromOffset(w*u,h*u);Roll.at(self,x*u,y*u,deg)
	self.shade:lay(M.shade[1]*u,M.shade[2]*u,w*u,h*u);self.cloth:lay(0,0,w*u,h*u)
	self.sign.lay(M.sign[1]*u,M.sign[2]*u,M.sign[3]*u)
	local rows=if M.wrap then K.wrap(self.q.name,M.wrap) else {self.q.name}
	local fs=size(M.name[3],u)
	local step=math.max(M.name[4]*u,fs/F.EM*1.1)
	for i,t in self.rows do t.Visible=rows[i]~=nil;if rows[i] then P.put(t,M.name[1]*u,(h-M.name[2])*u-(#rows-i)*step,fs,rows[i]) end end
	self.dot.lay((w-M.dot[1])*u,M.dot[2]*u,M.dot[3]*u)
	P.put(self.price,(w-M.price[1])*u,M.price[2]*u,size(M.price[3],u),if M.wrap then tostring(self.q.cost) else Scrolls.points(self.q.cost))
	local s=math.max(M.lock[3]*u,14);self.lock.Size=UDim2.fromOffset(s,s);self.lock.Position=UDim2.fromOffset((w-M.lock[1])*u,M.lock[2]*u)
	self.button.Position=UDim2.fromOffset(-4*u,-4*u);self.button.Size=UDim2.fromOffset((w+8)*u,(h+8)*u)
	self:mark(self.marked,true)
end
function Slip:mark(k:number,again:boolean?)
	if self.marked==k and not again then return end
	self.marked=k
	if self.u then
		local W,u,w,h=self.M.wash,self.u,self.M.w,self.M.h
		self.wash.Position=UDim2.fromOffset(W[1]*u,h*W[2]*u);self.wash.Size=UDim2.fromOffset(w*W[3]*u*k,h*W[4]*u);self.wash.ImageRectSize=Vector2.new(720*k,132)
	end
	self.wash.Visible=k>.01
end
function Slip:see(k:number) self.ink:see(k);self.wash.ImageTransparency=1-.95*k;self.box.Visible=k>.004 end
return P
