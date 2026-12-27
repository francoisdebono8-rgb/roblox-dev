-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/choix*.svg, choix-maitre*.svg) What he can do about the
-- one who stands before him: three strokes of the brush, leaning, each a step further to the left; the first is of fire, the
-- others of night. On each its key, a sign, what it does, what it costs or brings. Read in a second, pressed in one.
-- Two pages hold them: the thief who bars his way (Client/RacketInk), the ninja he wants to be like (Client/ModelInk).
--   Choice.new(root,picked,z)       picked(i): what a press on the i-th does
--   c:fill(list)                    {{sign,title,sub,shut}}: `shut`: seen, not pressed; `icon`: one of the small icons (Client/Ink)
--                                   in place of a sign
--   c:keys({"1","2","3"} or nil)    what is written on their keys (none under a finger)
--   c:place(M,u,x,y)                the page's own measures (Choice.WIDE's fields; `edge`: its small lines always have their
--                                   dark edge), a mock-up's pixel, the first one's corner (px of the screen)
--   c:step(dt,t,v)                  `t`: s since they came; `v`: 0..1, how much of the page is seen
-- Presentation only.
local K=require(script.Parent.PageKit)
local I=require(script.Parent.Ink)
local F=require(script.Parent.FightHud)
local C=I.C
local Q={}
Q.__index=Q
-- the mock-ups' places, from the first one's own corner (x, y, w, h; x, baseline, size): how far the next one stands, the
-- stroke of fire, those of night, the key, the sign, the two lines
Q.WIDE={step={-18,138},red={-30,-7,560,124},night={-30,-8,590,116},key={-14,38,30},sign={26,24,52},title={104,48,28},sub={104,78,18}}
Q.PHONE={step={-7,76},red={-30,-3.6,346,67},night={-30,-5,366,64},sign={14,12,30},title={58,26,17},sub={58,45,13.5}}
-- the same beside someone who speaks (longer strokes, nearer to each other on a phone; the street is not darkened behind them)
Q.LONG={step={-18,138},red={-30,-7,640,124},night={-30,-8,700,116},key={-14,38,30},sign={26,24,52},title={104,48,28},sub={104,78,18},edge=true,plain=true}
Q.LONG_PHONE={step={-7,62},red={-30,-3.6,392,61},night={-30,-5,410,58},sign={14,10,28},title={56,23,16.5},sub={56,41,13.2},edge=true,plain=true}
Q.TIME={come=.18,gap=.06,press=.09,hot=.16}
Q.SHUT=.5       -- how much is left of one that cannot be done; why it cannot is read as well as the rest
Q.TAIL=.74      -- the part of a stroke that is full, before its bristles: its title ends there
Q.THIN={.76,.64} -- past this part of it (the fire's, the night's), a small line needs its own edge to be read on the street behind

-- ------------------------------------------------------------------ pure
local function ease(t:number,from:number,long:number):number local k=math.clamp((t-from)/long,0,1);return 1-(1-k)^3 end
-- Where the i-th stands from the first, and how wide its stroke is for `wide` px of words: {x, y, w}, in the mock-up's pixels.
function Q.at(M:any,i:number,wide:number?):any
	local s=if i==1 then M.red else M.night
	local need=((M.title[1]-s[1])+(wide or 0))/Q.TAIL
	return {x=(i-1)*M.step[1],y=(i-1)*M.step[2],w=math.max(s[3],need)}
end

