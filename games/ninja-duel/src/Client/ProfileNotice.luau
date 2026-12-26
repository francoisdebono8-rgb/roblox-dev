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
-- (26/12, the DESIGN's V8) the same in the village's one form (Client/Say): said six seconds, and again while it lasts
Notice.SENTENCE={
	offline="Nothing is being saved right now. You can play",
	failed="Your profile did not load yet. Nothing is saved",
	lost="Reloading your profile. The last gains may be lost",
}
Notice.AGAIN=90
-- (pure) The line for a state, or nil.
function Notice.line(state) return Notice.TEXT[state or ""] end

function Notice.start()
	if Notice.started then return end
	Notice.started=true
	local player=Players.LocalPlayer
	if not player then return end
	local gui,label
	local show
	function show()
		local state=player:GetAttribute("NinjaProfile")
		local line=Notice.line(state)
		local stamp={};Notice.stamp=stamp
		if not line then if gui then gui.Enabled=false end;pcall(function() require(script.Parent.Say).clear("profile") end);return end
		local okS,told=pcall(function() return require(script.Parent.Say).say("close",Notice.SENTENCE[state],{key="profile",hold=6}) end)
		if okS and told then
			if gui then gui.Enabled=false end
			task.delay(Notice.AGAIN,function() if Notice.stamp==stamp then show() end end)
			return
		end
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
