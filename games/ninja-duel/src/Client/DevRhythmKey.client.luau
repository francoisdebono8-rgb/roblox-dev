-- (24/12) Studio only: the screen's half of Shared/DevRhythm. K, and a line at the bottom
-- left that says which rhythm THE AVENGER plays (his kit only, never in the filming place).
if not game:GetService("RunService"):IsStudio() then return end
local RS=game:GetService("ReplicatedStorage")
local Shared=RS:WaitForChild("NinjaDuel")
local Rhythm=require(Shared:WaitForChild("DevRhythm"))
local Fighters=require(Shared:WaitForChild("Fighters"))
local remote=RS:WaitForChild("NinjaDevRhythm",30)
local profile=Shared:FindFirstChild("BuildProfile")
if not remote or (profile and profile.Value=="capture") then return end
local me=game:GetService("Players").LocalPlayer
local gui=Instance.new("ScreenGui");gui.Name="NinjaDevRhythm";gui.ResetOnSpawn=false;gui.DisplayOrder=95;gui.IgnoreGuiInset=true
local line=Instance.new("TextLabel");line.AnchorPoint=Vector2.new(0,1);line.Position=UDim2.new(0,16,1,-52);line.Size=UDim2.fromOffset(196,24)
line.BackgroundColor3=Color3.fromRGB(20,16,17);line.BackgroundTransparency=.35;line.TextColor3=Color3.fromRGB(242,237,228)
line.Font=Enum.Font.GothamBold;line.TextSize=13;line.Parent=gui
local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,6);corner.Parent=line
gui.Parent=me:WaitForChild("PlayerGui")
local function show()
	gui.Enabled=me:GetAttribute("NinjaKit")=="Lion"
	line.Text=Rhythm.KEY..(if RS:GetAttribute(Rhythm.ATTRIBUTE) then " : rythme d'avant" else " : nouveau rythme")
end
RS:GetAttributeChangedSignal(Rhythm.ATTRIBUTE):Connect(function()
	Rhythm.set(Fighters,RS:GetAttribute(Rhythm.ATTRIBUTE)==true)
	-- (25/12) and the screen as it answered the blows before: all alike
	pcall(function() require(script.Parent.Presentation).flat=RS:GetAttribute(Rhythm.ATTRIBUTE)==true end)
	show()
end)
me:GetAttributeChangedSignal("NinjaKit"):Connect(show)
show()
game:GetService("UserInputService").InputBegan:Connect(function(input,typed)
	if not typed and input.KeyCode==Enum.KeyCode[Rhythm.KEY] and me:GetAttribute("NinjaKit")=="Lion" then remote:FireServer() end
end)
