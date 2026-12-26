-- Not a test: the round of one jutsu (Server/LastJutsu) against an ordinary one, the computer at the same strength on both
-- sides: how long it lasts (DEC-046: 30 to 40 s), what each kit wins of it (BAL-002: does one technique favour someone?),
-- how often the technique is let go and lands on something.
-- lune run tests/LastJutsu.sim.luau [strength] [seeds] [part] [parts]
local H=require("./Harness")
local V=H.V
H.envBase.Random={new=function(seed)
 local state=(seed or 1)*2654435761%4294967296
 local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
 return {NextNumber=function(_,a,b) local r=roll();if a and b then return a+(b-a)*r end return r end,
  NextInteger=function(_,a,b) return math.floor(a+(b-a+1)*roll()) end}
end}
local AI=H.load("Server/AI")
local L=H.load("Server/LastJutsu")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local args=require("@lune/process").args
local x,seeds,part,parts=tonumber(args[1]) or 1,tonumber(args[2]) or 2,tonumber(args[3]) or 0,tonumber(args[4]) or 1
local KITS={"Leaf","Lion","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local function round(ka,kb,seed,side,last)
	H.clearWalls()
	local c,a,b,match=H.duel(if side==1 then ka else kb,if side==1 then kb else ka)
	a.locked=true;b.locked=true
	c:relocate(a,V.new(0,3,14));c:relocate(b,V.new(0,3,-14))
	if last then match.combat=c;L.begin(match) end
	local one,two=AI.new(c,a,seed*7+side,AI.between(x)):withStrategy(),AI.new(c,b,seed*13+side,AI.between(x)):withStrategy()
	local t=0
	while match.phase=="Duel" and t<120 do one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02 end
	local fa,fb=math.max(0,a.health)/a.def.Health,math.max(0,b.health)/b.def.Health
	local used=0
	if last then for _,q in {a,b} do if q.last and q.last.used then used+=1 end end end
	return if side==1 then fa>fb else fb>fa,t,used
end
local at=0
for i,ka in KITS do for j=i+1,#KITS do
	at+=1
	if at%parts~=part then continue end
	for _,last in {false,true} do
		local w,time,used,n=0,0,0,0
		for seed=1,seeds do for side=1,2 do
			local won,t,u=round(ka,KITS[j],seed,side,last)
			if won then w+=1 end
			time+=t;used+=u;n+=1
		end end
		print(string.format("%s %s %s %d %d %.1f %d",if last then "last" else "plain",ka,KITS[j],w,n,time,used))
	end
end end
