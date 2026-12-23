-- The hands of the playtest in a duel (DEV, 23/12): a tool call takes seconds, a fight
-- does not wait. Pasted into the Client of a Play (eval_client_runtime), it plays the
-- running duel through the game's own remote, at a player's pace (0.2 to 0.4 s), and
-- counts what the eyes lose. Nothing is written into the place.
--   _G.H.fight({use={"Technique1","Ultimate"}})   _G.H.stop()   _G.H.read()
local RS,Players=game:GetService("ReplicatedStorage"),game:GetService("Players")
local remote=RS:WaitForChild("NinjaDuel"):WaitForChild("Action")
local H={cur={epoch=0,phase="?"},on=false,eyes={n=0},log={}}
if _G.H and _G.H.off then _G.H.off() end
local c1=remote.OnClientEvent:Connect(function(d) if type(d)=="table" and (d.epoch or 0)>=(H.cur.epoch or 0) then H.cur=d end end)
function H.send(a,x)
 local p={action=a,epoch=H.cur.epoch}
 if H.cur.phase=="Duel" and a~="Move" then p.clientTime=workspace:GetServerTimeNow() end
 for k,v in x or {} do p[k]=v end
 remote:FireServer(p)
end
function H.stop() H.on=false end
function H.fight(o)
 o=o or {};H.on=true;H.log={}
 local R=Random.new()
 local guard,hit,burst,special,move,use=0,0,0,os.clock()+(o.first or 2.5),0,0
 local lastHim,lastMe
 task.spawn(function()
  while H.on do
   local d,now=H.cur,os.clock()
   if d.phase=="Result" then H.on=false break end
   local me,him=d.human,d.bot
   if d.phase=="Duel" and me and him and (d.intro or 0)<=0 and not d.ko and not d.winner then
    local v=(him.position-me.position)*Vector3.new(1,0,1);local dist=v.Magnitude
    local dir=if dist>.1 then v.Unit else Vector3.zAxis
    if now-move>1/15 then move=now;H.send("Move",{direction=if now<guard or dist<3.6 then Vector3.zero else dir,sprint=dist>18}) end
    if him.state=="Startup" and lastHim~="Startup" and dist<9 and R:NextNumber()<(o.guard or .45) then
     local wait,hold=R:NextNumber(.2,.38),R:NextNumber(.45,.8);guard=now+wait+hold
     task.delay(wait,H.send,"Guard");task.delay(wait+hold,H.send,"GuardOff")
    end
    if me.reaction=="HitStun" and lastMe~="HitStun" and R:NextNumber()<.4 then task.delay(R:NextNumber(.2,.38),H.send,if R:NextNumber()<.3 then "Substitute" else "Dodge") end
    lastHim,lastMe=him.state,me.reaction
    if now>special and now>guard and o.use and #o.use>0 and dist<(o.range or 14) then
     use=use%#o.use+1;special=now+(o.every or 3);hit=now+.7
     H.send(o.use[use],{aim=him.position,direction=dir});table.insert(H.log,string.format("%s %s/%s",o.use[use],tostring(me.state),tostring(me.reaction)))
    elseif dist<5.6 and now>hit and now>guard then
     burst+=1;hit=now+R:NextNumber(.17,.24)
     local heavy=burst>=5
     if heavy then burst=0;hit=now+R:NextNumber(.4,.7) end
     H.send(if heavy then "Heavy" else "Attack",{direction=dir,aim=him.position})
    end
   end
   task.wait()
  end
  H.send("GuardOff");H.send("Move",{direction=Vector3.zero})
 end)
 return "fight"
end
-- What the eyes lose, four times a second: a body out of the frame or behind the
-- scenery, a villager inside the fight, a body under the ground.
local eyes=true
function H.off() eyes=false;H.on=false;c1:Disconnect() end
task.spawn(function()
 while eyes do
  local d,cam=H.cur,workspace.CurrentCamera
  if d.phase=="Duel" and d.human and d.bot and (d.intro or 0)<=0 then
   local e=H.eyes;e.n+=1
   local duels=workspace:FindFirstChild("NinjaDuels")
   local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
   local skip={duels};if Players.LocalPlayer.Character then table.insert(skip,Players.LocalPlayer.Character) end
   params.FilterDescendantsInstances=skip
   for name,b in {me=d.human,him=d.bot} do
    local p=b.position+Vector3.new(0,1,0)
    local s,on=cam:WorldToViewportPoint(p)
    if not on then e[name.."Out"]=(e[name.."Out"] or 0)+1
    else
     local hit=workspace:Raycast(cam.CFrame.Position,(p-cam.CFrame.Position)*.97,params)
     if hit and hit.Instance.Transparency<.5 then e[name.."Hidden"]=(e[name.."Hidden"] or 0)+1;e.by=e.by or {};e.by[hit.Instance.Name]=(e.by[hit.Instance.Name] or 0)+1 end
    end
   end
  end
  task.wait(.25)
 end
end)
function H.read()
 local d=H.cur;local o={phase=d.phase,round=d.round,winner=d.winner,notice=d.notice,eyes=H.eyes,log=H.log,on=H.on}
 if d.human then o.me=string.format("%.0f/%s ch %.0f %s %s",d.human.health,tostring(d.human.maxHealth),d.human.chakra or 0,tostring(d.human.state),tostring(d.human.reaction)) end
 if d.bot then o.him=string.format("%.0f/%s %s %s",d.bot.health,tostring(d.bot.maxHealth),tostring(d.bot.state),tostring(d.bot.reaction)) end
 return game:GetService("HttpService"):JSONEncode(o)
end
_G.H=H
return "hands ready"
