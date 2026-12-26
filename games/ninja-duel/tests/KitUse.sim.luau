-- Not a test: what a kit does in the computer's hands, against the seven others at the
-- same strength (24/12, BAL-002): each blow, how many times a minute, how often it
-- touches, what it takes, and how long he is held by the other's blows.
-- lune run tests/KitUse.sim.luau <kit> [strength] [seeds]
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
local kits={"Leaf","Lion","Flashstep","Mirage","GentleFist","Sand","Copycat","Legion"}
local me=args[1] or "Lion"
local x=tonumber(args[2]) or 2
local seeds=tonumber(args[3]) or 3
local uses,hits,took={},{},{}
local time,mine,his,held,hisHeld,won,n=0,0,0,0,0,0,0
for _,kb in kits do
	if kb==me then continue end
	for seed=1,seeds do for side=1,2 do
		H.clearWalls()
		local c,a,b,match=H.duel(if side==1 then me else kb,if side==1 then kb else me)
		a.locked=true;b.locked=true -- (26/12) as every match starts (Matches): unlocked, nothing turned them towards each other here
		c:relocate(a,V.new(0,3,14));c:relocate(b,V.new(0,3,-14))
		local m,o=if side==1 then a else b,if side==1 then b else a
		local old=c.damage
		c.damage=function(self,attacker,victim,amount,...)
			local before=victim.health
			local name=attacker and (attacker.attackVariant or attacker.attackName or attacker.techniqueId or attacker.state) or "?"
			local r=table.pack(old(self,attacker,victim,amount,...))
			local d=before-victim.health
			if d>0 then
				if attacker==m then hits[name]=(hits[name] or 0)+1;took[name]=(took[name] or 0)+d;mine+=d elseif victim==m then his+=d end
			end
			return table.unpack(r,1,r.n)
		end
		local one,two=AI.new(c,a,seed*7+side,AI.between(x)):withStrategy(),AI.new(c,b,seed*13+side,AI.between(x)):withStrategy()
		local t,last=0,nil
		while match.phase=="Duel" and t<120 do
			one:update(c.now);two:update(c.now);H.step(c,.02);t+=.02
			local key=tostring(m.attackSerial or 0)..tostring(m.attackName)
			if key~=last then last=key;if m.attackName then local name=m.attackVariant or m.attackName;uses[name]=(uses[name] or 0)+1 end end
			if m.state=="Stunned" or (m.reaction and m.reaction~="") then held+=.02 end
			if o.state=="Stunned" or (o.reaction and o.reaction~="") then hisHeld+=.02 end
		end
		time+=t;n+=1
		if math.max(0,m.health)/m.def.Health>math.max(0,o.health)/o.def.Health then won+=1 end
	end end
end
local min=time/60
print(string.format("%s, force %.1f : %d%% des manches, %.0f s la manche. Par minute : prend %.0f de vie, en perd %.0f. Tenu par les coups %.0f%% du temps, lui les tient %.0f%%",me,x,won/n*100,time/n,mine/min,his/min,held/time*100,hisHeld/time*100))
local names={}
for k in uses do table.insert(names,k) end
for k in took do if not uses[k] then table.insert(names,k) end end
table.sort(names,function(p,q) return (took[p] or 0)>(took[q] or 0) end)
for i,k in names do
	if i>22 then break end
	print(string.format("  %-22s %5.1f/min  touche %3.0f%%  %4.1f par touche  %4.0f%% des dégâts",k,(uses[k] or 0)/min,if uses[k] then (hits[k] or 0)/uses[k]*100 else 0,(took[k] or 0)/math.max(1,hits[k] or 0),(took[k] or 0)/math.max(1,mine)*100))
end
