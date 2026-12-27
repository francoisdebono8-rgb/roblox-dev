-- Client: the tour of the DESIGN's screens (Client/DevTour, Shift+F3) gone through by itself, each one measured (27/12): what it
-- costs, what it says that does not fit, that leaves the screen, that is written over something else, the pictures that have not
-- come, what Roblox complains of meanwhile. A LocalScript named NdScreens put in StarterPlayerScripts of the open place, in Edit,
-- before Play; the place is not saved. Once in the village, in the client's own VM:
--   shared.NdScreens.go()        all of them, about three seconds each; `go(5,8)`: from the fifth to the eighth
--   shared.NdScreens.busy        while it goes on
--   return shared.NdScreens.report()
--   shared.NdScreens.show(5)     the fifth stays, for a capture; `show(0)`: the village
-- It presses nothing and sends nothing: the tour answers for the server.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local me=Players.LocalPlayer
local S={lines={},busy=false,STAY=3.2,READ=13,SIGN=20}
shared.NdScreens=S
local function say(text) if #S.lines<1500 then table.insert(S.lines,text) end end
-- what Roblox says, under the screen that was on
local heard={}
pcall(function()
	game:GetService("LogService").MessageOut:Connect(function(text,kind)
		if kind==Enum.MessageType.MessageWarning or kind==Enum.MessageType.MessageError then
			local short=string.sub(text,1,220)
			heard[short]=(heard[short] or 0)+1
			if heard[short]==1 and S.busy then say("   ! "..short) end
		end
	end)
end)
local function shown(o,root)
	while o and o~=root do
		if o:IsA("GuiObject") and not o.Visible then return false end
		if o:IsA("CanvasGroup") and o.GroupTransparency>.6 then return false end
		if o:IsA("LayerCollector") then return o.Enabled end
		o=o.Parent
	end
	return true
end
-- All that is wrong with what is written there now: {words}. `view`: the glass (px).
function S.scan(root,view)
	local out,list={},{}
	for _,o in root:GetDescendants() do
		if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and o.Text~="" and o.TextTransparency<.6 and o.AbsoluteSize.Y>0 and shown(o,root) then
			local b=o.TextBounds
			local w=if o.TextWrapped then math.max(b.X,1) else b.X
			local x,y=o.AbsolutePosition.X,o.AbsolutePosition.Y
			local a=o.TextXAlignment
			if a==Enum.TextXAlignment.Center then x+=(o.AbsoluteSize.X-w)/2 elseif a==Enum.TextXAlignment.Right then x+=o.AbsoluteSize.X-w end
			local v=o.TextYAlignment
			if v==Enum.TextYAlignment.Center then y+=(o.AbsoluteSize.Y-b.Y)/2 elseif v==Enum.TextYAlignment.Bottom then y+=o.AbsoluteSize.Y-b.Y end
			table.insert(list,{o=o,x=x,y=y,w=w,h=b.Y,t=string.sub(string.gsub(o.Text,"\n"," "),1,40)})
		end
	end
	local function add(kind,q,more) table.insert(out,"   "..kind.." « "..q.t.." »"..(more or "").."  "..q.o:GetFullName():gsub("^Players%.[^%.]+%.PlayerGui%.","")) end
	for i,q in list do
		local lines=math.max(1,math.floor(q.h/math.max(q.o.TextSize,1)+.3))
		if q.h/lines<S.READ-.6 then add("small",q,string.format(" %.0f px",q.h/lines)) end
		if q.o.TextFits==false and q.o.AutomaticSize==Enum.AutomaticSize.None then add("does not fit",q) end
		if q.x<-1 or q.x+q.w>view.X+1 or q.y<-1 or q.y+q.h>view.Y+1 then add("leaves the screen",q,string.format(" %.0f..%.0f, %.0f..%.0f",q.x,q.x+q.w,q.y,q.y+q.h)) end
		for j=i+1,#list do
			local p=list[j]
			local over=math.min(q.x+q.w,p.x+p.w)-math.max(q.x,p.x);local down=math.min(q.y+q.h,p.y+p.h)-math.max(q.y,p.y)
			if over>3 and down>.4*math.min(q.h,p.h) and q.t~=p.t then add("written over",q," and « "..p.t.." »") end
		end
	end
	return out
end
-- The pictures that have not come (Client/Ink).
function S.missing(root)
	local out={}
	for _,o in root:GetDescendants() do
		if o:IsA("ImageLabel") and o:GetAttribute("Art") and o.ImageTransparency<.95 and shown(o,root) then
			local none=false
			pcall(function() none=o.ImageContent.SourceType==Enum.ContentSourceType.None end)
			if none then table.insert(out,tostring(o:GetAttribute("Art"))) end
		end
	end
	return out
end
local function tour() return shared.NdTour end
function S.show(i)
	local t=tour()
	if not t then return "no tour here" end
	if i==0 then t:stop() return "the village" end
	if not t:on() then t:start() end
	if not t:on() then return "the tour does not start: is he in the village?" end
	t:play(i)
	return t.at
end
function S.go(from,to)
	if S.busy then return "it goes on" end
	local t=tour()
	if not t then return "no tour here" end
	local last=to or t.count or 99
	S.busy=true;table.clear(S.lines);table.clear(heard)
	task.spawn(function()
		local ok,err=pcall(function()
			local gui=me:FindFirstChildOfClass("PlayerGui")
			for i=from or 1,last do
				local before=os.clock()
				local at=S.show(i)
				if type(at)~="number" then say(tostring(at)) break end
				local made=os.clock()-before
				local frames,worst,sum={},0,0
				local start=os.clock()
				while os.clock()-start<S.STAY do local dt=RunService.RenderStepped:Wait();table.insert(frames,dt);sum+=dt;worst=math.max(worst,dt) end
				table.sort(frames)
				local view=workspace.CurrentCamera.ViewportSize
				say(string.format("%2d %s  made in %.0f ms, then %.0f images a second, the slowest %.0f ms, the slow twentieth %.0f ms, %d MB",i,t.name_ and t.name_(i) or "",made*1000,#frames/math.max(sum,.01),worst*1000,frames[math.max(1,math.floor(#frames*.95))]*1000,game:GetService("Stats"):GetTotalMemoryUsageMb()))
				if t.at~=i then say("   it did not stay: "..tostring(t.at)) end
				local full,list=S.scan(gui,view),S.missing(gui)
				for k,q in full do if k<=14 then say(q) end end
				if #full>14 then say("   and "..(#full-14).." more") end
				if #list>0 then say("   not come: "..table.concat(list,", ",1,math.min(#list,12))) end
			end
			S.show(0)
		end)
		if not ok then say("the probe broke: "..tostring(err)) end
		say("over");S.busy=false
	end)
	return "it goes"
end
function S.report() return table.concat(S.lines,"\n") end
