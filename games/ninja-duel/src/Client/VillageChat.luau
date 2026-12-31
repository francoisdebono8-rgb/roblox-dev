-- (DEV 31/12, François: the players' chat, yes in the village, off in a fight; the DESIGN: « en bas à gauche, jamais par-dessus une
-- page ») Roblox's own chat and its bubbles, in our night and our letters. Under a finger it keeps Roblox's own place, at the top: a
-- phone's keyboard comes from the foot of the screen, over what he would be writing.
--   Chat.follow(w)   w: {walking, panel, menu, intro, busy, clean, night, touch} (Client/HubClient.showHud, as it changes)
-- Who may write to whom, and what is written: Roblox's rules, nothing of it goes through the game. Presentation only.
local Shared=game:GetService("ReplicatedStorage").NinjaDuel
local Config=require(Shared.Config)
local V={}
V.NIGHT,V.IVORY,V.HAZE=Color3.fromHex("#141A30"),Color3.fromHex("#F4ECDA"),Color3.fromHex("#C9D3F0")

-- (pure) Whether it shows: he walks the village, and nothing else has the screen.
function V.shows(w:any):boolean
	return Config.VillageChat==true and w.walking==true and not (w.panel or w.menu or w.intro or w.busy or w.clean or w.night) and true or false
end
-- Its look, once; its place, each time he changes hands.
function V.dress(touch:boolean)
	local service=game:GetService("TextChatService")
	local window=service:FindFirstChildOfClass("ChatWindowConfiguration")
	local bar=service:FindFirstChildOfClass("ChatInputBarConfiguration")
	local function set(o,props) if o then for k,v in props do pcall(function() (o::any)[k]=v end) end end end
	if window then
		window.HorizontalAlignment=Enum.HorizontalAlignment.Left
		window.VerticalAlignment=if touch then Enum.VerticalAlignment.Top else Enum.VerticalAlignment.Bottom
	end
	if V.dressed then return end
	V.dressed=true
	local I=require(script.Parent.Ink)
	set(window,{BackgroundColor3=V.NIGHT,BackgroundTransparency=.34,FontFace=I.FONT.half,TextColor3=V.IVORY,TextStrokeColor3=V.NIGHT,TextStrokeTransparency=.4,HeightScale=.8,WidthScale=1,TextSize=15})
	set(bar,{BackgroundColor3=V.NIGHT,BackgroundTransparency=.2,FontFace=I.FONT.half,TextColor3=V.IVORY,PlaceholderColor3=V.HAZE,TextStrokeTransparency=1,TextSize=15,KeyboardKeyCode=Enum.KeyCode.Slash,AutocompleteEnabled=true})
	set(service:FindFirstChildOfClass("BubbleChatConfiguration"),{BackgroundColor3=V.IVORY,TextColor3=V.NIGHT,FontFace=I.FONT.half,
		-- (said whole: the place is written by build.py, which only names them)
		TextSize=16,BubbleDuration=12,MaxBubbles=3,MaxDistance=90,MinimizeDistance=45,BubblesSpacing=6,TailVisible=true})
end
function V.show(on:boolean)
	if V.on==on then return end
	V.on=on
	pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Chat,on) end)
	pcall(function() local b=game:GetService("TextChatService"):FindFirstChildOfClass("BubbleChatConfiguration");if b then b.Enabled=on end end)
end
function V.follow(w:any)
	local on=V.shows(w)
	if on and V.touch~=w.touch then V.touch=w.touch;pcall(V.dress,w.touch==true) end
	V.show(on)
end
return V
