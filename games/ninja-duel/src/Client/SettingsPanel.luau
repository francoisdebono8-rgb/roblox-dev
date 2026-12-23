-- SETTINGS (DESIGN, step 5, DEC-049): the sound, the camera's sensitivity, the way
-- to the controls (Client/ControlsSheet), and on the test place REPORT A PROBLEM. A
-- page of the manga.
--
-- What it sets, for the DEV to read (attributes on the LocalPlayer, kept for
-- the session): NinjaVolume (0..1, also applied to SoundService's groups and
-- loose sounds here) and NinjaCameraSensitivity (0.4..2). REPORT sends
-- "Report" {text, where} — the DEV records it (the test place's button).
local S={}
S.__index=S
-- (23/12) five rows for every screen; the report's button under them on the test place.
S.W,S.H,S.REPORT_H=860,416,76
S.STEPS={volume=.1,sensitivity=.2,music=.1,ambience=.1}
S.LIMITS={volume={0,1},sensitivity={.4,2},music={0,1},ambience={0,1}}
S.MAX_REPORT=300
-- ------------------------------------------------------------------ pure
function S.step(value,kind,dir)
	local lo,hi=S.LIMITS[kind][1],S.LIMITS[kind][2]
	local v=math.clamp((value or 1)+dir*S.STEPS[kind],lo,hi)
	return math.floor(v*100+.5)/100
end
function S.percent(v) return string.format("%d%%",math.floor((v or 0)*100+.5)) end
-- A report as sent: trimmed, capped, and where it was made.
function S.report(text,where)
	text=tostring(text or ""):gsub("^%s+",""):gsub("%s+$","")
	if #text==0 then return nil end
	return {text=text:sub(1,S.MAX_REPORT),where=tostring(where or "")}
end
-- Is this the test place? (the DEV's attribute on workspace)
function S.testPlace()
	local ok,on=pcall(function() return workspace:GetAttribute("NinjaTestPlace") end)
	return ok and on==true
end

-- ------------------------------------------------------------------ page
function S.new(kit,gui,send)
	local self=setmetatable({kit=kit,send=send,volume=1,sensitivity=1,music=1,ambience=1},S)
	local M=kit.MANGA
	self.M=M
	local STRONG=kit.STRONG_FONT or kit.BODY_FONT
	self.root=kit.frame(gui,UDim2.fromScale(0,0),UDim2.fromScale(1,1),M.ink,.35)
	self.root.ZIndex=78;self.root.Visible=false;self.root.Active=true;self.root.Name="Settings"
	local card=kit.frame(self.root,UDim2.fromScale(.5,.5),UDim2.fromOffset(S.W,S.H),M.paper,0)
	card.AnchorPoint=Vector2.new(.5,.5);card.ZIndex=79
	kit.create("UIStroke",card,{Color=M.ink,Thickness=4,ApplyStrokeMode=Enum.ApplyStrokeMode.Border})
	local scale=kit.create("UIScale",card,{Scale=1})
	-- (23/12, seen at 844 x 390: a list of keys on a phone, buttons of 24 px) the rows
	-- as large as the screen lets them; the keys have their own page
	local title,stroke
	local function fit()
		local v=workspace.CurrentCamera.ViewportSize
		local h=S.H+(if S.testPlace() or self.forceReport then S.REPORT_H else 0)
		card.Size=UDim2.fromOffset(S.W,h)
		local s=(kit.pageFit or kit.fitScale)(v,S.W,h)
		scale.Scale=s
		if title then
			local x=if kit.clearBar then kit.clearBar((v.X-S.W*s)/2,(v.Y-h*s)/2,s,28,10) else 28
			title.Position=UDim2.fromOffset(x,10);stroke.Position=UDim2.fromOffset(x,70)
		end
	end
	self.fit=fit
	pcall(function() workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit) end);fit()
	local function z(o,d) o.ZIndex=80+(d or 0);return o end
	local function ring(o,t) kit.create("UIStroke",o,{Color=M.ink,Thickness=t or 3,ApplyStrokeMode=Enum.ApplyStrokeMode.Border});return o end
	title=z(kit.text(card,"SETTINGS",UDim2.fromOffset(28,10),UDim2.fromOffset(500,64),60,M.ink,kit.TITLE_FONT))
	stroke=z(kit.frame(card,UDim2.fromOffset(28,70),UDim2.fromOffset(180,6),M.red,0))
	self.close=z(kit.button(card,"X",UDim2.fromOffset(S.W-88,14),UDim2.fromOffset(68,68),function() self:hide() end,M.ink),2)
	self.close.TextColor3=M.cream;self.close.TextSize=34
	-- a row: its name, − value +
	local function stepper(y,name,kind)
		z(kit.text(card,name,UDim2.fromOffset(28,y),UDim2.fromOffset(330,56),28,M.ink,kit.TITLE_FONT))
		local minus=z(kit.button(card,"−",UDim2.fromOffset(370,y),UDim2.fromOffset(64,56),function() self:set(kind,-1) end,M.paper),1)
		minus.TextSize=36;minus.TextColor3=M.ink;ring(minus)
		local value=z(kit.text(card,"",UDim2.fromOffset(444,y),UDim2.fromOffset(120,56),30,M.ink,STRONG,Enum.TextXAlignment.Center))
		local plus=z(kit.button(card,"+",UDim2.fromOffset(574,y),UDim2.fromOffset(64,56),function() self:set(kind,1) end,M.paper),1)
		plus.TextSize=36;plus.TextColor3=M.ink;ring(plus)
		return value,minus,plus
	end
	-- (passe 3) the music and the street, apart (NinjaMusicVolume, NinjaAmbienceVolume)
	self.volumeText,self.volumeMinus,self.volumePlus=stepper(92,"SOUND","volume")
	self.musicText,self.musicMinus,self.musicPlus=stepper(152,"MUSIC","music")
	self.ambText,self.ambMinus,self.ambPlus=stepper(212,"STREET","ambience")
	self.sensText,self.sensMinus,self.sensPlus=stepper(272,"CAMERA","sensitivity")
	-- (23/12) the controls: their page, for the device in hand
	z(kit.text(card,"CONTROLS",UDim2.fromOffset(28,332),UDim2.fromOffset(330,56),28,M.ink,kit.TITLE_FONT))
	self.controls=z(kit.button(card,"SEE THE CONTROLS",UDim2.fromOffset(370,332),UDim2.fromOffset(268,56),function()
		self:hide();if self.onControls then self.onControls() end
	end,M.paper),1)
	self.controls.TextSize=24;self.controls.TextColor3=M.ink;ring(self.controls)
	-- REPORT A PROBLEM (the test place)
	self.reportButton=z(kit.button(card,"REPORT A PROBLEM",UDim2.new(0,28,1,-76),UDim2.fromOffset(320,56),function() self:openReport() end,M.red),1)
	self.reportButton.TextColor3=M.cream;self.reportButton.TextSize=24
	self.thanks=z(kit.text(card,"",UDim2.new(0,364,1,-70),UDim2.fromOffset(460,44),18,M.red,STRONG))
	-- the report's box
	local box=z(kit.frame(card,UDim2.fromScale(.5,.5),UDim2.fromOffset(700,300),M.paper,0),4)
	box.AnchorPoint=Vector2.new(.5,.5);box.Visible=false;ring(box,4)
	self.reportBox=box
	z(kit.text(box,"WHAT HAPPENED?",UDim2.fromOffset(24,14),UDim2.fromOffset(600,48),42,M.ink,kit.TITLE_FONT),5)
	z(kit.text(box,"One line. We'll know where you were.",UDim2.fromOffset(24,62),UDim2.fromOffset(640,22),16,M.mid or M.ink,kit.BODY_FONT),5)
	local field=kit.create("TextBox",box,{Position=UDim2.fromOffset(24,94),Size=UDim2.fromOffset(652,110),BackgroundColor3=M.cream,
		Text="",PlaceholderText="E.G. I FELL THROUGH THE ROOF NEAR ICHIRAKU",PlaceholderColor3=M.brown or M.ink,TextColor3=M.ink,TextSize=20,
		Font=STRONG,ClearTextOnFocus=false,TextWrapped=true,MultiLine=true,TextXAlignment=Enum.TextXAlignment.Left,TextYAlignment=Enum.TextYAlignment.Top,ZIndex=86})
	kit.create("UIPadding",field,{PaddingLeft=UDim.new(0,10),PaddingTop=UDim.new(0,8)})
	ring(field,2)
	self.field=field
	local cancel=z(kit.button(box,"CANCEL",UDim2.fromOffset(24,222),UDim2.fromOffset(220,56),function() box.Visible=false end,M.paper),6)
	cancel.TextColor3=M.ink;cancel.TextSize=24;ring(cancel)
	self.sendButton=z(kit.button(box,"SEND",UDim2.fromOffset(456,222),UDim2.fromOffset(220,56),function() self:sendReport() end,M.red),6)
	self.sendButton.TextColor3=M.cream;self.sendButton.TextSize=28
	pcall(function()
		game:GetService("UserInputService").InputBegan:Connect(function(input,processed)
			if not self.root.Visible then return end
			if input.KeyCode==Enum.KeyCode.ButtonB or (input.KeyCode==Enum.KeyCode.Escape and not processed) then self:hide() end
		end)
	end)
	fit();self:draw()
	return self
end

function S:shown() return self.root.Visible end
function S:show(where) self.where=where;self.root.Visible=true;self.reportBox.Visible=false;self.thanks.Text="";self:draw() end
function S:hide() self.root.Visible=false;if self.onHide then self.onHide() end end
function S:draw()
	self.volumeText.Text=S.percent(self.volume)
	self.musicText.Text=S.percent(self.music)
	self.ambText.Text=S.percent(self.ambience)
	self.sensText.Text=string.format("×%.1f",self.sensitivity)
	self.reportButton.Visible=S.testPlace() or self.forceReport==true
	self.fit()
end
function S:set(kind,dir)
	self[kind]=S.step(self[kind],kind,dir)
	pcall(function()
		local player=game:GetService("Players").LocalPlayer
		if kind=="music" then player:SetAttribute("NinjaMusicVolume",self.music)
		elseif kind=="ambience" then player:SetAttribute("NinjaAmbienceVolume",self.ambience)
		elseif kind=="volume" then
			player:SetAttribute("NinjaVolume",self.volume)
			for _,g in game:GetService("SoundService"):GetDescendants() do
				if g:IsA("SoundGroup") then g.Volume=self.volume end
			end
		else
			player:SetAttribute("NinjaCameraSensitivity",self.sensitivity)
			UserSettings():GetService("UserGameSettings").MouseSensitivity=self.sensitivity
		end
	end)
	self:draw()
end
function S:openReport() self.field.Text="";self.reportBox.Visible=true end
function S:sendReport()
	local r=S.report(self.field.Text,self.where)
	if not r then return false end
	self.send("Report",r)
	self.reportBox.Visible=false
	self.thanks.Text="GOT IT. THANKS!"
	return true
end

return S
