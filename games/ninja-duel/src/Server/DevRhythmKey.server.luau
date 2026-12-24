-- (24/12) Studio only: the server's half of Shared/DevRhythm (K).
if not game:GetService("RunService"):IsStudio() then return end
local RS=game:GetService("ReplicatedStorage")
local Shared=RS:WaitForChild("NinjaDuel")
local Rhythm=require(Shared:WaitForChild("DevRhythm"))
local Fighters=require(Shared:WaitForChild("Fighters"))
local remote=Instance.new("RemoteEvent");remote.Name="NinjaDevRhythm";remote.Parent=RS
RS:SetAttribute(Rhythm.ATTRIBUTE,false)
remote.OnServerEvent:Connect(function()
	local before=not RS:GetAttribute(Rhythm.ATTRIBUTE)
	Rhythm.set(Fighters,before)
	RS:SetAttribute(Rhythm.ATTRIBUTE,before)
end)
