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
end
return Focus
