-- Not a test: how far apart the computer's levels are, in Elo (24/12, Shared/Rivals,
-- Server/AI.between): the same kit on both sides, one at strength `x`, the other at `y`;
-- the share of the rounds x wins gives the rating between them.
-- lune run tests/RivalLevels.sim.luau x y [seeds]
local H=require("./Harness")
local V=H.V
H.envBase.Random={new=function(seed)
 local state=(seed or 1)*2654435761%4294967296
 local function roll() state=(1103515245*state+12345)%2147483648;return state/2147483648 end
 return {NextNumber=function(_,a,b) local r=roll();if a and b then return a+(b-a)*r end return r end,
  NextInteger=function(_,a,b) return math.floor(a+(b-a+1)*roll()) end}
end}
local AI=H.load("Server/AI")
local Config=H.load("Shared/Config")
Config.DamageScale=H.GameDamageScale
local args=require("@lune/process").args
local xs,ys=tonumber(args[1]) or 1,tonumber(args[2]) or 2
local seeds=tonumber(args[3]) or 4
local kits={"Legion","Lion","Leaf","GentleFist","Sand","Mirage","Copycat","Flashstep"}
local tune=AI.between
local wins,n,time,draws=0,0,0,0
for _,kit in kits do
	for seed=1,seeds do
		for side=1,2 do
			H.clearWalls()
			local c,a,b,match=H.duel(kit,kit)
			c:relocate(a,V.new(0,3,14));c:relocate(b,V.new(0,3,-14))
			local la,lb=if side==1 then xs else ys,if side==1 then ys else xs
			local one,two=AI.new(c,a,seed*7+side,tune(la)):withStrategy(),AI.new(c,b,seed*13+side,tune(lb)):withStrategy()
			local t=0
			while match.phase=="Duel" and t<120 do one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02 end
			local win=if a.health<=0 and b.health>0 then 2 elseif b.health<=0 and a.health>0 then 1 else (if a.health/a.def.Health>b.health/b.def.Health then 1 else 2)
			if t>=120 then draws+=1 end
			if (win==1)==(side==1) then wins+=1 end
			n+=1;time+=t
		end
	end
end
local p=wins/n
local pp=math.clamp(p,.5/n,1-.5/n)
print(string.format("%.2f vs %.2f : %d/%d = %.0f%%  Elo %+.0f  (%.0f s the round, %d at the clock)",xs,ys,wins,n,p*100,400*math.log10(pp/(1-pp)),time/n,draws))
