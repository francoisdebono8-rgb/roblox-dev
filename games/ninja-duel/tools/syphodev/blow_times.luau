-- How long each blow of each kit lasts for the server (Shared/Attacks by Shared/Fighters.<kit>.AttackProfile):
-- startup (press to contact), active (the contact to the next blow of a string), recovery (then free), and
-- stop (Client/Presentation: the bodies hold on the contact, the drawn clip is that much behind afterwards).
-- And the stance he stands in (his Idle's first frame): where a string leaves from and comes back to.
-- The strings' clips are written to these times (tools/blender/p9_strings.py), so that the game plays them as made.
--   lune run tools/syphodev/blow_times.luau <out.json>      (from games/ninja-duel)
local fs=require("@lune/fs")
local serde=require("@lune/serde")
local process=require("@lune/process")
local H=require("../../tests/Harness")
local Attacks=H.load("Shared/Attacks")
local Fighters=H.load("Shared/Fighters")
local Presentation=H.load("Client/Presentation")
local Authored=H.load("Client/AuthoredMotion")
local out={}
for _,kit in H.load("Shared/BetaRoster") do
	local def=Fighters[kit]
	out[kit]={length=def.StringLength or 4,palm=def.ChakraPoints~=nil or kit=="GentleFist",blows={}}
	local stance={}
	for joint,cf in Authored.sample(kit..".Idle",0) do stance[joint]={cf:GetComponents()} end
	out[kit].stance=stance
	for name,spec in Attacks do
		if type(spec)=="table" and type(spec.startup)=="number" and type(spec.recovery)=="number" then
			local p=def.AttackProfile and (def.AttackProfile[name] or def.AttackProfile[spec.clip or ""]) or {}
			out[kit].blows[name]={startup=spec.startup*(p.startup or 1),active=spec.active*(p.active or 1),recovery=spec.recovery*(p.recovery or 1),
				stop=Presentation.STEP_STOP[Presentation.stepOf(name)] or 0,
				travel=(spec.travel or 0)*(p.travel or 1)*(def.CombatTravel or 1),stun=p.stun or spec.stun,range=p.range or spec.range,contact=p.contact or spec.contact,kind=p.kind or spec.kind,zone=p.zone or spec.zone,side=p.side or spec.side or 1}
		end
	end
end
fs.writeFile(process.args[1] or "blow_times.json",serde.encode("json",out))