-- ------------------------------------------------------------------ making
function Q.new(root:any,picked:(number)->(),z:number?):any
	z=z or 4
	local self=setmetatable({root=root,rows={},hot=nil,open=false},Q)
	for i=1,3 do
		local box=K.make("Frame",root,{Name="Choice"..i,BackgroundTransparency=1,Size=UDim2.fromOffset(0,0),Visible=false,ZIndex=z})
		local row={box=box,i=i,swell={x=0,v=0}}
		row.stroke=if i==1 then I.shape(box,"trait",C.red,{Name="Stroke",ZIndex=z}) else I.draw(box,"stroke",C.night,{Name="Stroke",ZIndex=z})
		local ink=if i==1 then Color3.new(1,1,1) else C.ivory
		row.sign=I.sign(box,"way",10,ink,{Name="Sign",ZIndex=z+1})
		row.title=F.words(box,28,"strong",ink,{Name="Title",ZIndex=z+1})
		row.sub=F.words(box,18,"half",if i==1 then ink else C.haze,{Name="Sub",ZIndex=z+1})
		row.halo=F.halo(row.sub,2.5);row.halo.Color=if i==1 then C.red else C.night
		row.key=F.key(box,C.ivory,C.ink)
		row.button=K.make("TextButton",box,{Name="Press",Text="",BackgroundTransparency=1,AutoButtonColor=false,Selectable=true,ZIndex=z+3})
		row.button.Activated:Connect(function() self:press(i,picked) end)
		row.button.MouseEnter:Connect(function() self.hot=i end);row.button.MouseLeave:Connect(function() if self.hot==i then self.hot=nil end end)
		row.button.SelectionGained:Connect(function() self.hot=i end);row.button.SelectionLost:Connect(function() if self.hot==i then self.hot=nil end end)
		self.rows[i]=row
	end
	self.picked=picked
	return self
end
function Q:press(i:number,picked:((number)->())?)
	local row=self.rows[i]
	if not self.open or not row or not row.q then return end
	if row.q.shut then K.sound("wood");return end
	row.pressed=0
	local act=picked or self.picked
	if act then act(i) end
end
function Q:fill(list:{any})
	for i,row in self.rows do
		local q=list[i]
		row.q=q;row.box.Visible=q~=nil
		if q then
			if q.icon and row.iconOf~=q.icon then
				if row.icon then row.icon:Destroy() end
				row.icon=I.icon(row.box,q.icon,10,row.sign.ImageColor3,{Name="Icon",ZIndex=row.sign.ZIndex});row.iconOf=q.icon
			end
			if row.icon then row.icon.Visible=q.icon~=nil end
			row.sign.Visible=q.icon==nil
			if q.sign then F.resign(row.sign,q.sign) end
			row.title.Text=q.title;row.sub.Text=q.sub or ""
			row.button.Selectable=not q.shut
			row.pressed=nil
		end
	end
	self.laid=nil
end
function Q:keys(names:{string}?)
	local said=if names then table.concat(names,"|") else ""
	if said==self.named then return end
	self.named=said;self.names=names;self.laid=nil
end

-- ------------------------------------------------------------------ places
function Q:place(M:any,u:number,x:number,y:number)
	self.M,self.u,self.x,self.y=M,u,x,y
	self.laid=nil
end
function Q:seal():string
	local t={self.u or 0,self.x or 0,self.y or 0}
	for _,row in self.rows do table.insert(t,row.title.TextBounds.X);table.insert(t,row.sub.TextBounds.X);table.insert(t,row.key.text.TextBounds.X) end
	return table.concat(t,"|")
