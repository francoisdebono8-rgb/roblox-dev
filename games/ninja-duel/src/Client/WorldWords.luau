-- (01/01/2027, François, in the wardrobe: « ça aussi on voit les écrits derrière ») What is written over the village (the masters'
-- names, which a new player sees through the walls, the rivals', the other players', the rogues', what passers-by say, the boards)
-- belongs to the street: while a page is over it, or somebody speaks to him, none of it is seen, whoever wrote it.
--   Words.cover(on)   Client/HubClient says so (Hub:covered)
-- Each has its own rule for when it shows and would switch itself on again: it is not switched off but moved out of the world, and
-- put back where it was. What is not the street's is left alone (Words.OTHERS): a fight's, an effect drawn on a label, what a page
-- writes over its own ninja. Presentation only.
-- (02/01/2027, counted in Studio: four labels of sixteen gone from its memory) Both lists hold their labels (no weak keys: Luau drops an
-- instance nobody else names, still in the world); one that leaves the world leaves them (W.gone).
local W={covered=false,was={}}
W.AWAY=Vector3.new(0,-1e5,0)
W.OTHERS={"NinjaDuels","NinjaDuelFX","NinjaDuelSprites","PageNinja"}

-- Whether that label is the village's.
function W.ours(gui):boolean
	if gui.ClassName~="BillboardGui" then return false end
	for _,name in W.OTHERS do if gui:FindFirstAncestor(name) then return false end end
	return true
end
function W.put(gui)
	local was=W.was[gui]
	if W.covered and was==nil then
		W.was[gui]=gui.StudsOffsetWorldSpace
		gui.StudsOffsetWorldSpace=W.AWAY
	elseif not W.covered and was~=nil then
		W.was[gui]=nil
		gui.StudsOffsetWorldSpace=was
	end
end
function W.cover(on:boolean)
	if W.covered==on then return end
	W.covered=on
	for gui in if on then W.list else table.clone(W.was) do W.put(gui) end
end
-- Every label there is and every one to come, under `roots` (his screen, the world).
W.list={}
function W.take(gui)
	if not W.ours(gui) then return end
	W.list[gui]=true
	W.put(gui)
end
function W.gone(gui)
	local was=W.was[gui]
	W.list[gui],W.was[gui]=nil,nil
	if was~=nil then gui.StudsOffsetWorldSpace=was end -- (it may only be changing places)
end
function W.start(roots)
	if W.started then return end
	W.started=true
	for _,root in roots do
		root.DescendantAdded:Connect(function(d) if d.ClassName=="BillboardGui" then W.take(d) end end)
		root.DescendantRemoving:Connect(function(d) if W.list[d] then W.gone(d) end end)
		-- (the village is tens of thousands of things: a slice a frame)
		task.spawn(function() for i,d in root:GetDescendants() do if d.ClassName=="BillboardGui" then W.take(d) end;if i%4000==0 then task.wait() end end end)
	end
end
return W
