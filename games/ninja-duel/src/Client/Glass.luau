-- The whole glass of a phone. The HUD's own sheet stops at the notch, and as far from the
-- edge on the other side, so that nothing one reads or touches lies under it. What is only
-- a veil must not stop there.
-- (23/12, seen in Studio at an iPhone's size) The duel's vignette ended on a straight line
-- down each side of the screen, 47 px in, for the whole fight; the black bars of a scene
-- and of an ultimate, the bands of « VS », stopped square at the same place, the street
-- bare beside them.
local Glass={}

-- A sheet over the whole glass, beside `gui` (a ScreenGui) and `over` layers from it (-1:
-- just under it). Nil where there is none to put it beside: draw in `gui` then.
function Glass.sheet(gui,name:string,over:number?)
	local made=nil
	pcall(function()
		local host=gui:IsA("ScreenGui") and gui.Parent
		if not host then return end
		local s=Instance.new("ScreenGui")
		s.Name=name;s.ResetOnSpawn=false
		s.ScreenInsets=Enum.ScreenInsets.None;s.ClipToDeviceSafeArea=false
		s.DisplayOrder=gui.DisplayOrder+(over or -1);s.ZIndexBehavior=Enum.ZIndexBehavior.Sibling
		s.Parent=host
		made=s
	end)
	return made
end

-- The HUD's own, under it: made once.
local own=setmetatable({},{__mode="k"})
function Glass.of(gui)
	own[gui]=own[gui] or Glass.sheet(gui,"NinjaDuelGlass",-1)
	return own[gui]
end

-- `twin`, on the glass, is seen when `frame`, in the HUD, is.
function Glass.follow(twin,frame)
	local function same() twin.Visible=frame.Visible end
	frame:GetPropertyChangedSignal("Visible"):Connect(same);same()
end

return Glass
