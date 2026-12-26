-- The eye (client, in Play, never in the game): what a body does in the real engine, image by image, without a video. Every
-- drawn image of the two fighters is kept (joints and roots, nothing else: 60 a second), with the impacts as they are drawn;
-- then any of those images are stood side by side in the arena, wearing what they wear (layered clothing too, which
-- probes/film_show.luau does not dress), and a single screenshot shows the whole gesture. Pack: tools/studio/eye/pack.luau.
--   local E=require(game.ReplicatedStorage.NDEye.EyeC)
--   local r=E.record(2.6,function() E.string(7) end)        -- real clicks, while everything is kept
--   E.show(r,E.impacts(r));E.side()                           -- one pair per impact, seen from the side
--   E.show(r,E.each(r,.1,0,1.2));E.side()                     -- one pair every tenth of a second
--   E.back()                                                  -- his own lens and his screens again
local E={}
local RunS=game:GetService("RunService");local LP=game:GetService("Players").LocalPlayer;local UIS=game:GetService("UserInputService")
local vi=UIS:CreateVirtualInput()
local MB1,MB2=Enum.UserInputType.MouseButton1,Enum.UserInputType.MouseButton2
E.at=Vector2.new(1400,500)
function E.press(button,down) vi:SendMouseButton(E.at,button or MB1,down) end
function E.click(hold,button) E.press(button,true);task.wait(hold or .05);E.press(button,false) end
function E.heavy(hold) E.click(hold,MB2) end
function E.key(code,hold) local k=if type(code)=="string" then Enum.KeyCode[code] else code;vi:SendKey(true,k);task.wait(hold or .05);vi:SendKey(false,k) end
function E.hold(code,down) vi:SendKey(down,if type(code)=="string" then Enum.KeyCode[code] else code) end
function E.string(n,gap) for _=1,n or 7 do E.click(.04);task.wait(gap or .2) end end
function E.bodies() local me=LP.Character;local d=me and me.Parent;return me,d and d:FindFirstChild("AIFighter") end
-- the impacts, as they are drawn (Client/VelmoraHitFeedback)
E.log={}
local cl=LP:WaitForChild("PlayerScripts"):WaitForChild("NinjaDuelClient")
local F=require(cl.VelmoraHitFeedback)
local plain=F.impact
F.impact=function(style,pos,opt,...)
	local o=type(opt)=="table" and opt or {}
	table.insert(E.log,{t=os.clock(),style=style,name=o.name,step=o.step,guess=o.predicted==true,at=pos,victim=o.victim})
	return plain(style,pos,opt,...)
