-- The same heavy blow through three cameras: what the opponent does on the screen, SpringShaker and RbxCameraShaker by their own
-- code, ours by Client/Camera's (26/12, DEV)
--   lune run lab/outils-tiers/essais-dev/cameras.luau      (from games/ninja-duel)
local fs=require("@lune/fs");local luau=require("@lune/luau");local R=require("@lune/roblox");local serde=require("@lune/serde")
local base="lab/outils-tiers/"
local V3,CF=R.Vector3,R.CFrame
local loops,delayed,clock={}, {},0
local cam={CFrame=CF.new()}
local RS={IsClient=function() return true end,BindToRenderStep=function(_,n,_,f) loops[n]=f end,UnbindFromRenderStep=function(_,n) loops[n]=nil end}
local warned=0
local env=setmetatable({Vector3=V3,CFrame=CF,Enum={RenderPriority={Camera={Value=200}}},workspace={CurrentCamera=cam},game={GetService=function() return RS end},Random={new=function() return {NextInteger=function(_,a,b) return math.random(a,b) end,NextNumber=function(_,a,b) return a+math.random()*(b-a) end} end},
	task={delay=function(t,f) table.insert(delayed,{t=clock+t,f=f}) end,spawn=function(f,...) f(...) end},warn=function() warned+=1 end,debug={profilebegin=function() end,profileend=function() end}},{__index=getfenv()})
local function node(file,children) local n={file=file};for k,v in children or {} do n[k]=v;v.Parent=n end;return n end
local cache={}
local function req(n) if n.value then return n.value end;if cache[n]==nil then local e=setmetatable({script=n,require=req},{__index=env});cache[n]=luau.load(fs.readFile(n.file),{environment=e,injectGlobals=false,debugName=n.file})() end;return cache[n] end
local janitor={value={new=function() local t={};return {Add=function(_,f) table.insert(t,f) end,Cleanup=function() local l=t;t={};for _,f in l do f() end end} end}}
local function spring() cache={};loops={};delayed={};local s=node(base.."springshaker/src/SpringShaker/init.luau",{Batch=node(base.."springshaker/src/SpringShaker/Batch.luau"),SpringInstances=node(base.."springshaker/src/SpringShaker/SpringInstances.luau"),presets=node(base.."springshaker/src/SpringShaker/presets.luau")});s.Parent={Packages={janitor=janitor}};return req(s) end
local function sleit() cache={};loops={};delayed={};local s=node(base.."rbxcamerashaker/src/CameraShaker/init.lua",{CameraShakeInstance=node(base.."rbxcamerashaker/src/CameraShaker/CameraShakeInstance.lua"),CameraShakePresets=node(base.."rbxcamerashaker/src/CameraShaker/CameraShakePresets.lua")});return req(s) end
local FOV,DIST=70,13
-- where the opponent's chest is drawn, in hundredths of the screen's height, and his size (1: as before)
local function seen(cf,fov) local p=cf:PointToObjectSpace(V3.new(0,0,-DIST));local h=math.tan(math.rad(fov)/2)*-p.Z*2;local h0=math.tan(math.rad(FOV)/2)*DIST*2;return p.X/h*100,p.Y/h*100,h0/h end
local function play(start,seconds,fps,each)
	clock=0;cam.CFrame=CF.new();start()
	local dt=1/fps;local out={}
	for i=0,math.floor(seconds*fps) do
		clock=i*dt;for k=#delayed,1,-1 do if delayed[k].t<=clock then table.remove(delayed,k).f() end end
		cam.CFrame=CF.new();for _,f in loops do f(dt) end
		local x,y,z=seen(cam.CFrame,FOV);table.insert(out,{clock,x,y,z,cam.CFrame.Position.Magnitude})
	end
	return out
end
local all={spring={},sleit={},ours={}}
for k=1,12 do
	math.randomseed(k)
	local S=spring();all.spring[k]=play(function() local p=S:GetPreset("Impact");p.__RenderPriority=201;S:ShakeOnce(p,.12) end,.8,60)
	local C=sleit();all.sleit[k]=play(function() local c=C.new(200,function(cf) cam.CFrame*=cf end);c:Start();c:Shake(C.Presets.Bump) end,.8,60)
end
-- ours: Client/Camera's own functions, the last blow of a string (Camera.BEATS.last, IMPULSE.finisher for who gives it)
local src=fs.readFile("src/Client/Camera.luau")
local a=src:find("Camera.BEATS={",1,true);local b=src:find("-- (pure) How far the lens has drawn back",1,true)
local ours=luau.load("local Camera={}\n"..src:sub(a,b-1).."\nreturn Camera",{debugName="Camera",injectGlobals=true})()
for k,side in {1,-1} do
	local out={};local s=ours.BEATS.last
	for i=0,48 do
		local t=i/60;local w=ours.beat(s,t);local amp=if t<.07 then .13*.85*math.clamp((.07-t)/.18,0,1) else 0;local c=k*3.1+t
		local cf=CF.new(0,0,-s.push*w)*CF.Angles(0,0,math.rad(s.roll*w*side))*CF.new(math.sin(c*47)*amp,math.sin(c*61+1.3)*amp*.8,0)
		local x,y,z=seen(cf,FOV-s.fov*w);table.insert(out,{t,x,y,z,0})
	end
	all.ours[k]=out
end
local function stat(l) local far,sum=0,0;for _,run in l do local m=0;for _,p in run do m=math.max(m,math.sqrt(p[2]^2+p[3]^2)) end;far=math.max(far,m);sum+=m end;return sum/#l,far end
for _,n in {"ours","spring","sleit"} do local m,f=stat(all[n]);local z0,z1=9,0;for _,run in all[n] do for _,p in run do z0=math.min(z0,p[4]);z1=math.max(z1,p[4]) end end;print(string.format("%-7s the opponent slides by %.1f%% of the screen on average (%.1f at most), his size from %.2f to %.2f",n,m,f,z0,z1)) end
-- the presets at 30 frames a second (a phone) and at 60
for _,fps in {60,30} do
	local line={}
	for _,name in {"Impact","Bounce","Explosion","Landmine","ExplosiveBullet","Vibration"} do
		local S=spring();warned=0;local r=play(function() local p=S:GetPreset(name);p.__RenderPriority=201;S:ShakeOnce(p,.15) end,4,fps)
		local m=0;for _,p in r do m=math.max(m,p[5]) end;local last=0;for _,p in r do if p[5]>.01 then last=p[1] end end
		table.insert(line,string.format("%s %.1f studs, %.1f s%s",name,m,last,if warned>0 then " (gives up "..warned.." times)" else ""))
	end
	print(fps.." images a second: "..table.concat(line,"; "))
end
-- two blows a third of a second apart: does the second go on when the first ends?
do local S=spring();local first,second
	local r=play(function() first=S:GetPreset("Impact");first.__RenderPriority=201;S:ShakeOnce(first,.05);table.insert(delayed,{t=.3,f=function() second=S:GetPreset("Bounce");second.__RenderPriority=201;S:ShakeOnce(second,.8) end}) end,2,60)
	local stop=0;for _,p in r do if p[5]>.0005 then stop=p[1] end end;print(string.format("two shakes: the second was asked for from .3 to 1.1 s (then .8 s to fade): the camera last moved at %.2f s",stop)) end
fs.writeFile("/tmp/shakes.json",serde.encode("json",all))
