-- The week's tournament and its host (26/11, passe 3, DEC-055; remade 24/12,
-- DEC-070; François: « pas d'histoire, pas de quêtes. Des tournois toutes les
-- semaines »). Headless: where he stands this week, worked out from the profile
-- (Shared/Story), the record and its commands (Server/ProfileSchema: his host's purse
-- once a week, an older record kept), the challengers of the street (Server/SoloPlay),
-- the host's duel (Matches.finalFight: two rounds, his place, his music), from the page
-- too, his words while he does not fight him (Server/StoryPlay). His body, the stadium
-- and the gate's scene on screen are Studio checks.
local H=require("./Harness")
local V=H.V
local clock=8000
H.workspace.GetServerTimeNow=function() return clock end
local timers={}
H.envBase.task={delay=function(t,fn,...) table.insert(timers,{at=clock+t,fn=fn,args=table.pack(...)}) end,spawn=function() end,defer=function() end,wait=function() return 0 end}
local function runTimers()
	local due={}
	for i=#timers,1,-1 do if timers[i].at<=clock then table.insert(due,1,table.remove(timers,i)) end end
	for _,t in due do t.fn(table.unpack(t.args,1,t.args.n)) end
end
local baseNew=H.envBase.Instance.new
H.envBase.Instance={new=function(class)
	local x=baseNew(class)
	if class=="Folder" then function x:ClearAllChildren() table.clear(self.children) end end
	return x
end}
H.load("Shared/Config").DamageScale=H.GameDamageScale
local World=H.load("Server/World")
World.arena=function() end
local marked={}
World.rig=function(parent,def,cf,name,_,marks) marked[name]=marks or false;return H.buildRig(parent,def,cf,name) end
local Story=H.load("Shared/Story")
local S=H.load("Server/ProfileSchema")
local KitTexts=H.load("Shared/KitTexts")
local Matches=H.load("Server/Matches")
local Progression=H.load("Server/Progression")
local SoloPlay=H.load("Server/SoloPlay")
local StoryPlay=H.load("Server/StoryPlay")
local HubMap=H.load("Shared/HubMap")
local Soundscape=H.load("Client/Soundscape")
local passed=0
local function test(name,fn)
	local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name)
end
local WEEK="2026-11-27"
local NEXT="2026-12-04"

test("a week: the bracket to win, then its host, then nothing left to take until the next one",function()
	local function at(facts) facts.week=facts.week or WEEK;return Story.of(facts) end
	assert(at({intro=false}).next.kind=="forest" and at({intro=false}).scene==nil,"the forest")
	local gate=at({intro=true})
	assert(gate.next.kind=="inspiration" and gate.scene=="invitation","the host's word at the gate")
	local rec=Story.new();rec.seen.invitation=true
	assert(at({intro=true,record=rec}).scene==nil,"his word twice")
	local new=at({intro=true,starter="Leaf",record=rec})
	assert(new.next.kind=="cup" and not new.cup and not new.beaten and not new.final.open and new.scene==nil,"the bracket to win")
	rec.exam=true;rec.cupWeek=WEEK
	local won=at({intro=true,starter="Leaf",record=rec})
	assert(won.next.kind=="final" and won.cup and won.final.open and won.final.won==0,"its host waits")
	rec.final=1;rec.finalWeek=WEEK
	local after=at({intro=true,starter="Leaf",record=rec})
	assert(after.next.kind=="free" and after.cup and after.beaten and not after.final.open,"beaten this week")
	-- the next week: the bracket again, its host stronger
	local again=at({intro=true,starter="Leaf",record=rec,week=NEXT})
	assert(again.next.kind=="cup" and not again.cup and not again.beaten and again.final.level>1,"a new week")
	rec.cupWeek=NEXT
	assert(at({intro=true,starter="Leaf",record=rec,week=NEXT}).next.kind=="final","the next host")
	-- won in the ranked hours: counts too
	assert(at({intro=true,starter="Leaf",passed=true}).next.kind=="final","won in the ranked hours")
	-- a bracket won before the weeks counted: its host still waits, once
	local old=Story.new();old.exam=true
	assert(at({intro=true,starter="Leaf",record=old}).next.kind=="final","what he had won was taken back")
	old.final=2;old.finalWeek="2026-11-20"
	assert(at({intro=true,starter="Leaf",record=old}).next.kind=="cup","an old title opens every week")
	-- stronger each time he lost, up to his max
	assert(Story.strength(0)==1 and Story.strength(2)>Story.strength(1) and Story.strength(100)==Story.BOSS.max,"his strength")
	assert(Story.nextString(won)=="final" and Story.nextString(nil)=="","what the log says")
end)

