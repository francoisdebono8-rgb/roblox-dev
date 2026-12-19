-- (19/12, CM, pilot « WATCH THE WALL », docs/reports/cm-pilote-ruelle-2026-12-18)
-- Client command bar, Studio Play, common place. The pilot's camera: one
-- continuous take of the sceneFilm in BackAlley, eight shots on the scene's
-- clock (workspace NDCamT0, set by NDCM_PILOT_WALL_TAKE). Native vertical
-- capture: device simulator hd_1080 540 x 960, then Roblox_Studio video_capture.
-- Scene 0 sits about 1.08 s into the capture (after the sync flash).
-- Rules kept: the acting body is never filmed from behind; the bubbles fit the
-- 9:16 band (a 7-stud bubble needs about 11 studs at fov 64); the local
-- character is kept opaque (LocalTransparencyModifier) or it fades near the lens.
local RS=game:GetService("RunService")
pcall(function() RS:UnbindFromRenderStep("NDPilotCam") end)
local P=game.Players.LocalPlayer
local cam=workspace.CurrentCamera
local C=Vector3.new(302,0,-2404) -- BackAlley's centre; the alley runs along x, the façades at z ±9.5
local function bodies()
	local ch=P.Character; local nd=workspace:FindFirstChild("NinjaDuels"); local bot
	if nd then for _,d in nd:GetChildren() do local a=d:FindFirstChild("AIFighter") if a then bot=a end end end
	return ch, bot
end
local function ease(k) k=math.clamp(k,0,1) return k*k*(3-2*k) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local W=function(x,y,z) return C+Vector3.new(x,y,z) end
local smooth, lastShot, lastT0
_G.NDPilotLog={}
-- {from, to, name, fn(t, A, B, Ah, Bh) -> eye, look, fov, lerp rate (0 = locked)}
local shots={
	{0.0,0.95,"S1_wall",function(t,A,B,Ah,Bh) -- the avatar, 3/4 front, the wall behind him
		local f=flat(A.CFrame.LookVector).Unit; local r=flat(A.CFrame.RightVector).Unit
		local k=ease(t/0.95)
		return Ah+f*(7.2-0.8*k)+r*2.6+Vector3.new(0,-1.6,0), Ah+Vector3.new(0,-0.4,0)-f*1.0, 58, 0 end},
	{0.95,1.85,"S2_say",function(t,A,B,Ah,Bh) -- Naruto and his whole bubble
		local k=ease((t-0.95)/0.9)
		return W(5.4,3.6,-5.6+0.6*k), Bh+Vector3.new(0,1.3,0), 64, 0 end},
	{1.85,2.15,"S2b_rasengan",function(t,A,B,Ah,Bh) -- the sphere, close
		local f=flat(B.CFrame.LookVector).Unit; local r=flat(B.CFrame.RightVector).Unit
		return Bh+f*5.2+r*1.6+Vector3.new(0,-0.9,0), Bh+Vector3.new(0,-1.0,0), 50, 0 end},
	{2.15,2.97,"S3p_dodge",function() -- (19/12, François: « on voit pas que j'esquive ») locked, side on:
		-- Naruto and his sphere on the left, the avatar before the wall on the right; at 2.70 the
		-- AfterImage takes him behind Naruto in a gold flash and the sphere hits the empty place.
		-- Locked: the gold flash tints the frame, a moving lens there reads as a jump.
		return W(18,4.0,4), W(-0.4,3.4,-2.6), 68, 0 end},
	{2.97,4.25,"S3b_wall",function(t,A,B,Ah,Bh) -- cut in the impact: the wall breaks, he turns
		return W(9.5,4.6,1.5), (B.Position:Lerp(W(0,3.2,-8),0.35))+Vector3.new(0,0.6,0), 60, 9 end},
	{4.25,4.8,"S4_ready",function(t,A,B,Ah,Bh) -- the avatar's face
		local f=flat(A.CFrame.LookVector).Unit; local r=flat(A.CFrame.RightVector).Unit
		return Ah+f*5.2+r*2.0+Vector3.new(0,-0.6,0), Ah+Vector3.new(0,-0.6,0), 48, 0 end},
	{4.8,6.05,"S5_kick",function(t,A,B,Ah,Bh) -- the flying kick into the same wall, side on
		local focus=A.Position:Lerp(B.Position,0.5)
		local z=math.clamp(focus.Z-C.Z,-8,6)
		return W(10.5,4.4,z+3.5), W(0,3.4,z-2.2), 58, 7 end},
	{6.05,10.2,"S6_line",function(t,A,B,Ah,Bh) -- low 3/4 front, a slow arc, his whole bubble
		-- (the dust fills this lens until about scene 7.0: the edit cuts it)
		local k=ease((t-6.9)/3.0)
		local th=math.rad(34-12*k); local R=10.9
		local base=Vector3.new(A.Position.X,0,A.Position.Z)
		local e=base+Vector3.new(math.sin(th)*R,3.0+0.3*k,-math.cos(th)*R)
		return e, Vector3.new(A.Position.X,Ah.Y+1.2,A.Position.Z), 64, 6 end},
}
local function shotAt(t) for _,s in shots do if t>=s[1] and t<s[2] then return s end end end
local function opaque(m) if not m then return end for _,d in m:GetDescendants() do if d:IsA("BasePart") or d:IsA("Decal") then d.LocalTransparencyModifier=0 end end end
RS:BindToRenderStep("NDPilotCam",Enum.RenderPriority.Last.Value+10,function(dt)
	local t0=workspace:GetAttribute("NDCamT0"); if not t0 then return end
	if t0~=lastT0 then lastT0=t0; smooth=nil; lastShot=nil; _G.NDPilotLog={} end
	local t=workspace:GetServerTimeNow()-t0
	if t>10.2 then return end
	local ch,bot=bodies()
	opaque(ch)
	if not (ch and bot and ch:FindFirstChild("HumanoidRootPart") and bot:FindFirstChild("HumanoidRootPart")) then return end
	local A=ch.HumanoidRootPart; local B=bot.HumanoidRootPart
	if #_G.NDPilotLog==0 or t-_G.NDPilotLog[#_G.NDPilotLog].t>0.15 then
		table.insert(_G.NDPilotLog,{t=t,A=A.Position-C,B=B.Position-C,LA=A.CFrame.LookVector,LB=B.CFrame.LookVector})
	end
	local s=shotAt(math.max(t,0)); if not s then return end
	local Ah=(ch:FindFirstChild("Head") or A).Position; local Bh=(bot:FindFirstChild("Head") or B).Position
	local eye,look,fov,rate=s[4](math.max(t,0),A,B,Ah,Bh)
	local target=CFrame.lookAt(eye,look)
	if lastShot~=s[3] or not smooth or rate==0 then smooth=target else smooth=smooth:Lerp(target,math.clamp(dt*rate,0,1)) end
	lastShot=s[3]
	cam.CameraType=Enum.CameraType.Scriptable; cam.CFrame=smooth; cam.Focus=CFrame.new(eye); cam.FieldOfView=fov
end)
return "pilot wall cam armed"
