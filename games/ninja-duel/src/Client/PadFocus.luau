-- The gold ring of the chosen button is the gamepad's (23/12, DEV, the
-- playtest F44: it stood round REMATCH and round « ‹ » with a keyboard and a
-- mouse, where it means nothing). Every screen still names the button a pad
-- starts on (GuiService.SelectedObject); here that choice waits, unseen, until
-- a pad is really in hand, and it is let go as soon as the mouse or the
-- keyboard speaks again.
local Focus={}
Focus.PADS={Gamepad1=true,Gamepad2=true,Gamepad3=true,Gamepad4=true,Gamepad5=true,Gamepad6=true,Gamepad7=true,Gamepad8=true}
function Focus.isPad(name:string):boolean
	return Focus.PADS[name]==true
end
-- (pure) What to do: `selected` is chosen now, `kept` waits, `pad` in hand.
-- Returns the choice to show (or nil) and the one to keep.
function Focus.settle(selected,kept,pad:boolean,alive:(any)->boolean)
	if pad then
		if selected~=nil then return selected,nil end
		if kept~=nil and alive(kept) then return kept,nil end
		return nil,nil
	end
	if selected~=nil then return nil,selected end
	return nil,if kept~=nil and alive(kept) then kept else nil
end
-- On screen, up to its ScreenGui.
function Focus.alive(button):boolean
	local node=button
	while node and not node:IsA("LayerCollector") do
		if node:IsA("GuiObject") and not node.Visible then return false end
		node=node.Parent
	end
	return node~=nil and node:IsA("ScreenGui") and node.Enabled
end
-- (24/12, DEC-070; François will try the game on a PlayStation) THE PAGES. With a pad
-- in hand, an open page always has a button chosen, and it is one of its own:
--   * six pages opened with nothing chosen (the settings, THE 8, the big map, the
--     tables, the tournament's entry, the racket): the stick did nothing;
--   * from the last button of any page the stick went on to what lies behind it, the
--     round map, the scroll: a page keeps the stick inside (its SelectionGroup);
--   * a page drawn again under his thumb (a look worn, a tab, a node learned) lost
--     the button: the one nearest to where he was is chosen;
--   * L1 and R1 turn a page's tabs.
-- Focus.page(open, main, tabs): `open()` the page's own root while it is open, else
-- nil; `main()` the button it starts on (none: the first from the top); `tabs(step)`.
Focus.pages={}
function Focus.page(open,main,tabs)
	table.insert(Focus.pages,{open=open,main=main,tabs=tabs})
end
-- (pure) The page on top among `open` ({root, page}): the one drawn last.
function Focus.top(open)
	local best=nil
	for _,p in open do if best==nil or (p.root.ZIndex or 1)>=(best.root.ZIndex or 1) then best=p end end
	return best
end
-- (pure) The first button of a page, from its top, then its left; `buttons`:
-- {{x, y, w, h, button}}.
function Focus.first(buttons)
	local best=nil
	for _,b in buttons do
		if b.w>4 and b.h>4 and (best==nil or b.y<best.y-8 or (math.abs(b.y-best.y)<=8 and b.x<best.x)) then best=b end
	end
	return best and best.button or nil
end
-- (pure) The one nearest to (x, y), its middle.
function Focus.nearest(buttons,x,y)
	local best,bestD=nil,math.huge
	for _,b in buttons do
		if b.w>4 and b.h>4 then
			local dx,dy=b.x+b.w/2-x,b.y+b.h/2-y
			local d=dx*dx+dy*dy
			if d<bestD then best,bestD=b,d end
		end
	end
	return best and best.button or nil
end
local function buttonsOf(root)
	local out={}
	for _,d in root:GetDescendants() do
		if d:IsA("GuiButton") and d.Selectable and Focus.alive(d) then
			local at,size=d.AbsolutePosition,d.AbsoluteSize
			table.insert(out,{x=at.X,y=at.Y,w=size.X,h=size.Y,button=d})
		end
	end
	return out
end
-- The page open now, or nil.
function Focus.current()
	local open={}
	for _,p in Focus.pages do
		local ok,root=pcall(p.open)
		if ok and root and Focus.alive(root) then table.insert(open,{root=root,page=p}) end
	end
	return Focus.top(open)
end
local kept_={}
function Focus.keep(root)
	if kept_[root] then return end
	kept_[root]=true
	pcall(function()
		root.SelectionGroup=true
		for _,side in {"Up","Down","Left","Right"} do root["SelectionBehavior"..side]=Enum.SelectionBehavior.Stop end
	end)
end
Focus.last=nil -- {root, x, y}: where he was on the open page
function Focus.step(GS)
	local top=Focus.current()
	if not top then
		Focus.last=nil
		-- (27/12) nothing open: what is no longer on screen is let go, or his next A is for it
		if GS.SelectedObject and not Focus.alive(GS.SelectedObject) then GS.SelectedObject=nil end
		return
	end
	Focus.keep(top.root)
	local now=GS.SelectedObject
	if now and now:IsDescendantOf(top.root) and Focus.alive(now) then
		local at,size=now.AbsolutePosition,now.AbsoluteSize
		Focus.last={root=top.root,x=at.X+size.X/2,y=at.Y+size.Y/2}
		return
	end
	local pick=nil
	if Focus.last and Focus.last.root==top.root then pick=Focus.nearest(buttonsOf(top.root),Focus.last.x,Focus.last.y) end
	if not pick then
		local ok,main=pcall(function() return top.page.main and top.page.main() end)
		pick=if ok and main and Focus.alive(main) then main else Focus.first(buttonsOf(top.root))
	end
	if pick then GS.SelectedObject=pick end
end
function Focus.start()
	local UIS=game:GetService("UserInputService")
	local GS=game:GetService("GuiService")
	local kept,busy=nil,false
	local function settle()
		if busy then return end
		busy=true
		pcall(function()
			local show,keep=Focus.settle(GS.SelectedObject,kept,Focus.isPad(UIS:GetLastInputType().Name),Focus.alive)
			kept=keep
			if GS.SelectedObject~=show then GS.SelectedObject=show end
		end)
		busy=false
	end
	GS:GetPropertyChangedSignal("SelectedObject"):Connect(settle)
	UIS.LastInputTypeChanged:Connect(settle)
	settle()
	local slow=0
	game:GetService("RunService").Heartbeat:Connect(function(dt)
		slow-=dt
		if slow>0 then return end
		slow=.15
		if Focus.isPad(UIS:GetLastInputType().Name) then pcall(Focus.step,GS) end
	end)
	UIS.InputBegan:Connect(function(input)
		local step=if input.KeyCode==Enum.KeyCode.ButtonL1 then -1 elseif input.KeyCode==Enum.KeyCode.ButtonR1 then 1 else nil
		if not step then return end
		local ok,top=pcall(Focus.current)
		if ok and top and top.page.tabs then Focus.last=nil;pcall(top.page.tabs,step) end
	end)
end
return Focus