end
local function motors(m) local t={};for _,d in m:GetDescendants() do if d:IsA("Motor6D") then table.insert(t,d) end end;return t end
local function read(list) local o=table.create(#list);for i,m in list do o[i]=m.Transform end;return o end
function E.record(seconds,act)
	local me,foe=E.bodies()
	local r={me=me,foe=foe,ma=motors(me),mb=foe and motors(foe) or {},rows={},log={},t0=os.clock()}
	local from=#E.log
	RunS:BindToRenderStep("EyeRecord",Enum.RenderPriority.Last.Value+5,function()
		local ra,rb=me:FindFirstChild("HumanoidRootPart"),foe and foe:FindFirstChild("HumanoidRootPart")
		if ra then table.insert(r.rows,{t=os.clock()-r.t0,ra=ra.CFrame,rb=rb and rb.CFrame,a=read(r.ma),b=read(r.mb)}) end
	end)
	if act then task.spawn(act) end
	task.wait(seconds)
	RunS:UnbindFromRenderStep("EyeRecord")
	for i=from+1,#E.log do local l=table.clone(E.log[i]);l.t-=r.t0;table.insert(r.log,l) end
	r.fps=#r.rows/seconds
	return r
end
local MUTE={shuriken=true,flow=true,tenketsu=true,whiff=true,travel=true,chase=true,cast=true}
function E.row(r,t) local best,gap=nil,math.huge;for i,x in r.rows do local d=math.abs(x.t-t);if d<gap then best,gap=i,d end end;return best end
-- one image per impact (the first of those that fall together)
function E.impacts(r,all)
	local out,last={},-1
	for _,l in r.log do if (all or not MUTE[l.style]) and l.t-last>.12 then table.insert(out,E.row(r,l.t));last=l.t end end
	return out
end
function E.each(r,step,from,to) local out={};local t=from or 0;while t<=(to or r.rows[#r.rows].t) do table.insert(out,E.row(r,t));t+=step end;return out end
function E.said(r) local o={};for _,l in r.log do table.insert(o,string.format("%.3f %s%s %s %s",l.t,l.guess and "(guessed) " or "",l.style,tostring(l.name),tostring(l.step))) end;return o end
local GONE={"Animator","BaseScript","Sound","BillboardGui","BodyMover","AlignPosition","AlignOrientation","LinearVelocity","VectorForce","AngularVelocity","ParticleEmitter","Trail","Beam","Highlight","PointLight"}
local function stand(model,root,pose,folder)
	local was=model.Archivable;model.Archivable=true;local c=model:Clone();model.Archivable=was
	local mine=motors(c)
	for _,d in c:GetDescendants() do
		local gone=false;for _,k in GONE do if d:IsA(k) then gone=true;break end end
		if gone then d:Destroy() elseif d:IsA("BasePart") then d.CanCollide=false;d.CanQuery=false;d.CanTouch=false;d.Anchored=false end
	end
	local h=c:FindFirstChildOfClass("Humanoid");if h then h.EvaluateStateMachine=false;h.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.None;h.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOff end
	local hrp=c:FindFirstChild("HumanoidRootPart");hrp.Anchored=true;hrp.CFrame=root
	c.Parent=folder
	for i,m in mine do if pose[i] then m.Transform=pose[i] end end
	return c
end
E.spot=Vector3.new(60,0,0)
-- opts: gap (studs between two pairs), only ("a": him, "b": the other), keep (their real way kept, not re-centred)
function E.show(r,picks,opts)
	opts=opts or {};E.clear()
	local folder=Instance.new("Folder");folder.Name="EyeShots";folder.Parent=workspace;E.folder=folder
	local gap=opts.gap or 8;local n=#picks;E.span=n*gap;E.placed={}
	for k,i in picks do
		local x=r.rows[i]
		local mid=if opts.only=="a" or not x.rb then x.ra.Position elseif opts.only=="b" then x.rb.Position else (x.ra.Position+x.rb.Position)/2
		if opts.keep then local y=r.rows[picks[1]];mid=if y.rb then (y.ra.Position+y.rb.Position)/2 else y.ra.Position end
		local to=E.spot+Vector3.new(0,0,-((k-1)-(n-1)/2)*gap)-Vector3.new(mid.X,0,mid.Z)
		if opts.only~="b" then stand(r.me,x.ra+to,x.a,folder) end
		if opts.only~="a" and r.foe and x.rb then stand(r.foe,x.rb+to,x.b,folder) end
		E.placed[k]={to=to,t=x.t}
	end
	return n
end
function E.clear() if E.folder then E.folder:Destroy();E.folder=nil end end
-- seen from the side: he strikes from left to right
function E.lens(cf,fov)
	RunS:BindToRenderStep("EyeLens",Enum.RenderPriority.Last.Value+6,function() local c=workspace.CurrentCamera;c.CFrame=cf;c.FieldOfView=fov or 40 end)
	if not E.hid then E.hid={};for _,g in LP.PlayerGui:GetChildren() do if g:IsA("ScreenGui") and g.Enabled then g.Enabled=false;table.insert(E.hid,g) end end end
end
function E.side(up,far,height)
	local span=math.max(E.span or 16,12)
	local dist=far or span*.62+4
	E.lens(CFrame.lookAt(E.spot+Vector3.new(dist,height or 5,0),E.spot+Vector3.new(0,up or 3.1,0)),40)
end
function E.back()
	RunS:UnbindFromRenderStep("EyeLens");E.clear()
	for _,g in E.hid or {} do g.Enabled=true end;E.hid=nil
end
-- a red ball where the game put the spark of each impact shown (after E.show(r,E.impacts(r)))
function E.sparks(r)
	local k,last=0,-1
	for _,l in r.log do
		if not MUTE[l.style] and l.t-last>.12 then
			k+=1;last=l.t
			local spot=E.placed and E.placed[k]
			if spot and typeof(l.at)=="Vector3" then
				local b=Instance.new("Part");b.Shape=Enum.PartType.Ball;b.Size=Vector3.one*.45;b.Color=Color3.fromRGB(255,60,40);b.Material=Enum.Material.Neon
				b.Anchored=true;b.CanCollide=false;b.CanQuery=false;b.CastShadow=false;b.Position=l.at+spot.to;b.Parent=E.folder
			end
		end
	end
end
function E.fps(s) local n,worst,last=0,0,os.clock();local t0=last;while os.clock()-t0<(s or 2) do RunS.PreRender:Wait();local now=os.clock();worst=math.max(worst,now-last);last=now;n+=1 end;return {fps=math.floor(n/(s or 2)*10)/10,worstMs=math.floor(worst*1000)} end
return E
