-- (26/12, passe commune 6) The work places open on the DESIGN's new screens: build.py sets the workspace's
-- NinjaUI4 there, the release keeps the screens before them until François says yes (Config.UI4). F3 goes
-- from the ones to the others, on the spot, so that he compares them where he plays: the menu, what is
-- written over the village, the words over the people, the techniques, the dressing room, the whole screen
-- of a duel. What is made once stays new until the next Play: the painted map and the big map's page,
-- the pebbles of the street's keys, the cut of the clothes.
-- Shift+F3 shows them one after the other, without a fight (Client/DevTour).
-- Studio and the debug places only (build.py leaves every Dev* source out of the release).
local Pages={}
Pages.KEY=Enum.KeyCode.F3
Pages.SAY=2.6 -- s the line stays
-- (pure) What the line says once the screens are `on`.
function Pages.words(on)
	return if on then "NOUVEAUX ÉCRANS  ·  F3 : ceux d'avant" else "ÉCRANS D'AVANT  ·  F3 : les nouveaux"
end
local function on()
	local ok,is=pcall(function() return require(script.Parent.PageKit).enabled() end)
	return ok and is==true
end
Pages.on=on
-- Each step alone: one that breaks leaves the others.
local function try(what,fn,...)
	local ok,err=pcall(fn,...)
	if not ok then warn("[NinjaDuel] DevPages, "..what..": "..tostring(err)) end
	return ok
end
-- `ctx`: {hub() = Client/HubClient's, ui = Client/UI's}. Returns what is on now.
function Pages.flip(ctx)
	local hub=ctx.hub and ctx.hub() or nil
	local ink=hub and hub.ink
	local want=not on()
	-- everything closed by what opened it, before the switch turns
	if hub then
		try("close",function()
			if ctx.ui then for _,name in {"dressing","dojo"} do local p=ctx.ui[name];if p and p:shown() then p.onHide=nil;(p.close or p.hide)(p) end end end
			hub:closePanels();hub:hideCard();hub:toggleMenu(false)
		end)
	end
	workspace:SetAttribute("NinjaUI4",want)
	if ink then try("village",ink.swap4,ink,want) end
	if hub then
		try("words",function()
			local Tag=require(script.Parent.TalkTag)
			if want then
				hub.tag=Tag;Tag.changed=function() hub:refreshMarkers() end;Tag.start()
			else Tag.stop();hub.tag=nil end
		end)
		-- (the signs over the masters' heads are cut once: Hub:refreshMarkers makes them again, in the other letters)
		try("signs",function() for key,m in hub.markers do if m then m.gui:Destroy() end;hub.markers[key]=nil end end)
	end
	if ctx.ui then
		try("cards",function()
			local UI=require(script.Parent.UI)
			UI.pageHud(true)
			if not want then require(script.Parent.PageHud).clear(ctx.ui) end
		end)
		try("fight",function()
			require(script.Parent.UI).fightHud(true)
			ctx.ui:fightScreen();ctx.ui:endScreen();ctx.ui:openScreen()
		end)
	end
	-- (the round map is larger on the new ones: everything set again for this window)
	if hub then try("hub",function() hub:layout();hub:refreshMarkers();hub:refreshHud() end) end
	Pages.say(Pages.words(want))
	return want
end
function Pages.say(text)
	pcall(function()
		local gui=Pages.gui
		if not gui then
			gui=Instance.new("ScreenGui");gui.Name="NinjaDuelDevPages";gui.ResetOnSpawn=false;gui.DisplayOrder=112
			gui:SetAttribute("CleanKeep",true)
			local l=Instance.new("TextLabel");l.Name="Say";l.AnchorPoint=Vector2.new(.5,0);l.Position=UDim2.new(.5,0,0,14)
			l.Size=UDim2.fromOffset(460,30);l.BackgroundColor3=Color3.fromRGB(20,24,30);l.BackgroundTransparency=.15;l.BorderSizePixel=0
			l.TextColor3=Color3.new(1,1,1);l.TextSize=16;l.Font=Enum.Font.GothamBold;l.Parent=gui
			gui.Parent=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
			Pages.gui=gui
		end
		gui.Say.Text=text;gui.Enabled=true
		local mine={};Pages.last=mine
		task.delay(Pages.SAY,function() if Pages.last==mine then gui.Enabled=false end end)
	end)
end
function Pages.install(ctx)
	if not game:GetService("RunService"):IsStudio() then return nil end
	local UIS=game:GetService("UserInputService")
	UIS.InputBegan:Connect(function(key,processed)
		-- (with Shift: the tour of the screens, Client/DevTour)
		if not processed and key.KeyCode==Pages.KEY and not (UIS:IsKeyDown(Enum.KeyCode.LeftShift) or UIS:IsKeyDown(Enum.KeyCode.RightShift)) then Pages.flip(ctx) end
	end)
	return Pages
end
return Pages
