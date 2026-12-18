-- CM capture helper (18/12, episode 1 « Lee vs Gaara »). LOCAL STUDIO CLIENT ONLY, never ship in game.
-- Run in the CLIENT command bar (or execute_luau Client) during a Play of the common place, BEFORE
-- the server take (NDCM_SCENEFILM_TAKE.server.luau). The server sets workspace.NDCamT0 =
-- sceneFilm startedAt + startsIn; every shot below is timed on that clock (seconds of the scene).
-- Preset LeeWeights only (shot times from the DEV's sceneFilm events: WeightsDrop 6.4, ChakraDash 8.2,
-- AfterImage 10.3, Lotus cast 12.0, Slam 13.0, K.O. 13.2, landing about 14.6-14.8).
-- To stop: shared.NDCM_SCENECAM_STOP()
--
-- Shots (camera from the south of the hall, the statue behind the fighters):
--   5.4-7.6   weights : avatar full body, low, 3/4 front, 8 % push-in
--   7.6-11.2  pair    : both fighters, the band fits their gap
--   11.2-13.55 lotus  : fits both bodies in height and width, quick follow (the rise is ~15 studs in 0.3 s)
--   13.55-17.2 end    : ONE shot from the avatar's front taken at the slam, the first direction with a
--                       clear line of sight (parts under 0.6 transparency block), crash, landing, then a
--                       10 % push-in. No cut after the landing: the edit holds the moving image.
-- Measured on 8 takes (18/12): the bodies end anywhere from x -30 to +10 and z -2492 to -2508, so the
-- end shot is chosen during the take. A take whose foe ends off the floor (stuck on the statue) is redone.
-- Also hides the PlayerGui during the take and the damage numbers (BillboardGuis that start with a digit).
local RS=game:GetService("RunService")
local P=game:GetService("Players").LocalPlayer
assert(P,"Open the CLIENT command bar, not the server one")
if shared.NDCM_SCENECAM_STOP then shared.NDCM_SCENECAM_STOP() end
local cam=workspace.CurrentCamera
local SOUTH=Vector3.new(0,0,1)
local function ease(k) k=math.clamp(k,0,1) return k*k*(3-2*k) end
local function flat(v) return Vector3.new(v.X,0,v.Z) end
local function unit(v,fb) if v.Magnitude<1e-3 then return fb end return v.Unit end
local function bandHalf(fov) return math.atan(math.tan(math.rad(fov/2))*9/16) end -- half width of the 9:16 band
local function rot(v,deg) local a=math.rad(deg) local c,s=math.cos(a),math.sin(a) return Vector3.new(v.X*c-v.Z*s,0,v.X*s+v.Z*c) end
local smooth, landT, endDir, lastT0, shot
local log={}
shared.NDCM_SCENECAM_LOG=log
local function bodyCenter(m)
	local ok,cf,size=pcall(function() return m:GetBoundingBox() end)
	if ok and size.Magnitude<30 then return cf.Position end
	return m.HumanoidRootPart.Position
end
local function clear(from,to,ignore)
	local ig=table.clone(ignore)
	for _=1,8 do
		local rp=RaycastParams.new(); rp.FilterType=Enum.RaycastFilterType.Exclude; rp.FilterDescendantsInstances=ig
		local hit=workspace:Raycast(from,to-from,rp)
		if not hit then return true end
		if hit.Instance.Transparency<0.6 then return false end
		table.insert(ig,hit.Instance)
	end
	return false
end
local function pickDir(base,angles,lk,d,pitch,ignore)
	for _,a in angles do
		local f=rot(base,a)
		if clear(lk,lk+(f*math.cos(pitch)+Vector3.yAxis*math.sin(pitch))*(d+1),ignore) then return f,a end
	end
	return base,nil
