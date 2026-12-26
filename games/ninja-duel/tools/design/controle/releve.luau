-- (DESIGN 26/12, V8) Every word the player sees now: its place, its size, its colour, its face. Run in a playtest's
-- client (eval_client_runtime, or the command bar in Play), the screen open; keep what it returns as releve.json and
-- take the capture at the same moment, then: python3 tools/design/controle/comparer.py <mock-up> --image … --releve …
-- Reads only: nothing is moved, nothing is made.
local Http=game:GetService("HttpService")
local gui=game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local view=workspace.CurrentCamera.ViewportSize
local inset=game:GetService("GuiService"):GetGuiInset()
local out={}
local function read(o,seen)
	for _,c in o:GetChildren() do
		if c:IsA("GuiObject") then
			if not c.Visible then continue end
			local a=if c:IsA("CanvasGroup") then seen*(1-c.GroupTransparency) else seen
			if (c:IsA("TextLabel") or c:IsA("TextButton") or c:IsA("TextBox")) and a*(1-c.TextTransparency)>.05 and string.match(c.ContentText,"%S") then
				local b=c.TextBounds
				local p,s=c.AbsolutePosition,c.AbsoluteSize
				local x=p.X+(if c.TextXAlignment==Enum.TextXAlignment.Center then (s.X-b.X)/2 elseif c.TextXAlignment==Enum.TextXAlignment.Right then s.X-b.X else 0)
				local y=p.Y+(if c.TextYAlignment==Enum.TextYAlignment.Center then (s.Y-b.Y)/2 elseif c.TextYAlignment==Enum.TextYAlignment.Bottom then s.Y-b.Y else 0)
				-- (AbsolutePosition counts from under Roblox's own bar, unless the screen ignores it)
				local scale=1
				local q=c;while q and q:IsA("GuiObject") do local k=q:FindFirstChildOfClass("UIScale");if k then scale*=k.Scale end;q=q.Parent end
				if x+b.X>0 and x<view.X and y+inset.Y+b.Y>0 and y+inset.Y<view.Y then
					local k=c.TextColor3
					table.insert(out,{mots=c.ContentText,x=x,y=y+inset.Y,l=b.X,h=b.Y,corps=if c.TextScaled then b.Y else c.TextSize*scale,couleur={k.R*255//1,k.G*255//1,k.B*255//1},police=c.FontFace.Family,ou=c:GetFullName()})
				end
			end
			read(c,a)
		elseif c:IsA("LayerCollector") then
			if c.Enabled and not c:IsA("SurfaceGui") and not c:IsA("BillboardGui") then read(c,seen) end
		elseif not c:IsA("UIBase") then read(c,seen) end
	end
end
read(gui,1)
return Http:JSONEncode({w=view.X,h=view.Y,mots=out})
