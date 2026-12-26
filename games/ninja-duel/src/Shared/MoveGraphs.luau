-- Character move graphs: the data half of each fighter's combat identity.
-- Shared fundamentals (strings, launcher, chase, air route, defence) live in
-- Brawler/Combat; what a fighter does *differently* inside them is declared
-- here, so a new prodigy adds a table entry plus only the bespoke code its kit
-- really needs.
--
-- Directional combo grammar (shared by every fighter, interpreted by each).
-- Hits are CONFIRMED hits (a whiff or a blocked strike restarts the string);
-- the stick is read relative to the opponent through a short memory
-- (Config.Combo), so a push released a moment before the press still counts.
--   routes.up      stick toward the opponent + strike, 2+ hits in: launcher
--   routes.down    stick away + strike, 2+ hits in: low route (sweep)
--   routes.side    stick left/right + strike, 1+ hit in: lateral route
--   routes.airUp / airDown / airSide   the same grammar after an air hit:
--                  drive away, spike down, switch sides
--   disengage      stick away + tool inside a string: hop out behind a throw
--   onRoute[name]  what that fighter's version of a route adds (a seal, blades)
--   heavyAfterOne  heavy after one clean hit, and the heavy on a re-engage
--                  arrival (chase or chakra dash)
--   stringCancels[techniqueId] techniques that may cancel a clean string
--                              (with a shortened wind-up)
--   blockCancels[action]       actions still allowed out of a blocked light
--   readCounter                move started by the next press after a Read
--   reengage       how the prodigy re-enters (Combat:reengage / chase / rush):
--                  speed (x Config.Rush.Speed), arrive (studs short of the
--                  body), angle (degrees off the line he arrives on), chase
--                  (seconds of a chase), recovery (an unanswered arrival),
--                  minRange, and the style's own rules: sealAngle/sealPull
--                  (a planted seal near the target), afterimage + feint (guard
--                  or dodge aborts the dash), commit + past (the line is fixed
--                  after `commit` s and aims `past` studs through the body),
--                  dashDamage (the arrival strike). `name` reaches the client.
local Graphs = {
	Flashstep={
		routes={up="Launcher",down="Sweep",side="AngleStep",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Kunai",
		-- The rising kick leaves a seal on the body (2 follows it up); the leg
		-- sweep plants a marked kunai where the opponent fell.
		onRoute={Launcher="bodySeal",Sweep="floorSeal"},
		-- Heavy after one clean cut: a rising knee that pops the opponent up.
		heavyAfterOne="KneeStrike",
		-- (Stage 6) at 13 he has no Rasengan: a clean string is spent on the
		-- Lightning Strike (the shunshin cut) instead.
		stringCancels={LightningStrike=true},
		blockCancels={},
		-- Surgical: the fastest re-entry, onto an angle beside the body; a seal
		-- planted near the target pulls him onto its side, wider and quicker.
		reengage={name="flash",speed=1.3,arrive=3.2,angle=32,sealAngle=58,sealPull=1.12,chase=.24,recovery=.14},
	},
	Mirage={
		routes={up="Launcher",down="Sweep",side="FeintStep",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Shuriken",
		-- The rising palm is covered by two shuriken thrown up after the body;
		-- the feint step leaves an afterimage where he stood.
		onRoute={Launcher="coverBlades",AirDrive="coverBlades"},
		-- Heavy after one clean strike: the palm that drives the opponent away
		-- (toward a wall when one is near) instead of the launcher.
		heavyAfterOne="CounterPalm",
		-- Body attack -> projectile cover: a clean string ends in Shadow Shuriken.
		stringCancels={NeedleFan=true},
		blockCancels={Tool=true},
		readCounter="CounterPalm",
		-- Calm and deceptive: a slower approach that leaves an afterimage where
		-- he started, arrives a little aside, and can be aborted (guard or dodge).
		reengage={name="mirage",speed=.8,arrive=3.8,angle=18,afterimage=true,feint=true,chase=.34,recovery=.2},
	},
	GentleFist={
		routes={up="Launcher",down="Sweep",side="CircleStep",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Kunai",
		-- Every Gentle Fist route closes chakra points; the low routes (the sweep
		-- and the descending air palm) close two.
		onRoute={Sweep="tenketsu",AirSpike="tenketsu"},
		-- Heavy after a single clean palm: a twin-palm thrust that drives the
		-- opponent away (into a wall when one is near) instead of the launcher.
		heavyAfterOne="PalmThrust",
		stringCancels={VacuumPalm=true},
		blockCancels={},
		-- After Rotation repels an attack, the next press is the palm thrust.
		readCounter="PalmThrust",
		-- Compact and direct: straight down the centre line, tighter, and from
		-- closer than anyone else.
		reengage={name="palm",speed=1.02,arrive=2.9,angle=0,minRange=5,chase=.3,recovery=.18},
	},
	Lion={
		-- Out of a full sprint: the flying kick (Brawler running taijutsu).
		runStrike="FlyingKick",
		routes={up="LionKick",down="Sweep",side="VaultKick",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Shuriken",
		-- The rising kick is followed into the air at once (Shadow of the
		-- Dancing Leaf); a heavy there is the Lion Combo.
		onRoute={LionKick="shadowLeaf"},
		heavyAfterOne="KneeStrike",
		stringCancels={Chidori=true},
		blockCancels={},
		-- Explosive and committed: fast, his line is fixed almost at once and aims
		-- through the body (a side-step makes him overshoot), the arrival strike
		-- hits harder, an unanswered arrival recovers longest.
		reengage={name="lion",speed=1.15,arrive=2.8,angle=0,commit=.06,past=2.6,dashDamage=1.15,chase=.28,recovery=.3},
	},
	Sand={
		-- (Stage 6) away: the low wave; sideways: the sand glide.
		routes={up="SandPillar",down="SandLowWave",side="SandGlide"},
		-- A controller, not a rushdown: the re-engage is a glide on the sand that
		-- stops at lash range (the arrival strike is a lash), slower than a dash.
		reengage={name="sand",speed=.85,arrive=7.5,angle=0,minRange=11,chase=.3,recovery=.22},
		-- One lash, then the pillar: sand erupts under the opponent.
		heavyAfterOne="SandFist",
		stringCancels={SandCoffin=true},
		blockCancels={Tool=true},
	},
	-- Rock Lee (stress-test wave, DEC-015): kicks all the way, no blade, so no
	-- disengage. Toward after two hits: the Leaf Rising Wind, followed into the
	-- air at once (the shared Shadow of the Dancing Leaf; Sasuke copied it from
	-- him); a heavy up there is his own finisher (airFinisher) instead of the
	-- Lion Combo. Away: the Leaf Hurricane, a low spinning kick that keeps the
	-- string going instead of ending it. Sideways: the Leaf Whirlwind, a wide
	-- spinning kick that catches a side step instead of taking an angle.
	Leaf={
		-- Out of a full sprint: the flying kick (Brawler running taijutsu).
		runStrike="FlyingKick",
		routes={up="LeafRising",down="LeafHurricane",side="LeafWhirlwind",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		onRoute={LeafRising="shadowLeaf"},
		heavyAfterOne="KneeStrike",
		stringCancels={LeafGreatWhirlwind=true},
		blockCancels={},
		--   airFinisher   the heavy inside the Shadow of the Dancing Leaf window
		--                 (Brawler.airFinisher): name (the client clip), cue,
		--                 event, damage, impulse, reaction, stun; healthCost is
		--                 paid from his own health (never to a KO) and refused
		--                 at or under minHealth (then `fallback`); `awakened`
		--                 replaces it, free, while the awakening burns.
		-- Primary Lotus: the body driven head first into the floor. In the Fifth
		-- Gate, the Hidden Lotus: harder, free, and the body bounces back up for
		-- one more strike.
		airFinisher={name="PrimaryLotus",cue="PRIMARY LOTUS",event="PrimaryLotus",damage=22,impulse=Vector3.new(0,-96,6),healthCost=10,minHealth=26,
			fallback={name="LeafHeel",cue="LEAF HEEL • NO STRENGTH LEFT FOR THE LOTUS",event="LeafHeel",damage=14},
			awakened={name="HiddenLotus",cue="FIFTH GATE • HIDDEN LOTUS",event="HiddenLotus",damage=26,reaction="Spiked",impulse=Vector3.new(0,-104,4),stun=.9}},
		-- (25/12, François, on the fight in the air: « plusieurs plongeons vers le sol » are not coherent; « pour Lee ça peut être
		-- intéressant mais il faut qu'il prenne l'adversaire avec lui et lui fasse cogner ») The heavy that ends his air string takes
		-- hold of the body and goes down with it: the floor is the blow (Server/Brawler.carry). He is the only one who comes down
		-- with a slam: the seven others send the body down and stay up there.
		--   grip   how far ahead of him he holds it (studs, root to root)
		--   hang   the moment the two of them tip over, up there, before they go down (seconds)
		--   first  the share of the damage the hold does; the floor does the rest
		--   skid   the speed it leaves him with, along the floor
		--   as     his finishers do not hold him the same way: he is on top of him, both hands at his collar; in the gate, a fist up
		--          that comes down with the floor (their clips, tools/blender/p11_poses.py)
		--   strikes  and one is no hold at all: no strength left for it, a heel sends the body down and he stays up there
		airCarry={grip=1.7,hang=.26,first=.25,skid=13,as={PrimaryLotus="SlamOver",HiddenLotus="SlamFist"},strikes={LeafHeel=true}},
		-- Relentless: the fastest re-entry of all, straight down the line, from
		-- closer than most, and the shortest recovery after an arrival.
		reengage={name="leaf",speed=1.4,arrive=3,angle=0,minRange=6,chase=.24,recovery=.16},
	},
	-- Naruto (roster wave, several bodies): his routes are carried out by his
	-- shadow clones (Server/Bodies).
	--   proxy[move]   a strike another body carries out: `move` with a free
	--                 `body` of that kind; with none, a route that may `summon`
	--                 one pays its cost; in the awakening its `awake` form;
	--                 otherwise `solo`. Attacks[move].proxy: where it stands.
	-- The third hit comes from a clone already out, from behind the opponent
	-- (no clone: his own push kick). Toward: the Uzumaki Barrage (a clone
	-- kicks the body up under it, two more keep it there; E, then heavy in the
	-- air is NARUTO RENDAN). Away: a tackle into the legs (his own). Sideways:
	-- a clone strikes from the flank the stick points at, the string goes on.
	Legion={
		routes={up="UzumakiKick",down="Tackle",side="MirrorClone",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Kunai",
		onRoute={UzumakiKick="uzumaki"},
		heavyAfterOne="Headbutt",
		-- Out of a full run, the heavy: he dives head first into the body.
		runStrike="HeadDive",
		-- The air string's heavy: two clones drive the body down (Legion.airDrive).
		airCloneDrive=true,
		stringCancels={CloneRasengan=true},
		blockCancels={},
		proxy={
			Light3={move="CloneKick",body="clone"},
			UzumakiKick={move="UzumakiKick",body="clone",summon=true,solo="Launcher",awake="ClawRise"},
			MirrorClone={move="MirrorClone",body="clone",summon=true,solo="Light2",awake="ClawSwipe"},
		},
		-- (É7: his strikes hit at × 0.82 now; his signature finisher keeps its weight)
		airFinisher={name="NarutoRendan",cue="NARUTO UZUMAKI RENDAN",event="NarutoRendan",damage=21,impulse=Vector3.new(0,-92,8)},
		-- Unpredictable: a quick re-entry on an angle whose side does not simply
		-- alternate (shuffle), and a clone out on a flank rushes the other side.
		reengage={name="legion",speed=1.2,arrive=3.2,angle=30,shuffle=true,chase=.28,recovery=.22},
	},
	-- Temari (roster wave): the fan strikes make distance. Toward after two
	-- hits: the Updraft, a scoop into a column of rising air (onRoute "updraft",
	-- Gale.updraft): the body comes down slowly, in reach of the wind, not of a
	-- chase. Away: the closed fan slammed down. Sideways after one: a full turn,
	-- the gust throws the body aside (Attacks lateral). In the air, the drive
	-- and the Fan Dive; no switch (she does not vault over anyone).
	--   reengage.reposition  the wind step (Gale.reposition): E outside a chase
	--                        window takes her back to `keep` studs (out at an
	--                        `angle` when close, in when far, aside at range),
	--                        never into melee.
	Gale={
		routes={up="Updraft",down="FanSlam",side="FanPirouette",airUp="AirDrive",airDown="FanDive"},
		onRoute={Updraft="updraft"},
		heavyAfterOne="FanBackhand",
		stringCancels={Kamaitachi=true},
		blockCancels={Tool=true},
		reengage={name="gale",reposition=true,keep=17,speed=1.0,reach=22,angle=30,side=10,chase=.26,recovery=.16},
	},
	-- Roster 20 breadth pass (Tier A on the shared grammar).
	Lavender={
		routes={up="Launcher",down="Sweep",side="CircleStep",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Kunai",
		onRoute={Sweep="tenketsu",AirSpike="tenketsu"},
		heavyAfterOne="PalmThrust",
		stringCancels={VacuumPalm=true},
		blockCancels={},
		-- Gentle and close: down the line, slower than Neji, from very near.
		reengage={name="palm",speed=.95,arrive=2.8,angle=0,minRange=5,chase=.3,recovery=.2},
	},
	Copycat={
		routes={up="Launcher",down="Sweep",side="FeintStep",airUp="AirDrive",airDown="AirSpike",airSide="AirSwitch"},
		disengage="Kunai",
		heavyAfterOne="KneeStrike",
		stringCancels={LightningBlade=true},
		blockCancels={Tool=true},
		-- Measured: a quick re-entry a little off the line.
		reengage={name="copy",speed=1.1,arrive=3.2,angle=20,chase=.28,recovery=.2},
	},
}
-- Roster 20 batches keep their move graphs in their own data modules.
for _,wave in {require(script.Parent.Wave1),require(script.Parent.Wave2),require(script.Parent.Wave3),require(script.Parent.Wave4)} do
	for id,graph in wave.graphs or {} do Graphs[id]=graph end
end
return Graphs