end
local function shotFor(t,A,B,G,look,ignore)
	if t>=5.4 and t<7.6 then
		local fov=46; local dir=(unit(flat(B-A),Vector3.xAxis)*0.55+SOUTH*0.85).Unit
		local d=(8.2/0.62)/(2*math.tan(math.rad(fov/2)))*(1-0.08*ease((t-5.4)/2.2))
		return "weights",Vector3.new(A.X,1.4,A.Z)+dir*d,Vector3.new(A.X,3.0,A.Z),fov,5
	elseif t>=7.6 and t<11.2 then
		local fov=52; local mid=(A+B)/2; local s=flat(B-A).Magnitude
		local d=math.max(14,(s/2+3.5)/math.tan(bandHalf(fov)))
		local dir=(SOUTH+unit(flat(B-A),Vector3.xAxis)*0.25).Unit
		return "pair",Vector3.new(mid.X,3.4,mid.Z)+dir*d,Vector3.new(mid.X,3.4,mid.Z),fov,5
	elseif t>=11.2 and t<13.55 then
		local fov=58; local mid=(A+G)/2; local s=flat(G-A).Magnitude
		local top=math.max(A.Y,G.Y)+6; local bottom=math.min(A.Y,G.Y)-4.5
		local d=math.max(17,((top-bottom)/2)/math.tan(math.rad(fov/2)),(s/2+5)/math.tan(bandHalf(fov)))
		local cy=(top+bottom)/2
		return "lotus",Vector3.new(mid.X,cy-1,mid.Z)+SOUTH*d,Vector3.new(mid.X,cy,mid.Z),fov,12
	elseif t>=13.55 and t<17.2 then
		if not landT and t>13.9 and A.Y<3.6 then landT=t end
		local fov=54; local pitch=math.rad(15)
		local mid=(A+G)/2; local s=flat(G-A).Magnitude
		local top=math.max(A.Y,G.Y)+4; local bottom=math.min(A.Y,G.Y)-3
		local d=math.max(16,((top-bottom)/2)/math.tan(math.rad(fov/2)),(s/2+4.5)/math.tan(bandHalf(fov)))
		if landT then d=d*(1-0.10*ease((t-landT)/2.4)) end
		local lk=Vector3.new(mid.X,(top+bottom)/2,mid.Z)
		if not endDir then
			local a; endDir,a=pickDir(unit(flat(look),SOUTH),{0,25,-25,50,-50,75,-75},lk,22,pitch,ignore)
			log.endAngle=a
		end
		return "end",lk+(endDir*math.cos(pitch)+Vector3.yAxis*math.sin(pitch))*d,lk,fov,7
	end
end
local hiddenGui, dmg = {}, nil
local function hideGui(on)
	local gui=P:FindFirstChildOfClass("PlayerGui"); if not gui then return end
	if on then
		for _,g in gui:GetChildren() do if g:IsA("ScreenGui") and g.Enabled then hiddenGui[g]=true; g.Enabled=false end end
	else
		for g in hiddenGui do if g.Parent then g.Enabled=true end end
		table.clear(hiddenGui)
	end
end
dmg=workspace.DescendantAdded:Connect(function(d)
	if d:IsA("TextLabel") then
		task.defer(function()
			local bb=d:FindFirstAncestorOfClass("BillboardGui")
			if bb and string.match(d.Text or "","^%s*[%-%+]?%d") then bb.Enabled=false end
		end)
	end
end)
local conn=RS.RenderStepped:Connect(function(dt)
	local t0=workspace:GetAttribute("NDCamT0"); if not t0 then return end
	if t0~=lastT0 then lastT0=t0; landT=nil; endDir=nil; shot=nil; table.clear(log) end
	local t=workspace:GetServerTimeNow()-t0
	local inTake=t>-1.5 and t<18
	if inTake and not next(hiddenGui) then hideGui(true) elseif not inTake and next(hiddenGui) then hideGui(false) end
	if t>17.3 then if cam.CameraType==Enum.CameraType.Scriptable then cam.CameraType=Enum.CameraType.Custom end return end
	if t<5.4 then return end
	local ch=P.Character; local nd=workspace:FindFirstChild("NinjaDuels"); local bot
	if nd then for _,d in nd:GetChildren() do local a=d:FindFirstChild("AIFighter") if a then bot=a end end end
	if not (ch and ch:FindFirstChild("HumanoidRootPart") and bot and bot:FindFirstChild("HumanoidRootPart")) then return end
	local hrp=ch.HumanoidRootPart
	local A=hrp.Position; local B=bot.HumanoidRootPart.Position; local G=bodyCenter(bot)
	local name,pos,lk,fov,rate=shotFor(t,A,B,G,hrp.CFrame.LookVector,{ch,bot,cam})
	if t>11 and (#log==0 or t-log[#log].t>0.2) then table.insert(log,{t=t,A=A,G=G,shot=name}) end
	if not name then return end
	local target=CFrame.lookAt(pos,lk)
	if shot~=name or not smooth then smooth=target else smooth=smooth:Lerp(target,math.clamp(dt*rate,0,1)) end
	shot=name
	cam.CameraType=Enum.CameraType.Scriptable; cam.CFrame=smooth; cam.FieldOfView=fov
end)
shared.NDCM_SCENECAM_STOP=function()
	conn:Disconnect(); dmg:Disconnect(); hideGui(false)
	cam.CameraType=Enum.CameraType.Custom
	shared.NDCM_SCENECAM_STOP=nil
end
print("[NDCM] scene camera LeeWeights armed: run NDCM_SCENEFILM_TAKE on the server")
