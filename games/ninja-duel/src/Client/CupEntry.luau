-- The tournament's entry (DESIGN, step 4, DEC-048; Server/Tournament): he
-- enters with his kit and a build of the cup's budget (100 points), the
-- whole tree open. A page of the manga: the kit's name, the budget as a red
-- bar, the tree's nodes as chips by branch (ink when taken), and three
-- buttons: CLEAR, BEST BUILD (the server's own build: its default) and ENTER.
-- A chip whose node needs another says so; a chip over the budget is greyed.
-- The server judges (Tournament.admit); this page only proposes.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local TreeView=require(Shared.TreeView)
local Scrolls=require(Shared.Scrolls)
local KitTexts=require(Shared.KitTexts)
local Text=require(Shared.Text)

local E={}
E.__index=E
E.BUDGET=100
-- Two pages, a window's and a phone's (23/12, drawn at 749 x 388: the window's page
-- shrunk to words of 5 px, half its buttons left unpainted by the ink): each piece
-- {x, y, w, h}; `row` a technique's height, nil: as high as the longest branch allows.
E.LAYOUT={
	wide={W=1060,H=680,pad=28,title={28,10,640,64,58},line={28,70,240,6},who={28,82,700,24,18},close={972,14,68,68,34},
		track={28,116,1004,30,18},body={28,160,1004,420},note={28,588,1004,24,16},clear={28,616,180,52,24},best={220,616,240,52,24},go={732,616,300,52,30},head=20,name=15,cost=20},
	phone={W=1040,H=520,pad=16,title={18,6,420,46,42},line={18,50,170,5},who={400,16,560,24,17},close={966,6,66,62,30},
		track={16,74,1008,28,17},body={16,110,1008,306},note={16,420,1008,26,17},clear={16,450,190,62,24},best={220,450,260,62,24},go={704,450,320,62,30},head=22,name=17,cost=22,row=63},
}
function E.isPhone(v):boolean return v.Y<480 and v.X>v.Y end
function E.layout(v) return if E.isPhone(v) then E.LAYOUT.phone else E.LAYOUT.wide end

-- ------------------------------------------------------------------ pure
local function byId(kit)
	local out={}
	for _,n in TreeView.tree(kit) do out[n.Id]=n end
	return out
end
-- What a build spends.
function E.spent(kit,nodes)
	local all,sum=byId(kit),0
	for _,id in nodes or {} do sum+=(all[id] and all[id].Cost or 0) end
	return sum
end
-- Can this node be added? (nil, or why not in words)
function E.why(kit,nodes,id,budget)
	local all=byId(kit)
	local node=all[id]
	if not node then return "NOT IN THIS TREE" end
	local have={}
	for _,n in nodes do have[n]=true end
	local function named(other) return Text.upper(all[other] and all[other].Name or other) end
	for _,need in node.Requires or {} do
		if not have[need] then return "NEEDS "..named(need) end
	end
	-- (23/12, the playtest F213: taken here without a word of its condition) the tree's
	-- two other rules, which the server applies too: one of several, one or the other
	if node.RequiresAny then
		local any,names=false,{}
		for _,need in node.RequiresAny do any=any or have[need]==true;table.insert(names,named(need)) end
		if not any then return "NEEDS "..table.concat(names," OR ") end
	end
	if node.Exclusive then
		for _,other in nodes do
			if other~=id and all[other] and all[other].Exclusive==node.Exclusive then return "NOT WITH "..named(other)..": ONE OR THE OTHER" end
		end
	end
	if E.spent(kit,nodes)+node.Cost>(budget or E.BUDGET) then return "OVER THE BUDGET" end
	return nil
end
-- Take or drop a node; dropping drops what needs it.
function E.toggle(kit,nodes,id,budget)
	local i=table.find(nodes,id)
	if i then
		table.remove(nodes,i)
		local all=byId(kit)
		local changed=true
		while changed do
			changed=false
			for j=#nodes,1,-1 do
				local n=all[nodes[j]]
				local kept=true
				for _,need in (n and n.Requires) or {} do kept=kept and table.find(nodes,need)~=nil end
				if n and n.RequiresAny then
					local any=false
					for _,need in n.RequiresAny do any=any or table.find(nodes,need)~=nil end
					kept=kept and any
				end
				if not kept then table.remove(nodes,j);changed=true end
			end
		end
		return true
	end
	if E.why(kit,nodes,id,budget) then return false end
	table.insert(nodes,id)
	return true
end
-- His own build (the tree's active nodes), cut to the budget in its order.
function E.fromState(kit,state,budget)
	local nodes={}
	for _,id in (state and state.active) or {} do
		if not E.why(kit,nodes,id,budget) then table.insert(nodes,id) end
	end
	return nodes
end

-- (23/12, the playtest: BEST BUILD entered the cup at once, with his own build)
-- What the grid opens on: the build he entered with last time, else his own.
E.last={}
function E.opening(kit,state,budget)
	local last=E.last[kit]
	if type(last)=="table" and #last>0 then return E.fromState(kit,{active=last},budget) end
	return E.fromState(kit,state,budget)
end
-- What a node does, in one line (the tree's own words, Shared/TreeView.detail).
function E.says(kit,id)
	local node=byId(kit)[id]
	if not node then return "" end
	return Text.upper(node.Name)..(if type(node.Shows)=="string" and node.Shows~="" then "  •  "..node.Shows else "")
end
-- ---- for the DESIGN's page (27/12, Client/EntryInk, Client/EntryPack)
-- The whole tree in columns of `rows` at the most, as the techniques' page hangs it (Shared/Scrolls): a technique, what it costs
-- where it does, then what makes it better. {{name, kind, first (false: the one before goes on), items={{id,name,cost,says}}}}
local function wallOf(kit:string):any return Scrolls.wall(kit,{points=999,free=999,mastery=1e9,unlocked={},active={}}) end
function E.columns(kit:string,rows:number):{any}
	local out={}
	local wall=wallOf(kit)
	for _,roll in (wall and wall.rolls or {}) do
		local items={}
		if roll.node and roll.cost then table.insert(items,{id=roll.node,name=roll.name,cost=roll.cost,says=roll.what}) end
		for _,l in roll.lines do table.insert(items,{id=l.id,name=l.name,cost=l.cost,says=l.short}) end
		for from=1,#items,rows do table.insert(out,{name=roll.name,kind=roll.kind,first=from==1,items=table.move(items,from,math.min(#items,from+rows-1),1,{})}) end
	end
	return out
end
-- The walls they hang on, `n` columns each: a technique is not cut between two walls when it can be whole on the next one.
function E.walls(columns:{any},n:number):{any}
	local out={}
	local i=1
	while i<=#columns do
		local long=1
		while columns[i+long] and not columns[i+long].first do long+=1 end
		if #out==0 or (long<=n and #out[#out]+long>n) then table.insert(out,{}) end
		for k=i,i+long-1 do
			if #out[#out]>=n then table.insert(out,{}) end
			table.insert(out[#out],columns[k])
		end
		i+=long
	end
	return out
end
-- What the next wall holds, in a word; nil when there is no other.
function E.after(walls:{any},at:number):string?
	if #walls<2 then return nil end
	if at==#walls then return "The first techniques" end
	local on={}
	for _,c in walls[at+1] do on[c.kind]=true end
	if on.tech or on.awaken then return "More techniques" end
	return if on.style and on.body then "The style, the body" elseif on.style then "The style" else "The body"
end
-- How each is called on that page: its technique's own name, without « Learn the ».
local named,keyed={},{}
function E.names(kit:string):{[string]:string}
	local out=named[kit]
	if not out then out={};named[kit]=out;for _,c in E.columns(kit,3) do for _,q in c.items do out[q.id]=q.name end end end
	return out
end
-- What makes his the technique a node is for. The server would let him in with « Chidori Focus » and no Chidori, or « Wire Cancel »
-- and no Wire Trap: points for nothing. On this page the technique comes with them, and they stay when it stays.
function E.key(kit:string,id:string):string?
	local map=keyed[kit]
	if not map then
		map={};keyed[kit]=map
		local learn={}
		local wall=wallOf(kit)
		for _,roll in (wall and wall.rolls or {}) do
			if roll.node and roll.cost then learn[roll.key]=roll.node;for _,l in roll.lines do map[l.id]=roll.node end end
		end
		for _,n in TreeView.tree(kit) do
			for _,e in n.Effects or {} do
				local tech=string.match(e[1],"^graph%.stringCancels%.(%w+)")
				if tech and learn[tech] then map[n.Id]=map[n.Id] or learn[tech] end
			end
		end
	end
	return map[id]
end
-- What he takes with a node besides: all it asks for that he does not have (the Chidori with « Cheaper Chidori »), and what the
-- whole costs; nil and why when it cannot come with what he has: {kind="either", id, other} | {kind="unknown", id}.
function E.with(kit:string,nodes:{string},id:string):({string}?,any)
	local all=byId(kit)
	local now=table.clone(nodes)
	local why=nil
	local function add(one:string,deep:number):boolean
		if table.find(now,one) then return true end
		local node=all[one]
		if not node or deep>8 then why={kind="unknown",id=one};return false end
		for _,need in node.Requires or {} do if not add(need,deep+1) then return false end end
		if node.RequiresAny then
			local any=false
			for _,need in node.RequiresAny do any=any or table.find(now,need)~=nil end
			-- (the first of them that can)
			for _,need in node.RequiresAny do
				if any then break end
				local kept=table.clone(now)
				if add(need,deep+1) then any=true else now=kept end
			end
			if not any then return false end
		end
		if node.Exclusive then
			for _,other in now do if all[other] and all[other].Exclusive==node.Exclusive then why={kind="either",id=one,other=other};return false end end
		end
		local key=E.key(kit,one)
		if key and not add(key,deep+1) then return false end
		table.insert(now,one)
		return true
	end
	if not add(id,0) then return nil,why end
	return table.move(now,#nodes+1,#now-1,1,{}),{cost=E.spent(kit,now)-E.spent(kit,nodes)}
end
-- Takes it, and what it asks for; false and why when he cannot: as above, or {kind="budget", id, more, cost, left}.
function E.take(kit:string,nodes:{string},id:string,budget:number?):(boolean,any)
	local more,q=E.with(kit,nodes,id)
	if not more then return false,q end
	local left=(budget or E.BUDGET)-E.spent(kit,nodes)
	if q.cost>left then return false,{kind="budget",id=id,more=more,cost=q.cost,left=left} end
	for _,n in more do table.insert(nodes,n) end
	if not table.find(nodes,id) then table.insert(nodes,id) end
	return true,more
end
-- Leaves it, and what cannot do without it: those.
function E.leave(kit:string,nodes:{string},id:string):{string}
	local was,out=table.clone(nodes),{id}
	local i=1
	while out[i] do
		if table.find(nodes,out[i]) then E.toggle(kit,nodes,out[i]) end
		for _,n in was do if not table.find(out,n) and (not table.find(nodes,n) or E.key(kit,n)==out[i]) then table.insert(out,n) end end
		i+=1
	end
	return table.move(out,2,#out,1,{})
end
-- The dearest of what still fits, for what he has left; nil: nothing does.
function E.fits(kit:string,nodes:{string},budget:number?):string?
	local left=(budget or E.BUDGET)-E.spent(kit,nodes)
	local best,most=nil,0
	for _,n in TreeView.tree(kit) do
		if not table.find(nodes,n.Id) then
			local more,q=E.with(kit,nodes,n.Id)
			if more and q.cost<=left and q.cost>most then best,most=n.Id,q.cost end
		end
	end
	return best
end
-- What is told of it, the longest first: a small screen takes the one it has room for.
local function points(n:number):string return n..(if n==1 then " point" else " points") end
local function both(names,list:{string}):string
	return if #list==1 then names[list[1]] elseif #list==2 then names[list[1]].." and "..names[list[2]] else #list.." more"
end
function E.refusal(kit:string,why:any):{string}
	local names=E.names(kit)
	if why.kind=="either" then return {names[why.id].." or "..names[why.other]..", not both"} end
	if why.kind~="budget" then return {"It cannot come with you"} end
	local left=(if why.left==0 then "No points" else points(why.left)).." left. "
	if #why.more==0 then return {left..names[why.id].." needs "..why.cost,names[why.id].." needs "..why.cost} end
	local pair=(if #why.more==1 then names[why.more[1]].." and "..names[why.id] else names[why.id].." and what it asks for").." need "..why.cost
	return {left..pair,pair,names[why.id].." needs "..why.cost}
end
function E.brings(kit:string,more:{string}):string return both(E.names(kit),more)..(if #more==1 then " comes with it" else " come with it") end
function E.stays(kit:string,gone:{string}):string return both(E.names(kit),gone)..(if #gone==1 then " stays too" else " stay too") end
E.HINT=25 -- points: with more than that left, nothing is proposed
function E.rest(kit:string,nodes:{string},budget:number?):{string}
	local left=(budget or E.BUDGET)-E.spent(kit,nodes)
	if left<=0 then return {"Every point is used"} end
	local one=if left<=E.HINT then E.fits(kit,nodes,budget) else nil
	if not one then return {points(left).." left"} end
	return {points(left).." left. "..E.names(kit)[one].." still fits",points(left).." left"}
end
-- The height of a row so the longest branch ends above the buttons.
function E.rowHeight(rows,room) return math.clamp(math.floor(room/math.max(1,rows)),30,46) end

-- ------------------------------------------------------------------ page
function E.new(kit,gui,send)
	local self=setmetatable({kit=kit,gui=gui,send=send,drawn={},nodes={},budget=E.BUDGET},E)
	self.M=kit.MANGA
	self:build()
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function() self:build();self:fit() end) end)
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
			if not self.root.Visible or (kit.free and not kit.free()) then return end
			if input.KeyCode==Enum.KeyCode.ButtonB or (input.KeyCode==Enum.KeyCode.Escape and not processed) then self:hide() end
		end)
	end)
	return self
end
function E:fit()
	local v=workspace.CurrentCamera.ViewportSize
	local L=self.L
	local s=if E.isPhone(v) then self.kit.fitScale(v,L.W+14,L.H+14,1.1) else self.kit.fitScale(Vector2.new(v.X,v.Y-58),L.W+24,L.H+24,1.1)
	self.scale.Scale=s
	-- (clear of Roblox's own buttons, on a small phone)
	if self.titleWord and self.kit.clearBar then
		local x=self.kit.clearBar((v.X-L.W*s)/2,(v.Y-L.H*s)/2,s,L.title[1],L.title[2])
		self.titleWord.Position=UDim2.fromOffset(x,L.title[2]);self.titleLine.Position=UDim2.fromOffset(x+L.line[1]-L.title[1],L.line[2])
		-- (his kit and his points after it, where they stand on its line)
		if self.who and L.who[2]<L.line[2] then
			local at=math.max(L.who[1],x+262)
			self.who.Position=UDim2.fromOffset(at,L.who[2]);self.who.Size=UDim2.fromOffset(L.close[1]-12-at,L.who[4])
		end
	end
end
-- The page at this screen's layout (built again when a window changes class).
function E:build()
	local L=E.layout(workspace.CurrentCamera.ViewportSize)
	if self.L==L then return end
	self.L=L
	local kit,M=self.kit,self.M
	local open=self.root~=nil and self.root.Visible
	if self.root then self.root:Destroy();table.clear(self.drawn) end
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	local function at(r) return UDim2.fromOffset(r[1],r[2]),UDim2.fromOffset(r[3],r[4]) end
	self.root=kit.frame(self.gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	self.root.ZIndex=78;self.root.Visible=open;self.root.Active=true;self.root.Name="CupEntry"
	local card=kit.frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(L.W,L.H),M.paper,0)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=79
	kit.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.scale=kit.create("UIScale",card,{Scale=1})
	self:fit()
	local function z(o,d) o.ZIndex=80+(d or 0);return o end
	local p,s=at(L.title);self.titleWord=z(kit.text(card,"TOURNAMENT ENTRY",p,s,L.title[5],M.ink,kit.TITLE_FONT))
	p,s=at(L.line);self.titleLine=z(kit.frame(card,p,s,M.red,0))
	p,s=at(L.who);self.who=z(kit.text(card,"",p,s,L.who[5],M.brown or M.ink,STRONG))
	self:fit()
	p,s=at(L.close);self.close=z(kit.button(card,"X",p,s,function() self:hide() end,M.ink),2)
	self.close.TextColor3=M.cream;self.close.TextSize=L.close[5]
	-- the budget
	p,s=at(L.track)
	local track=z(kit.frame(card,p,s,M.back or M.paper,0))
	kit.create("UIStroke",track,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	track.Name="Track"
	self.fill=z(kit.frame(track,UDim2.fromOffset(0,0),UDim2.new(0,0,1,0),M.red,0),1)
	-- (23/12, drawn: ink letters on the red, then on a dark well) cream, an ink edge
	self.spentText=z(kit.text(track,"",UDim2.fromOffset(10,0),UDim2.new(1,-20,1,0),L.track[5],M.cream,STRONG),2)
	kit.create("UIStroke",self.spentText,{Color=M.ink,Thickness=1.5,Transparency=.25,ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual})
	p,s=at(L.body)
	self.body=z(kit.create("ScrollingFrame",card,{Name="Techniques",Position=p,Size=s,BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=if L.row then 6 else 0,ScrollBarImageColor3=M.cream,ScrollBarImageTransparency=.4,ScrollingDirection=Enum.ScrollingDirection.Y,CanvasSize=UDim2.new()}))
	p,s=at(L.note);self.note=z(kit.text(card,"",p,s,L.note[5],M.red,STRONG))
	self.note.TextScaled=true;kit.create("UITextSizeConstraint",self.note,{MaxTextSize=L.note[5],MinTextSize=10})
	local function press(r,label,fn,color,ink)
		local bp,bs=at(r)
		local b=z(kit.button(card,label,bp,bs,fn,color),1);b.TextColor3=ink;b.TextSize=r[5]
		return b
	end
	self.clear=press(L.clear,"CLEAR",function() table.clear(self.nodes);self:draw() end,M.paper,M.ink)
	kit.create("UIStroke",self.clear,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.best=press(L.best,"BEST BUILD",function() self:fillBest() end,M.paper,M.ink)
	kit.create("UIStroke",self.best,{Color=M.ink,Thickness=3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	self.go=press(L.go,"ENTER",function() self:enter(self.nodes) end,M.red,M.cream)
	if open and self.fighter then self:say();self:draw() end
end

-- (27/12, DEV, the DESIGN's V8) The page drawn since, behind the switch (Client/EntryInk): made the first time it is asked for,
-- it shows what this one holds, and enters with it.
function E:pageOf()
	local on=false
	pcall(function() on=require(script.Parent.PageKit).enabled() end)
	if on and self.page==nil then
		local ok,made=pcall(function() return require(script.Parent.EntryInk).open(self) end)
		if not ok then warn("[CupEntry] "..tostring(made)) end
		self.page=ok and made or false
	end
	return if on and self.page then self.page else nil
end
function E:shown() return self.root.Visible or (self.page~=nil and self.page~=false and self.page:shown()) end
function E:hide()
	self.root.Visible=false
	if self.page and self.page:shown() then self.page:hide() end
end
function E:show(fighter,state)
	self.fighter=fighter
	self.nodes=E.opening(fighter,state,self.budget)
	self.bestNodes=state and type(state.best)=="table" and state.best or nil
	local page=self:pageOf()
	if page then self.root.Visible=false;page:show() return end
	self.note.Text=""
	self:build();self:say()
	self.root.Visible=true
	self:draw()
end
function E:say() self.who.Text=Text.upper(KitTexts.name(self.fighter)).."  •  THE WHOLE TREE IS OPEN  •  "..self.budget.." POINTS TO SPEND" end
-- The best build put on the grid for him to see and change; ENTER enters.
-- (Without one from the server, it chooses as he enters, as before.)
function E:fillBest()
	if not self.bestNodes then self:enter(nil) return end
	self.nodes=E.fromState(self.fighter,{active=self.bestNodes},self.budget)
	self.note.Text="THE BEST BUILD FOR "..self.budget.." POINTS  •  CHANGE IT OR PRESS ENTER"
	self:draw()
end
function E:enter(nodes)
	if nodes and #nodes>0 then E.last[self.fighter]=table.clone(nodes) end
	self.send("CupStart",{player=self.fighter,nodes=if nodes then table.clone(nodes) else nil})
	self:hide()
end

function E:draw()
	local kit,M,L=self.kit,self.M,self.L
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	for _,d in self.drawn do d:Destroy() end
	table.clear(self.drawn)
	local layout=TreeView.layout(self.fighter,nil)
	local spent=E.spent(self.fighter,self.nodes)
	self.fill.Size=UDim2.new(math.clamp(spent/self.budget,0,1),0,1,0)
	self.spentText.Text=string.format("%d / %d POINTS  •  %d TECHNIQUES",spent,self.budget,#self.nodes)
	self.chips={}
	if not layout then return end
	local n=#layout.branches
	local colW=math.floor((L.body[3]-(if L.row then 12 else 0)-(n-1)*12)/n)
	local rows=1
	for _,branch in layout.branches do rows=math.max(rows,#branch.nodes) end
	local rowH=L.row or E.rowHeight(rows,L.body[4]-34)
	self.body.CanvasSize=UDim2.fromOffset(0,if L.row then 34+rows*rowH else 0)
	for b,branch in layout.branches do
		local x=(b-1)*(colW+12)
		local head=kit.text(self.body,branch.name,UDim2.fromOffset(x,0),UDim2.fromOffset(colW,26),L.head,M.ink,kit.TITLE_FONT,Enum.TextXAlignment.Center)
		head.ZIndex=81;table.insert(self.drawn,head)
		for i,node in branch.nodes do
			local taken=table.find(self.nodes,node.id)~=nil
			local why=if taken then nil else E.why(self.fighter,self.nodes,node.id,self.budget)
			local chip=kit.button(self.body,"",UDim2.fromOffset(x,30+(i-1)*rowH),UDim2.fromOffset(colW,rowH-6),function()
				if E.toggle(self.fighter,self.nodes,node.id,self.budget) then self.note.Text=E.says(self.fighter,node.id) else self.note.Text=E.why(self.fighter,self.nodes,node.id,self.budget) or "" end
				self:draw()
			end,if taken then M.ink else M.paper)
			chip.ZIndex=82;table.insert(self.drawn,chip)
			kit.create("UIStroke",chip,{Color=if node.major then M.red else M.ink,Thickness=if node.major then 3 else 2,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
			chip.BackgroundTransparency=if why and not taken then .45 else 0
			local ink=if taken then M.cream else M.ink
			local name=kit.text(chip,Text.upper(node.name),UDim2.fromOffset(8,0),UDim2.new(1,-50,1,0),L.name,ink,STRONG)
			name.ZIndex=83;name.TextScaled=true
			kit.create("UITextSizeConstraint",name,{MaxTextSize=L.name,MinTextSize=9})
			kit.text(chip,tostring(node.cost),UDim2.new(1,-40,0,0),UDim2.new(0,32,1,0),L.cost,if taken then M.cream else M.red,kit.TITLE_FONT,Enum.TextXAlignment.Right).ZIndex=83
			-- what it does, under the mouse (a tap says it too)
			pcall(function() chip.MouseEnter:Connect(function() self.note.Text=why or E.says(self.fighter,node.id) end) end)
			self.chips[node.id]=chip
		end
	end
end

return E
