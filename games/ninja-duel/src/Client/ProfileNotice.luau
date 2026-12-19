-- (18/12, DEC-056, JOUEUR-004, audit du 17: « informer le joueur et suspendre
-- les opérations payantes et la progression tant que la persistance n'est pas
-- confirmée ») When his profile does not save (the player attribute
-- NinjaProfile, Server/Progression: "offline", the server's store does not
-- answer; "failed", his profile did not load), one line at the top says so:
-- he can play, nothing is kept. Gone as soon as it saves again.
local Players=game:GetService("Players")
local Notice={}
Notice.TEXT={
	offline="ROBLOX SAVES ARE DOWN  •  PLAY ON, NOTHING IS KEPT FOR NOW",
	failed="YOUR PROFILE DID NOT LOAD  •  TRYING AGAIN, NOTHING IS KEPT FOR NOW",
	-- (19/12, audit du code A4) his profile's lease lost: loaded again
	lost="YOUR PROFILE WAS TAKEN BACK  •  RELOADING IT, THE LAST GAINS MAY BE LOST",
}
-- (pure) The line for a state, or nil.
function Notice.line(state) return Notice.TEXT[state or ""] end

function Notice.start()
	if Notice.started then return end
	Notice.started=true
	local player=Players.LocalPlayer
	if not player then return end
	local gui,label
	local function show()
		local line=Notice.line(player:GetAttribute("NinjaProfile"))
		if not line then if gui then gui.Enabled=false end;return end
		if not gui then
			local pg=player:WaitForChild("PlayerGui",10)
			if not pg then return end
			gui=Instance.new("ScreenGui");gui.Name="NinjaProfileNotice";gui.ResetOnSpawn=false;gui.DisplayOrder=125;gui.IgnoreGuiInset=true
			label=Instance.new("TextLabel");label.AnchorPoint=Vector2.new(.5,0);label.Position=UDim2.new(.5,0,0,8);label.Size=UDim2.fromOffset(560,26)
			label.BackgroundColor3=Color3.fromRGB(28,22,20);label.BackgroundTransparency=.2;label.TextColor3=Color3.fromRGB(240,228,206)
			label.Font=Enum.Font.GothamBold;label.TextSize=14;label.TextScaled=false;label.Parent=gui
			local c=Instance.new("UICorner");c.CornerRadius=UDim.new(0,6);c.Parent=label
			local size=Instance.new("UISizeConstraint");size.MaxSize=Vector2.new(560,26);size.Parent=label
			label.Size=UDim2.new(.92,0,0,26)
			gui.Parent=pg
		end
		label.Text=line
		gui.Enabled=true
	end
	player:GetAttributeChangedSignal("NinjaProfile"):Connect(show)
	show()
end
return Notice