test("one scene, a few bubbles under a phone's width, the CM's words first",function()
	local n=0
	for id,scene in Story.Scenes do
		n+=1
		assert(#scene.lines>=1 and #scene.lines<=4,id..": "..#scene.lines.." bubbles")
		for _,b in scene.lines do assert(type(b.who)=="string" and #b.line<=48,id..": "..b.line) end
	end
	assert(n==1 and Story.Scenes.invitation,"a story again: "..n.." scenes")
	local Banter=H.load("Shared/Banter")
	for id in Banter.Story do assert(Story.Scenes[id],"words for a scene nobody plays: "..id) end
	for _,b in Banter.Story.invitation do assert(#b.line<=48 and not string.find(string.lower(b.line),"seal"),"the host's line: "..b.line) end
	local mine={{who="X",line="Y"}}
	assert(Story.lines("invitation",{Story={invitation=mine}})==mine,"the CM's words")
	assert(Story.lines("invitation",{})==Story.Scenes.invitation.lines,"the stand-ins")
	-- (23/12, F23: « he can't even tie his headband! », to a bare forehead)
	local two={{who="A",line="Tie it!",bareHead="Where is it?"},{who="B",line="Go."}}
	local words=Story.lines("invitation",{Story={invitation=two}},{bareHead=true})
	assert(words[1].line=="Where is it?" and words[1].who=="A" and words[2].line=="Go." and two[1].line=="Tie it!","the words of a bare forehead")
	assert(Story.lines("invitation",{Story={invitation=two}},{bareHead=false})[1].line=="Tie it!","a headband on")
end)

test("the record in the profile: a bracket a week, its host's purse once, the scene seen; an older one kept",function()
	local Shop=H.load("Shared/Shop")
	local p=S.new("dev_story")
	assert(S.validate(p),"a new profile")
	local function run(kind,args) local q,r=S.apply(p,p.sequence+1,kind,args);p=q;return r end
	assert(run("storyExam",{week=WEEK}).first==true and p.story.exam==true and p.story.cupWeek==WEEK,"the bracket")
	assert(run("storyExam",{week=WEEK}).first==false,"twice the same week is not a first")
	assert(run("storyExam",{week=NEXT}).first==true and p.story.cupWeek==NEXT,"the next week's")
	assert(run("storyFinal",{week=WEEK,won=false}).final==0 and p.wallet.ryo==0,"a lost final counts")
	local won=run("storyFinal",{week=WEEK,won=true})
	assert(won.final==1 and p.story.finalWeek==WEEK and won.ryo==Shop.Ryo.Host and p.wallet.ryo==Shop.Ryo.Host,"his host beaten, his purse")
	assert(run("storyFinal",{week=WEEK,won=true}).ryo==0 and p.wallet.ryo==Shop.Ryo.Host,"his purse twice in a week")
	assert(run("storyFinal",{week=NEXT,won=true}).ryo==Shop.Ryo.Host,"no purse the next week")
	run("storySeen",{scene="invitation"})
	assert(p.story.seen.invitation==true,"the scene seen")
	for _,scene in {"weekly","exam","nope"} do assert(not pcall(S.apply,p,p.sequence+1,"storySeen",{scene=scene}),"a scene that is gone: "..scene) end
	assert(not pcall(S.apply,p,p.sequence+1,"storyFinal",{week="soon",won=true}),"a bad week")
	assert(not pcall(S.apply,p,p.sequence+1,"storyExam",{}),"no week")
	-- the chapters' record of an older profile is still good
	local old=S.copy(p);old.story={exam=true,final=1,finalWeek=WEEK,seen={invitation=true,seals=true,exam=true,finalWon=true},weeklySeen=WEEK}
	local kept,why=S.validate(old)
	assert(kept,"an older record refused: "..tostring(why))
	local bad=S.copy(p);bad.story.final=-1
	assert(not S.validate(bad),"a negative final")
	bad=S.copy(p);bad.story.cupWeek=12
	assert(not S.validate(bad),"a week that is not one")
	-- GOD PUNCHER, for whoever beat him
	local Style=H.load("Shared/CatalogStyle")
	assert(Style.met(p,"host1") and not Style.met(S.new("dev_story0"),"host1"),"his title")
	assert(S.serializable(p),"JSON-safe")
end)

test("Progression reads the week off the profile's own facts",function()
	local p=S.new("dev_story2")
	assert(Progression.storyOf(p,1795000000).next.kind=="forest","a new profile is in the forest")
	p.intro=true
	assert(Progression.storyOf(p,1795000000).next.kind=="inspiration","out of the forest")
	p.kits.starter="Leaf";p.kits.owned.Leaf=true;p.kits.selected="Leaf"
	assert(Progression.storyOf(p,1795000000).next.kind=="cup","the week's bracket")
	local key=H.load("Shared/Exam").current(1795000000).key
	p.story=Story.new();p.story.cupWeek=key;p.story.exam=true
	assert(Progression.storyOf(p,1795000000).next.kind=="final","won this week")
	assert(Progression.storyOf(p,1795000000+7*86400).next.kind=="cup","a week later")
end)

test("the challengers come for his missing seals first",function()
	local kits={"A","B","C"}
	local left=SoloPlay.forSeals(kits,{A=true,C=true})
	assert(#left==1 and left[1]=="B","the one not beaten")
	assert(#SoloPlay.forSeals(kits,{A=true,B=true,C=true})==3,"all eight beaten: any of them")
	assert(#SoloPlay.forSeals(kits,nil)==3,"none beaten")
end)

test("the Ōtsutsuki's words while the final is not his",function()
	assert(StoryPlay.word({next={kind="cup"}},"not yet")==StoryPlay.Words.cup,"the bracket first")
	assert(StoryPlay.word({next={kind="free"}},"not yet")==StoryPlay.Words.free,"beaten this week")
	assert(StoryPlay.word(nil,"taken")==StoryPlay.Words.taken,"his place taken")
	assert(StoryPlay.word({next={kind="final"}},"busy")==nil,"busy: nothing")
	for key,w in StoryPlay.Words do assert(#string.format(w,8)<=60,key) end
end)

local inbox={}
local remote={FireClient=function(_,player,data) inbox[player]=inbox[player] or {};table.insert(inbox[player],data) end}
local function fakePlayer(id)
	local attrs={}
	return {UserId=id,Name="P"..id,DisplayName="P"..id,Parent=H.Players,
		SetAttribute=function(_,k,v) attrs[k]=v end,GetAttribute=function(_,k) return attrs[k] end}
end

test("the final: him, in the hall, his final's music, two rounds won, his blows harder each week",function()
	local m=Matches.new(remote)
	local player=fakePlayer(61)
	m:selection(player)
	-- not open: refused
	local story={next={kind="cup"},final={open=false,won=0,level=1}}
	local recorded=nil
	local saved={story=Progression.story,view=Progression.view,owns=Progression.owns,storyFinal=Progression.storyFinal}
	Progression.story=function() return story end
	Progression.view=function() return {selected="Leaf"} end
	Progression.owns=function() return true end
	Progression.storyFinal=function(_,won) recorded=won;return {final=if won then 1 else 0} end
	local ok,why=m:finalFight(player)
	assert(ok==false and why=="not yet","the final before the bracket: "..tostring(why))
	story={next={kind="final"},final={open=true,won=2,level=Story.strength(2)}}
	assert(m:finalFight(player)==true,"the final did not start")
	local s=m.sessions[player]
	assert(s.phase=="Duel" and s.botId==Story.BOSS.kit and s.playerId=="Leaf","the fighters")
	assert(s.site and s.site.key=="Final" and s.site.final==true and s.site.place==Story.BOSS.duel.place,"his place")
	local site=Story.site(HubMap.Scale)
	assert((s.origin-(HubMap.Origin+site.at)).Magnitude<.01,"the hall's floor")
	assert(s.roundsToWin==2,"two rounds")
	-- (01/01/2027: Itachi until the screens had dressed him)
	assert(type(marked.AIFighter)=="table" and marked.AIFighter.NinjaBoss=="Otsutsuki" and marked.PlayerFighter==false,"he comes into the world as somebody else")
	assert(s.bot.displayName==Story.BOSS.name and math.abs((s.bot.outScale or 1)-Story.strength(2))<1e-6,"his name and strength")
	assert(s.dare and s.dare.who==Story.BOSS.name and s.dare.line~="","his word before")
	local snap=m:view(s,s,s.human,s.bot)
	assert(snap.site.final==true and Soundscape.state(snap,nil)=="final","the final's music: "..tostring(Soundscape.state(snap,nil)))
	-- a second walker can't take the hall meanwhile
	local other=fakePlayer(62)
	m:selection(other)
	local ok2,why2=m:finalFight(other)
	assert(ok2==false and why2=="taken","the hall twice: "..tostring(why2))
	-- (27/12) from the page of the tournament: he is told (how it reads on his screen: tests/Say)
	local o=m.sessions[other]
	local told=nil
	local send=m.send
	m.send=function(self,p,data) if p==other then told=data end;return send(self,p,data) end
	local on=Matches.hubOn;Matches.hubOn=function() return true end
	clock+=2;o.lastLifecycle=-10
	m:request(other,{action="StoryFinal",epoch=o.epoch,page=true})
	m.send=send;Matches.hubOn=on
	assert(o.phase=="Selection" and told and told.notice==Matches.FINAL_REFUSED.taken,"back in the street without a word")
	-- two rounds to the player
	for _=1,2 do
		s.finish(s.human,s.bot)
		clock+=3;runTimers()
	end
	assert(s.phase=="Result","not decided after two rounds")
	assert(recorded==true,"the final not recorded")
	assert(s.progress and s.progress.final and s.progress.final.won==true and s.progress.final.say,"the result does not say it")
	-- REMATCH once he won it: not a plain duel against the stand-in kit, Konoha
	story={next={kind="free"},final={open=false,won=3,level=Story.strength(3)}}
	s.lastLifecycle=-10
	m:request(player,{action="Rematch",epoch=s.epoch})
	assert(s.phase=="Selection","a rematch of a final already won: "..s.phase)
	-- lost, REMATCH is the final again
	story={next={kind="final"},final={open=true,won=0,level=1}}
	assert(m:finalFight(player)==true,"the final again")
	for _=1,2 do s.finish(s.bot,s.human);clock+=3;runTimers() end
	assert(s.phase=="Result" and recorded==false,"the final lost")
	clock+=2;s.lastLifecycle=-10
	m:request(player,{action="Rematch",epoch=s.epoch})
	assert(s.phase=="Duel" and s.site and s.site.final and s.roundsToWin==2 and s.bot.displayName==Story.BOSS.name,"the rematch is the final")
	m:selection(player)
	assert(s.final==nil,"the final kept after it")
	for k,f in saved do Progression[k]=f end
end)

print(("Story: %d tests passed"):format(passed))