end
function Q:lay()
	local M,u=self.M,self.u
	local function px(v) return v*u end
	local function size(v) return math.max(v*F.EM*u,K.LEAST.read) end
	local function put(t,x,baseline,z) t.TextSize=z;t.Size=UDim2.fromOffset(0,z);t.Position=UDim2.fromOffset(px(x),px(baseline)-z*F.BASE/F.EM) end
	for i,row in self.rows do
		put(row.title,M.title[1],M.title[2],size(M.title[3]));put(row.sub,M.sub[1],M.sub[2],size(M.sub[3]))
		local at=Q.at(M,i,row.title.TextBounds.X/u)
		row.home=UDim2.fromOffset(self.x+px(at.x),self.y+px(at.y))
		local s=if i==1 then M.red else M.night
		row.ink={px(s[1]),px(s[2]),px(at.w),px(s[4])}
		row.halo.Enabled=M.edge==true or (row.q~=nil and row.q.shut==true) or (px(M.sub[1]-s[1])+row.sub.TextBounds.X)/px(at.w)>Q.THIN[if i==1 then 1 else 2]
		local g=math.max(px(M.sign[3]),K.LEAST.sign)
		row.sign.Size=UDim2.fromOffset(g,g);row.sign.Position=UDim2.fromOffset(px(M.sign[1]+M.sign[3]/2)-g/2,px(M.sign[2]+M.sign[3]/2)-g/2)
		if row.icon then row.icon.Size,row.icon.Position=row.sign.Size,row.sign.Position end
		-- (on the open street its small lines are as light as its titles)
		if i>1 then row.sub.TextColor3=if M.plain then C.ivory else C.haze end
		local name=self.names and self.names[i]
		row.key.cap.Visible=name~=nil and M.key~=nil
		if row.key.cap.Visible then
			local z=math.max(px(M.key[3]),20)
			row.key.z=z;row.key.for_=nil;F.write(row.key,name)
			-- (a wide one grows to the left: the sign keeps its place)
			row.key.cap.Position=UDim2.fromOffset(px(M.key[1]+M.key[3])-row.key.cap.Size.X.Offset,px(M.key[2]+M.key[3]/2)-z/2)
		end
		-- a finger's width at least, and never into the next one
		local tall=math.min(math.max(px(s[4]),44),px(M.step[2]))
		row.button.Position=UDim2.fromOffset(px(s[1]),px(s[2]+s[4]/2)-tall/2);row.button.Size=UDim2.fromOffset(px(at.w),tall)
	end
	self.laid=self:seal()
end

-- ------------------------------------------------------------------ what moves
function Q:step(dt:number,t:number,v:number)
	if not self.M then return end
	if self.laid~=self:seal() then self:lay() end
	local still=K.reduced()
	for i,row in self.rows do
		if not row.q or not row.ink then continue end
		-- the fire first, then the two of night, each drawn from its left
		local come=if still then 1 else ease(t,.10+(i-1)*Q.TIME.gap,Q.TIME.come)
		local seen=come*v*(if row.q.shut then Q.SHUT else 1)
		local a=row.ink
		if row.pressed then row.pressed+=dt end
		K.spring(row.swell,if self.hot==i and self.open and not row.q.shut then 1 else 0,Q.TIME.hot,dt)
		local s=row.swell.x
		local dip=if row.pressed and row.pressed<Q.TIME.press*2 then 1-math.abs(row.pressed/Q.TIME.press-1) else 0
		if still then s=0;dip=0 end
		row.box.Position=row.home+UDim2.fromOffset(s*6*self.u,dip*3*self.u)
		row.stroke.Position=UDim2.fromOffset(a[1],a[2]);row.stroke.Size=UDim2.fromOffset(a[3]*(.45+.55*come)*(1+s*.03),a[4])
		row.stroke.ImageTransparency=1-seen*(if i==1 then 1 else .94)
		local why=(if still then 1 else ease(t,.14+(i-1)*Q.TIME.gap,Q.TIME.come))*v
		local words=why*(if row.q.shut then Q.SHUT else 1)
		if row.icon then row.icon.ImageTransparency=1-words end
		row.sign.ImageTransparency=1-words;row.title.TextTransparency=1-words;row.sub.TextTransparency=1-why;row.halo.Transparency=1-why
		row.key.cap.BackgroundTransparency=1-words;row.key.text.TextTransparency=1-words
	end
end
-- One of them only `k` (0..1) as much as it was: the others, once he has chosen.
function Q:fade(i:number,k:number)
	local row=self.rows[i]
	local function dim(o,p) o[p]=1-(1-o[p])*k end
	dim(row.stroke,"ImageTransparency");dim(row.sign,"ImageTransparency");if row.icon then dim(row.icon,"ImageTransparency") end
	for _,t in {row.title,row.sub,row.key.text} do dim(t,"TextTransparency") end
	dim(row.halo,"Transparency");dim(row.key.cap,"BackgroundTransparency")
end
return Q
