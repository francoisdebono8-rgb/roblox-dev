-- (DEV 31/12, François: « je veux pas de mix entre l'ancien style de menu et le nouveau ») What the street writes while the DESIGN's
-- screens are on: a name over a head, a clock, what is hung on a post. The reading letters (Client/Ink), ivory on a line of night, in
-- sentences and never in capitals. Off, `on()` is false and each keeps what it had.
--   Street.on()   Street.say("RING 4 / 10  •  GOLD") -> "Ring 4 / 10, gold"
--   Street.word(label,{z,"strong"|"half",color,edge})   `edge`: the night round it (px; false: none)
--   Street.night(frame,over)    a brush of night behind what a frame holds, in place of its box
--   Street.linen(frame)         -> lay(w,h): a piece of linen in place of its card
--   Street.tag(gui)             the server's own tag over a rogue, a thief, the bandit (Server/Thugs.label): once
-- Presentation only.
local S={}
function S.on():boolean
	local ok,on=pcall(function() return require(script.Parent.PageKit).enabled() end)
	return ok and on==true
end
function S.say(text:string?):string
	-- (one thing after another: a comma, none after what is cried)
	local t=string.gsub(string.gsub(text or "","%s*•%s*",", "),"([!%?]),","%1")
	t=require(script.Parent.FightHud).plain(t)
	return (string.gsub(t,"%f[%a][Xx]p%f[%A]","XP"))
end
function S.word(t,o:any)
	local I=require(script.Parent.Ink)
	t.FontFace=I.FONT[o[2] or "half"];t.TextColor3=o[3] or I.C.ivory
	if o[1] then t.TextSize=o[1] end
	t:SetAttribute("OwnColors",true) -- (Client/InkSkin leaves it as it is)
	local line=t:FindFirstChildOfClass("UIStroke")
	if o[4]==false then if line then line.Enabled=false end return t end
	if not line then line=Instance.new("UIStroke");line.ApplyStrokeMode=Enum.ApplyStrokeMode.Contextual;line.Parent=t end
	line.Color=I.C.night;line.Thickness=o[4] or 2;line.LineJoinMode=Enum.LineJoinMode.Round
	return t
end
function S.tag(gui)
	if not gui or gui:GetAttribute("Inked") or not S.on() then return end
	gui:SetAttribute("Inked",true)
	local C=require(script.Parent.Ink).C
	local n=0
	for _,t in gui:GetChildren() do
		if t:IsA("TextLabel") then
			n+=1
			local name=n==1
			S.word(t,if n==1 then {19,"strong",C.ivory} else {15,"half",C.haze})
			-- (the server writes it again when it changes: « WANTED »)
			local function say() local q=if name then require(script.Parent.PageMenu).words(t.Text) else S.say(t.Text);if q~=t.Text then t.Text=q end end
			say();t:GetPropertyChangedSignal("Text"):Connect(say)
		end
	end
end
local function bare(frame)
	frame.BackgroundTransparency=1;frame:SetAttribute("OwnColors",true)
	for _,d in frame:GetChildren() do if d:IsA("UIStroke") then d.Enabled=false end end
end
function S.night(frame,over:number?)
	local I=require(script.Parent.Ink)
	bare(frame)
	local m=over or 40
	return I.draw(frame,"stroke",I.C.night,{Name="Night",ImageTransparency=.06,Position=UDim2.fromOffset(-m,-m*.2),Size=UDim2.new(1,m*2,1,m*.4),ZIndex=frame.ZIndex})
end
function S.linen(frame):(number,number)->()
	local I=require(script.Parent.Ink)
	bare(frame)
	local Pan=require(script.Parent.InkPan)
	local shade,pan=Pan.new(frame,Color3.fromHex("#0B0F1E"),frame.ZIndex),Pan.new(frame,I.C.linen,frame.ZIndex)
	return function(w,h) shade:lay(4,6,w,h);pan:lay(0,0,w,h) end
end
return S
