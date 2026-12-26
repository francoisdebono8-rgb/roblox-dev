local Fighters = {
	Flashstep = {
		Name = "Minato", FullName = "Minato Namikaze", Age = 13, Title = "THE FAST PRODIGY", Color = { 82, 177, 244 },
		Routes = "rising: a kick that seals the body (2 follows it up)  ·  low: spinning leg sweep (plants a marked kunai)  ·  around: angle step  ·  air: push kick (drive) / axe kick (spike) / flash switch",
		Description = "Decision speed. Kunai placement, angle changes and an unfinished teleport seal.",
		Health = 125, Chakra = 110, ChakraRegen = 8, Speed = 19.5, SprintScale = 1.12, JumpScale = 1.1, AirControlScale = 1.15, AccelerationScale = 1.15,
		CombatTravel = 1.18, CombatDamage = 1.0, DashScale = 1.15, GuardStrength = 0.10, PreferredRange = 6,
		ComboToolCancel = true, CombatStyle = "Angles", Tool = "Kunai",
		-- Shared ninja tools: everyone throws; mastery changes what a throw does.
		-- Minato: one fast kunai, the quickest recovery (the seals are his art).
		ToolMastery = { Kind = "kunai", Count = 1, Speed = 96, Damage = 3, Recover = .55 },
		-- (06/11) Unreadable: too fast for ordinary eyes (Shared/Sight); the
		-- Sharingan reads him.
		-- Awakening: the Yellow Flash. Relocations chain: every Flying Thunder God
		-- leaves a seal where he stood (FlashWake), a body he launched or knocked
		-- away is a destination by itself (FlashPursuit), the arrival stays open
		-- longer; faster legs and techniques back almost at once.
		Awakening = { Name = "YELLOW FLASH", Unreadable = true, Speed = 1.18, Regen = 1.5, Cooldown = 0.4, FlashWake = true, FlashPursuit = true, Arrival = 0.8, Color = { 255, 214, 92 } },
		AttackProfile = {
			-- (25/12, the rhythm of Lion's string, DEC-070) The quickest of the eight: two cuts and a
			-- palm on one breath, then the drawn one. Each holds until the next; the last can be guarded.
			Light1={startup=.9,active=1.08,recovery=.9,travel=1.08,angle=.24,kind="slash",stun=.57,damage=1.21,zone="head",side=-1},
			Light2={startup=1.1,recovery=.9,travel=1.12,angle=-.3,kind="slash",stun=.53,damage=1.21,side=1},
			Light4={startup=1.11,active=1.08,recovery=.9,travel=1.08,angle=.24,kind="slash",stun=.64,damage=1.21,side=-1},
			Light3={startup=1.75,recovery=.88,travel=1.2,angle=.36,impulseZ=52,damage=1.32,kind="knee",side=-1},Launcher={startup=1,travel=1.16,impulseY=62},
			DashAttack={startup=1.5,travel=1.16,angle=-.18},Air1={startup=1.125,angle=.24,damage=1.15},Air2={startup=1.667,angle=-.3,damage=1.15},Slam={startup=1.267,recovery=.86},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=1.875},AirSpike={startup=1.778},AirSwitch={startup=1.2},AirFlip={startup=1.118},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			Sweep={startup=1.333},AngleStep={startup=1.625},KneeStrike={startup=1.625},Throw={startup=1.667},ThrowUp={startup=1.667},
		},
		Skin = { 225, 196, 166 }, Hair = { 225, 228, 212 }, Outfit = { 45, 104, 156 },
		Techniques = {
			-- Thrown while running: the seal travels as a real kunai and can be
			-- reached mid-flight by Flying Thunder God.
			{ Id = "MarkedBlade", Name = "Marked Kunai", Mobile = true, Throw = "MarkedKunai", Cost = 10, Channel = 0.12, Active = 0.02, Recovery = 0, Cooldown = 2.2, Interruptible = true, Range = 66, Damage = 6, Hint = "Plants a seal (two held at most) • a hit seals the body" },
			{ Id = "LightningStrike", Name = "Lightning Strike", Family = "Teleport", To = "Behind", Distance = 3.2, Move = "DashAttack", Cost = 16, Channel = 0.04, Active = 0.02, Recovery = 0.12, Cooldown = 3.4, Interruptible = true, Range = 26, Damage = 12, Invuln = 0.14, Kind = "flash", Hint = "A shunshin through the body with one kunai cut • the fastest blow of the game" },
			{ Id = "Flashstep", Name = "Flying Thunder God", Cost = 16, Channel = 0.06, Active = 0.04, Recovery = 0.2, Cooldown = 6, Interruptible = true, Flow = true, Range = 90, Requires = "Anchor", Prototype = true, Hint = "Prototype: to one seal (the last planted), 6 s to recharge • no strike of its own" },
			-- Thrown off the kunai's edge on the run: cuts enemy blades out of its
			-- lane; a body it cuts is thrown a step sideways with a short wind seal
			-- (Flying Thunder God lands beside it). Techniques.WindCut.
			{ Id = "WindCut", Name = "Wind Cut", Element = "Wind", Mobile = true, Throw = "Kunai", Cost = 14, Channel = 0.16, Active = 0.02, Recovery = 0, Cooldown = 3.2, Interruptible = true, Range = 40, Speed = 104, Damage = 6, Hint = "Thrown on the run • cuts blades in its lane • a cut body is marked: the Flying Thunder God lands beside it" },
		},
	},
	Mirage = {
		Name = "Itachi", FullName = "Itachi Uchiha", Age = 13, Title = "THE SHARINGAN PRODIGY", Color = { 222, 70, 80 },
		Routes = "rising: palm (shuriken cover the climb)  ·  low: reaping sweep  ·  around: feint step (an afterimage stays)  ·  air: side kick (drive) / hammer drop (spike) / hook switch",
		Description = "Sharingan already awakened. Reads, precise shuriken, deception and Katon fire.",
		Health = 136, Chakra = 125, ChakraRegen = 8.6, Speed = 18.5, SprintScale = 1.0, JumpScale = 0.98, AirControlScale = 0.95, AccelerationScale = 0.98,
		CombatTravel = 0.98, CombatDamage = 1.22, DashScale = 0.8, StrikeTurnScale = 1.1, GuardStrength = 0.08, PreferredRange = 10,
		-- The Sharingan (three tomoe at 13): it sees strikes coming. Wider parry
		-- and perfect-dodge windows, each successful one opens a counter, and a
		-- raised guard tracks a teleport instead of being crossed up.
		Sharingan = { ParryWindow = 0.3, PerfectDodge = 0.22, Counter = 0.9 },
		ComboToolCancel = true, CombatStyle = "Control", Tool = "Shuriken",
		-- Itachi: a pair of shuriken; side + tool is Shuriken Geometry (a wide
		-- blade struck by a second one, redirected into the flank); his blades
		-- ricochet off walls and cover once; in the air he fans three down.
		ToolMastery = { Kind = "shuriken", Count = 2, Speed = 84, Damage = 2, Recover = .75, Geometry = true, Ricochet = true, AirSpread = 3 },
		-- Awakening: Sharingan focus. His raised guard reads (any frontal blow
		-- that meets it is parried and read: he slips aside, it bites the
		-- afterimage), every swing that misses close to him is read
		-- (WhiffRead, studs), cheaper and faster jutsu.
		-- (Stage 6, 13:42 decision) His Mangekyō at 13: entering the awakening, the
		-- Tsukuyomi holds the body in front of him 1.5 s (once a fight, as the awakening).
		Awakening = { Name = "SHARINGAN FOCUS", Speed = 1.06, Regen = 1.4, Cooldown = 0.6, CostScale = 0.6, Windows = 1.5, GuardRead = true, WhiffRead = 9, Tsukuyomi = 1.5, Color = { 230, 40, 50 } },
		AttackProfile = {
			-- (25/12, DEC-070) The slowest hands, never a wasted one: even, unhurried, a long last kick.
			Light1={startup=1.15,active=1.33,recovery=.9,travel=.92,range=6.6,stun=.74,damage=1.38,side=1},
			Light2={startup=1.6,active=1.33,recovery=.88,travel=.9,range=7,chainTool=true,kind="palm",stun=.78,damage=1.38,side=-1},
			Light4={startup=2,active=1.33,recovery=.9,travel=.92,range=6.6,stun=.87,damage=1.38,side=-1},
			Light3={startup=2.5,active=1.1,recovery=1.0,travel=.86,impulseZ=60,kind="palm",damage=1.49,side=-1},
			-- (26/12) a hand laid on his head: he folds up where he stands, he is not sent off
			Heavy={startup=.98,recovery=1.02,travel=.9,impulseY=6,impulseZ=12},
			-- (07/11, Studio + gate: the body flew off at ~23 studs/s and the E chase,
			-- ending where it was, came up 5 studs short: both air strikes missed)
			Launcher={startup=1.235,travel=.86,impulseY=53,impulseZ=10},DashAttack={startup=1.7,travel=.92},
			Air1={startup=1.375,travel=.9,damage=1.15},Air2={startup=1.889,travel=.88,damage=1.15},Slam={startup=1.533,recovery=1.0},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.25},AirSpike={startup=2.444},AirSwitch={startup=1.4},AirFlip={startup=1.176},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			Sweep={startup=1.5},FeintStep={startup=1.5},CounterPalm={startup=2},Throw={startup=1.667},ThrowUp={startup=1.667},
		},
		Skin = { 197, 164, 143 }, Hair = { 30, 31, 43 }, Outfit = { 69, 49, 66 },
		Techniques = {
			{ Id = "NeedleFan", Name = "Shadow Shuriken", Cost = 18, Channel = 0.26, Active = 0.08, Recovery = 0.26, Cooldown = 3.6, Interruptible = true, Flow = true, Range = 56, Damage = 2, Hint = "Five blades, then two hidden ones aimed at the dodge" },
			-- Lane: where it passes the opponent the ground burns (Elements.burnLane).
			{ Id = "FireBloom", Name = "Great Fireball", Element = "Fire", Cost = 26, Channel = 0.3, Active = 0.42, Recovery = 0.36, Cooldown = 5.5, Interruptible = true, Feintable = true, Range = 76, Speed = 50, Radius = 2.6, Growth = 1.8, Damage = 16, Lane = true, Hint = "Where it passes him the ground burns: a lane that cuts his path" },
			-- His image stays where he stood and he withdraws behind it, on the
			-- opponent's line of sight: a swing that reaches the image is caught
			-- (Techniques.MirageCast / whiffRead).
			{ Id = "MirageCast", Name = "Genjutsu: Mirage", Cost = 26, Channel = 0.42, Active = 0.06, Recovery = 0.2, Cooldown = 7, Interruptible = true, Flow = true, Range = 23, Requires = "Target", Hint = "His image stays, he withdraws behind it • a swing at the image is caught • trust the body" },
			{ Id = "Read", Name = "Sharingan Read", Cost = 14, Channel = 0.1, Active = 1.0, Recovery = 0.2, Cooldown = 3.6, Interruptible = false, Range = 10, Hint = "Read one frontal strike: he slips aside, it bites the afterimage • strike in the stance = instant counter" },
		},
	},
	-- Third prototype: the Hyuga genius at the Chunin Exam finals. Pure taijutsu
	-- with a different engine: palms that attack chakra, not health alone.
	GentleFist = {
		Name = "Neji", FullName = "Neji Hyuga", Age = 13, Title = "THE HYUGA GENIUS", Color = { 176, 196, 255 },
		Routes = "rising: palm heel under the chin  ·  low: rotation sweep (closes two points)  ·  around: circular step onto a chakra point  ·  air: twin palms (drive) / descending palm (spike) / spinning palm (switch)",
		Description = "Byakugan and the Gentle Fist. Palms that close chakra points, a perfect rotation defence.",
		Health = 142, Chakra = 115, ChakraRegen = 7.6, Speed = 19, SprintScale = 1.0, JumpScale = 0.98, AirControlScale = 0.95, AccelerationScale = 1.02,
		CombatTravel = 1.05, CombatDamage = 1.38, DashScale = 1.1, GuardStrength = 0.12, PreferredRange = 5,
		ComboToolCancel = true, CombatStyle = "GentleFist", Tool = "Kunai",
		-- Neji: standard kunai, secondary to the Gentle Fist.
		ToolMastery = { Kind = "kunai", Count = 1, Speed = 86, Damage = 3, Recover = .85 },
		-- Awakening: Byakugan full field. No blind spot; he sees the whole network:
		-- a clean palm closes two chakra points (Points) and a palm that breaks a
		-- jutsu being moulded seals the techniques (ChannelCut, s); palms drain more.
		Awakening = { Name = "BYAKUGAN FULL FIELD", Speed = 1.08, Damage = 1.06, Regen = 1.5, Cooldown = 0.6, NoBlindSpot = true, Drain = 2, Points = 2, ChannelCut = 1.5, Color = { 200, 214, 255 } },
		-- Byakugan: near-360-degree sight. His guard covers every side except a
		-- narrow blind spot straight behind, and genjutsu decoys do not fool him.
		Byakugan = { BlindSpot = 0.9 },
		-- Gentle Fist: every palm drains chakra (even through a guard) and a clean
		-- one closes a chakra point, slowing the victim's chakra recovery.
		GentleFist = { Drain = 6, GuardDrain = 3, RegenCut = 0.15, MaxPoints = 4, Duration = 5 },
		AttackProfile = {
			-- (25/12, DEC-070) A metronome: three taps on the same beat, then the open palm.
			Light1={startup=1.1,active=1.17,recovery=.9,travel=1.0,range=6.4,kind="tenketsu",zone="body",stun=.61,damage=1.32,side=1},
			Light2={startup=1.2,active=1.17,recovery=.9,travel=1.0,range=6.6,kind="tenketsu",stun=.61,damage=1.32,side=-1},
			Light4={startup=1.33,active=1.17,recovery=.9,travel=1.0,range=6.4,kind="tenketsu",zone="body",stun=.68,damage=1.32,side=1},
			Light3={startup=1.83,recovery=.96,travel=1.05,impulseZ=54,kind="palm",damage=1.43},PalmThrust={startup=1.75,damage=1.38,side=-1},Heavy={startup=1.02,recovery=1.0,kind="palm"},
			Launcher={startup=1.176,travel=.95,impulseY=56},DashAttack={startup=1.6,travel=1.02},
			Air1={startup=1.25,damage=1.15},Air2={startup=1.667,damage=1.15},Slam={startup=1.333},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.25},AirSpike={startup=2},AirSwitch={startup=1.4},AirFlip={startup=1.353},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			Sweep={startup=1.5},CircleStep={startup=1.667},Throw={startup=1.667},ThrowUp={startup=1.667},
		},
		Skin = { 228, 202, 178 }, Hair = { 52, 36, 30 }, Outfit = { 226, 220, 206 },
		Techniques = {
			{ Id = "VacuumPalm", Name = "Vacuum Palm", Cost = 14, Channel = 0.18, Active = 0.06, Recovery = 0.26, Cooldown = 2.8, Interruptible = true, Flow = true, Range = 32, Speed = 96, Damage = 7, Hint = "Air-pressure palm • pushes into walls • ends a clean string" },
			{ Id = "SixtyFourPalms", Name = "64 Palms", Cost = 30, Channel = 0.22, Active = 0.12, Recovery = 0.4, Cooldown = 10, Interruptible = true, Range = 5, Damage = 3, Hint = "Point blank • each closed point adds palms and seal time • four closed: the guard collapses" },
			{ Id = "Rotation", Name = "Rotation", Cost = 24, Channel = 0.04, Active = 0.55, Recovery = 0.24, Cooldown = 6, Interruptible = false, Range = 7, Damage = 6, Hint = "Spinning dome • repels strikes and blades • counter after" },
			{ Id = "ByakuganSight", Name = "Byakugan: Perception", Family = "Buff", Time = 5, Kind = "byakugan", Reveal = true, ParryScale = 1.5, Cost = 14, Channel = 0.12, Active = 0.04, Recovery = 0.12, Cooldown = 10, Interruptible = true, Hint = "5 s: clones and illusions shown, a wider parry" },
		},
	},
	-- Fourth playable prototype: Sasuke at the Chunin Exam (12). Faster and
	-- more aggressive than his brother, a kicking taijutsu base, fire, wire and
	-- the Chidori he has just learned: one opening becomes a mobile assault,
	-- but every big commitment can be punished.
	Lion = {
		Name = "Sasuke", FullName = "Sasuke Uchiha", Age = 12, Title = "THE ROOKIE OF THE YEAR", Color = { 92, 132, 255 },
		Routes = "rising: a kick into Shadow of the Dancing Leaf (heavy in the air: LION COMBO)  ·  low: kick sweep  ·  around: vault over into a back kick  ·  air: drive / axe kick (spike) / switch",
		Description = "Pressure. Kicks, wire and fire. A launcher he follows into the air and a Chidori that ends everything — or him.",
		Health = 136, Chakra = 105, ChakraRegen = 7.5, Speed = 19, SprintScale = 1.1, JumpScale = 1.15, AirControlScale = 1.15, AccelerationScale = 1.12,
		CombatTravel = 1.12, CombatDamage = 1.28, DashScale = 1.08, GuardStrength = 0.08, PreferredRange = 6,
		ComboToolCancel = true, CombatStyle = "Lion", Tool = "Shuriken",
		-- Aggressive shuriken use: a fast pair and a short recovery.
		ToolMastery = { Kind = "shuriken", Count = 2, Speed = 92, Damage = 2, Recover = .6 },
		-- Two-tomoe Sharingan: smaller windows than Itachi's, the same idea.
		Sharingan = { ParryWindow = 0.24, PerfectDodge = 0.18, Counter = 0.7 },
		-- The cursed seal: faster and harder, but it eats his body while it burns.
		-- His kicks do not let go (Extension: the third kick and the air drive
		-- stagger instead of knocking away, the string stays open), every
		-- launcher becomes the Dancing Leaf (CursedLeaf), the drain doubles when
		-- he stops landing blows (Hunger) and pauses after each one (Feed, s),
		-- and the cursed body takes more (Vulnerability).
		-- (26/12, BAL-002) the mark cost him more than it gave: 9 % of his life a round
		Awakening = { Name = "CURSE MARK", Speed = 1.15, Damage = 1.12, Regen = 1.3, Cooldown = 0.6, HealthDrain = 1, Hunger = 2, Feed = 0.6, Vulnerability = 0.12, Extension = true, CursedLeaf = true, Color = { 120, 60, 200 } },
		-- (24/12, François: « un moteur de combat jouissif, des animations jouissives aussi »;
		-- measured) Hammered, his four blows landed at .08, .27, .43 and .65 s: the wind-ups
		-- drawn up to twice too fast, the follow-through never seen, and whoever held his
		-- guard was out of the string after the first blow. Now each blow has the time to be
		-- read (.10, .38, .66, 1.04 s: close to the speed the clips were animated at), it
		-- holds the body until the next one (stun), it hits harder, and only the finisher,
		-- wound up longer, can still be guarded. The model for the seven others once he likes it.
		AttackProfile = {
			ChidoriThrust={startup=3},
			Light1={startup=1.15,active=1.33,stun=.7,damage=1.32,side=1},
			Light2={startup=1.3,active=1.25,stun=.66,damage=1.32,range=6.6,kind="strike",zone="head",side=-1},
			Light4={startup=1.25,active=1.33,stun=.72,damage=1.32,kind="kick",zone="chin",side=-1},
			Light3={startup=1.8,active=1.15,recovery=1.05,impulseZ=62,range=6.8,damage=1.38,side=1},
			DashAttack={startup=1.6,active=1.05,travel=1.1,stun=.6,damage=1.15},
			Air1={startup=1.375,active=1.2,damage=1.15},Air2={startup=1.444,active=1.15,damage=1.15},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.25},AirSpike={startup=2},AirSwitch={startup=1.6},Slam={startup=1.333},AirFlip={startup=1.235},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			LionKick={startup=1.333},Sweep={startup=1.583},VaultKick={startup=1.667},KneeStrike={startup=1.875},FlyingKick={startup=1.6},Throw={startup=1.667},ThrowUp={startup=1.667},
		},
		Skin = { 236, 210, 190 }, Hair = { 24, 26, 40 }, Outfit = { 34, 40, 72 },
		Techniques = {
			{ Id = "PhoenixFlower", Name = "Phoenix Flower", Element = "Fire", Cost = 20, Channel = 0.28, Active = 0.32, Recovery = 0.3, Cooldown = 5, Interruptible = true, Range = 56, Speed = 72, Damage = 4, HiddenBlades = true, Hint = "Flames with two shuriken hidden inside" },
			{ Id = "Chidori", Name = "Chidori", Element = "Lightning", Cost = 34, Channel = 0.62, Active = 0.05, Recovery = 0.1, Cooldown = 9, Interruptible = true, Range = 20, Damage = 22,
				-- (Embodiment) Formed, the Chidori stays in the hand: he runs,
				-- jumps or climbs with it and his next strike releases it (a
				-- thrust, a drop out of the air, a dive off a wall). Held, it
				-- drains; a blow taken or a guard puts it out.
				-- (05/11, B1 lot 3: his signature is verticality) Out of a
				-- jump or off a wall the strike is the dive: the lightning
				-- hand first, straight at him (the wall dive's lunge), into
				-- the floor (Dive: the ground takes it, hit or miss).
				State = { Time = 2.6, Drain = 6, Strike = "ChidoriThrust", Air = "WallDive", Wall = "WallDive", AirVariant = "ChidoriDive", WallVariant = "ChidoriDive", Dive = true,
					Teach = "JUMP, THEN ATTACK: DIVE", Damage = 22, World = { contact = "energy", element = "lightning" }, Style = "chidori", Name = "Chidori" },
				Hint = "Form it, move with it, then strike • a miss leaves him open" },
			{ Id = "WireTrap", Name = "Wire Trap", Cost = 18, Channel = 0.18, Active = 0.08, Recovery = 0.3, Cooldown = 6, Interruptible = true, Range = 34, Damage = 3, Hint = "A wired shuriken binds • then a Katon (1 or 4) runs the wire: Dragon Flame" },
			{ Id = "FireBloom", Name = "Great Fireball", Element = "Fire", Cost = 24, Channel = 0.32, Active = 0.4, Recovery = 0.36, Cooldown = 5.5, Interruptible = true, Feintable = true, Range = 70, Speed = 64, Radius = 2, Growth = 1.6, Damage = 15,
				-- (Reference quality) Tap: the quick breath. Held: he keeps drawing
				-- in for up to Time more seconds (Cost chakra over it) and the ball
				-- grows (Radius), hits harder (Damage), flies slower (Speed) and
				-- throws the body down. From the air it goes down onto him and the
				-- recoil holds him up.
				Hold = { Time = 0.9, Cost = 10, Radius = 1.8, Damage = 1.5, Speed = 0.8 },
				Hint = "Hold to grow it • from the air it goes down • on a wired opponent: Dragon Flame" },
		},
	},
	-- Fourth prototype: Gaara at the Chunin Exam (12). A slow, patient
	-- controller: the sand blocks for him, strikes at range and binds.
	Sand = {
		Name = "Gaara", FullName = "Gaara of the Sand", Age = 12, Title = "THE SAND PRODIGY", Color = { 222, 176, 112 },
		Description = "The sand fights for him: an automatic shield, long sand lashes and a coffin that binds. Slow, patient, crushing.",
		Health = 130, Chakra = 130, ChakraRegen = 7, Speed = 16.5, SprintScale = 0.85, JumpScale = 0.9, AirControlScale = 0.85, AccelerationScale = 0.85,
		CombatTravel = 0.2, CombatDamage = 0.8, DashScale = 1, GuardStrength = 0.1, PreferredRange = 11,
		ComboToolCancel = true, CombatStyle = "Sand", Tool = "Sand",
		-- Sand shield: while charged it stops hits by itself (not while he is
		-- attacking or already hurt). A heavy blow, a third string hit or a
		-- Rasengan breaks it outright; charges come back one at a time.
		-- Cover: the cosine past which the sand no longer reaches (-0.4: it
		-- covers ~130 degrees either side of his facing, never his back).
		SandShield = { Charges = 3, Regen = 7.5, Break = 13, Cover = -0.4 }, -- (25/12: a charge back every 3.5 s, he lost half of what the others lose)
		-- His heavy is not a punch: sand erupts under the opponent at range.
		-- (Stage 6) △ is the sand hand (no launch: hammering it no longer juggles);
		-- the pillar is only toward + □ in a string.
		HeavyMove = "SandHand", LauncherMove = "SandFist", AirHeavy = "Slam",
		-- Dodge: a sand body-flicker (instant reposition) instead of a roll.
		SandFlicker = { Distance = 12 },
		Awakening = { Name = "SHUKAKU'S SAND", Speed = 1.12, Damage = 1.12, Regen = 1.6, Cooldown = 0.5, ShieldRegen = 2, Color = { 222, 176, 112 } },
		AttackProfile = {
			-- Sand lashes: long, narrow volumes in front of him.
			-- Slower than a fist, long to recover and light: the reach is paid for
			-- (pokes that set up the pillar and the coffin, not a damage string).
			-- (Studio soaks: lashes out on nearly a fist's startup let him out-hit
			-- Lee both ways; the reach is now read before it lands and a whiff is
			-- punished — slow, oppressive at his range, punishable when bypassed.)
			Light1={startup=1.8,recovery=1.45,travel=.25,range=8.5,depth=7.5,offset=4.3,width=3.4,damage=1.19,stun=.7,side=-1},Light2={startup=1.8,recovery=1.45,travel=.25,range=8.5,depth=7.5,offset=4.3,width=3.4,damage=.74,stun=.66,side=-1},
			-- (25/12, DEC-070: each lash holds until the next, the last can be guarded)
			Light4={startup=1.8,recovery=1.45,travel=.25,range=8.5,depth=7.5,offset=4.3,width=3.4,damage=1.19,stun=.72,zone="chin",side=-1},
			Light3={startup=2.2,recovery=1.5,travel=.25,range=9,depth=8,offset=4.5,width=4.2,impulseZ=56,damage=.74},DashAttack={startup=1.7,travel=.8,range=8.5},
			Air1={startup=1.75,range=8,damage=1.15},Air2={startup=1.889,range=8,damage=1.15},Slam={startup=1.6},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			SandLowWave={startup=1.25},SandGlide={startup=1.417},Throw={startup=1.667},ThrowUp={startup=1.667},
			-- (his feet do not move: what the others do in two steps, the sand does for him; it holds the body away from him)
			Grab={range=6.4,depth=4.4,offset=3.8,hold=4.6},
		},
		Skin = { 236, 214, 196 }, Hair = { 164, 42, 34 }, Outfit = { 52, 46, 52 },
		Techniques = {
			{ Id = "SandShuriken", Name = "Sand Shuriken", Cost = 16, Channel = 0.25, Active = 0.08, Recovery = 0.25, Cooldown = 3.5, Interruptible = true, Range = 38, Damage = 3, Hint = "Six hardened sand blades" },
			{ Id = "SandCoffin", Name = "Sand Coffin", Cost = 26, Channel = 0.35, Active = 0.1, Recovery = 0.35, Cooldown = 8, Interruptible = true, Range = 30, Speed = 46, Damage = 18, Hint = "A wave of sand binds, then crushes • substitution escapes" },
			{ Id = "DesertWave", Name = "Desert Wave", Element = "Earth", Cost = 22, Channel = 0.26, Active = 0.2, Recovery = 0.3, Cooldown = 6, Interruptible = true, Range = 12, Damage = 7, Hint = "A wall of sand throws close attackers away" },
			{ Id = "SandArmor", Name = "Sand Armor", Family = "Buff", Time = 6, Hits = 2, Kind = "sandarmor", Cost = 20, Channel = 0.2, Active = 0.05, Recovery = 0.2, Cooldown = 12, Interruptible = true, Hint = "Absorbs the next two blows for 6 s" },
		},
	},
	-- Stress-test fighter of the next wave (DEC-015): Rock Lee at the Chunin
	-- Exam preliminaries (13). Pure taijutsu: no ninjutsu, no genjutsu, no
	-- blade. Speed, kicks and pressure; the rising kick he follows into the air
	-- (the shared Shadow of the Dancing Leaf) ends in the Primary Lotus, paid
	-- with his own body; the Fifth Gate is his awakening. Sheet:
	-- docs/characters/ROCK_LEE.md (implementation state at its end).
	Leaf = {
		Name = "Rock Lee", FullName = "Rock Lee", Age = 13, Title = "THE TAIJUTSU PRODIGY", Color = { 64, 172, 84 },
		Routes = "rising: Leaf Rising Wind, a kick he follows into the air (heavy up there: PRIMARY LOTUS, paid in health)  ·  low: Leaf Hurricane, the string goes on  ·  around: Leaf Whirlwind, a wide spinning kick  ·  air: drive / axe kick (spike) / switch",
		Description = "No jutsu, no blade: taijutsu only. The fastest legs, kicks that never stop, a lotus paid with his own body, and the Fifth Gate.",
		Health = 140, Chakra = 100, ChakraRegen = 9.5, Speed = 20, SprintScale = 1.2, JumpScale = 1.15, AirControlScale = 1.12, AccelerationScale = 1.22,
		-- (Stage 6) His ground string is five hits (everyone else four).
		StringLength = 5,
		CombatTravel = 1.15, CombatDamage = 1.06, DashScale = 1.12, GuardStrength = 0.08, PreferredRange = 4.5,
		ComboToolCancel = false, CombatStyle = "Taijutsu", Tool = "Deflect",
		-- Heavy after two clean hits is the rising kick too (into the chase).
		LauncherMove = "LeafRising",
		-- Motion family (VelmoraMotionEngine.familyOf): Sasuke's kicks as the
		-- base, his own stance (one hand forward, one behind the back), intro,
		-- rising kick, low spin, lotuses; no hand weapon.
		Motion = { body = "Lion", weapons = "none", clips = "Leaf", intro = "Leaf", springy = true },
		-- No blade to throw: the tool button is a deflecting crescent kick
		-- (Techniques.deflectKick). Blades inside a frontal arc are kicked away,
		-- jutsu volumes are not; each deflection frees the next chakra dash.
		Deflect = { Radius = 6.5, Arc = 0.5, Reach = 24, Cooldown = 0.55, FreeRush = 0.6 },
		-- No kawarimi either (he cannot mould ninjutsu): the Rupture. Same key,
		-- charges and window as the substitution, but he stays where he is and a
		-- spinning kick throws a close attacker away (Combat:substitute "burst").
		Substitution = { Mode = "burst", Radius = 5.5, Damage = 4, Knockback = 40, Whiff = 0.3 },
		-- The Fifth Gate (the five gates he opened against Gaara): faster and
		-- harder, the lotus becomes the free Hidden Lotus, but the body burns
		-- (health drain, never to a KO).
		-- (Stage 6, 13:42 decision) The gates only in the awakening: the first
		-- opens at once, one more every 4 s up to the fifth (Gates); speed,
		-- damage and the health they cost grow with each.
		Awakening = { Name = "EIGHT GATES", Unreadable = true, Speed = 1.18, Damage = 1.1, Regen = 1.6, Cooldown = 0.5, HealthDrain = 2, Gates = { Step = 4, Max = 5 }, Duration = 22, Color = { 120, 230, 140 } },
		AttackProfile = {
			GreatWhirlwind={startup=2},
			-- (25/12, DEC-070) Five blows that come faster and faster, then the one he winds up for good.
			Light1={startup=1,active=1.25,recovery=.9,travel=1.1,stun=.65,damage=1.32,kind="palm",zone="body",side=1},
			Light2={startup=1.3,active=1.17,recovery=.9,range=6.6,kind="kick",stun=.61,damage=1.05,zone="belly",side=-1},
			Light4={startup=1.33,active=1.08,recovery=.9,travel=1.1,stun=.57,damage=1.32,kind="palm",zone="belly",side=1},
			Light5={startup=1.1,active=1.25,recovery=.9,range=6.6,kind="strike",stun=.8,damage=1.05,side=-1},
			Light3={startup=2.25,active=1.1,recovery=.95,impulseZ=62,range=6.8,damage=1.1,zone="head",side=-1},Heavy={startup=.9},
			DashAttack={startup=1.6,travel=1.15},Air1={startup=1.25,damage=1.15},Air2={startup=1.778,damage=1.15},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.125},AirSpike={startup=2},AirSwitch={startup=1.6},Slam={startup=1.333},AirFlip={startup=1.353},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			LeafRising={startup=1.462},LeafHurricane={startup=1.636},LeafWhirlwind={startup=1.583},KneeStrike={startup=1.875},FlyingKick={startup=1.6},Throw={startup=2.75},ThrowUp={startup=1.667},
		},
		Skin = { 238, 208, 180 }, Hair = { 16, 16, 20 }, Outfit = { 52, 140, 66 },
		Techniques = {
			-- Konoha Daisenpū: a spinning kick that crosses the gap. A taijutsu
			-- strike started by the jutsu pipeline (like the Chidori thrust).
			{ Id = "LeafGreatWhirlwind", Name = "Leaf Great Whirlwind", Cost = 10, Channel = 0.08, Active = 0.05, Recovery = 0.1, Cooldown = 2.6, Interruptible = true, Range = 15, Damage = 9, Hint = "A spinning kick across the gap • knocks away • E to chase • ends a clean string" },
			{ Id = "PrimaryLotus", Name = "Primary Lotus", Family = "Sequence", Opener = "Launcher", Cost = 18, Channel = 0.1, Active = 0.04, Recovery = 0.3, Cooldown = 9, Interruptible = true, Range = 13, Hint = "Seize, fly up, drive him head first into the floor • costs health" },
			{ Id = "RemoveWeights", Name = "Remove the Weights", Family = "Buff", Time = 8, Speed = 1.25, Kind = "weights", Unreadable = true, Cost = 10, Channel = 0.3, Active = 0.05, Recovery = 0.2, Cooldown = 16, Interruptible = true, Hint = "Speed + 25 % for 8 s" },
			{ Id = "DynamicEntry", Name = "Dynamic Entry", Family = "Teleport", To = "Aim", Distance = 24, Short = 3, Move = "FlyingKick", Cost = 14, Channel = 0.08, Active = 0.02, Recovery = 0.2, Cooldown = 5, Interruptible = true, Range = 26, Damage = 13, Kind = "leaf", Hint = "The flying kick from across the field" },
		},
	},
	-- Roster wave (several bodies, hook H12): Naruto in Part I, from the Chunin
	-- Exam to the Valley of the End (13). Shadow clones (two at most) that carry
	-- his routes and are dispelled by one blow, a Rasengan he can only shape
	-- with a clone, the largest reserve; the Nine-Tails chakra takes the clones
	-- away. Server kit: Server/Bodies (the bodies), Server/Legion (his rules).
	-- Sheet: docs/characters/NARUTO.md.
	Legion = {
		Name = "Naruto", FullName = "Naruto Uzumaki", Age = 13, Title = "THE NUMBER ONE SURPRISE", Color = { 255, 140, 40 },
		Routes = "third hit: a clone kicks from behind  ·  rising: Uzumaki Barrage, clones kick him up (chase, then heavy: NARUTO RENDAN)  ·  low: tackle into the legs  ·  around: a clone strikes from his side  ·  air: drive / axe kick (spike) / switch  ·  chakra + tool: the kunai turns into a clone",
		Description = "Shadow clones that carry his routes and fall to one blow, a Rasengan he can only shape with a clone, the biggest reserve — and the Nine-Tails' red chakra when it all goes wrong.",
		Health = 148, Chakra = 160, ChakraRegen = 6.5, Speed = 18.5, SprintScale = 1.12, JumpScale = 1.1, AirControlScale = 1.0, AccelerationScale = 1.08,
		-- (Stage 6) His ground string is five hits (everyone else four).
		StringLength = 5,
		CombatTravel = 1.05, CombatDamage = 0.82, DashScale = 1.05, GuardStrength = 0.08, PreferredRange = 6,
		ComboToolCancel = true, CombatStyle = "Legion", Tool = "Kunai",
		-- A plain kunai; with the chakra chord (Z + R) it is a clone transformed
		-- (Bodies.transform): near the target it pops back and strikes from there.
		ToolMastery = { Kind = "kunai", Count = 1, Speed = 84, Damage = 3, Recover = .7, Transform = "clone" },
		-- Heavy after two clean hits is the launcher route too (the Uzumaki Barrage).
		LauncherMove = "UzumakiKick",
		-- Shadow clones (Server/Bodies, Server/Legion): Max at once, Cost chakra
		-- each, Life seconds, one blow dispels them. On a flank a clone jabs the
		-- opponent (Strike damage, Reach studs) about every Every seconds.
		-- (06/11, « il envoie une foule de multiclonage ; on peut prendre le corps
		-- de n'importe quel clone ») Multi Shadow Clone makes a crowd: Crowd
		-- clones for CrowdLife seconds, ringing the opponent; one of them strikes
		-- every CrowdEvery seconds (CrowdStrike, CrowdKick damage), with a breath
		-- of CrowdGrace seconds after one lands. With the crowd out, the same key
		-- takes a clone's body (Switch chakra, SwitchCooldown seconds).
		Bodies = { clone = { Max = 2, Cost = 12, Life = 6, Strike = 3, Reach = 5.4, Every = 2.3,
			Crowd = 10, CrowdLife = 9, CrowdStrike = 3, CrowdKick = 4, CrowdEvery = .5, CrowdGrace = .85, Switch = 6, SwitchCooldown = .6 } },
		-- Substitution with a clone out: "it was a clone!" — he swaps places
		-- with it and the body that was being hit puffs away.
		Substitution = { Mode = "clone" },
		-- Motion family: his own stance (a brawler's low open guard), gait (wide
		-- arms, a heavy bouncing stride) and string; air strings and throws from
		-- the shared families; a kunai shows in the hand only to throw it.
		Motion = { body = "Legion", weapons = "palms", clips = "Legion", intro = "Legion", springy = false },
		-- The Nine-Tails chakra (the one-tail cloak of the Valley of the End):
		-- no clones at all (they burst; clone routes become claws, the Rasengan
		-- needs no clone and almost no wind-up), a quicker body (every recovery
		-- x Recovery) and harder blows.
		Awakening = { Name = "NINE-TAILS CHAKRA", Speed = 1.15, Damage = 1.1, Regen = 1.8, Cooldown = 0.5, Recovery = 0.78, NoBodies = true, Color = { 255, 96, 40 } },
		AttackProfile = {
			-- A wide hook, a straight, a push kick: a brawler's string.
			-- (25/12, DEC-070) Uneven, a street fighter's: long, short, a wait, then the kick from far back.
			Light1={startup=1.1,active=1.33,recovery=.96,travel=1.12,zone="head",stun=.69,damage=1.22,side=1},
			Light2={startup=1.4,active=1.08,recovery=.94,travel=1.08,zone="head",stun=.6,damage=1.22,side=-1},
			Light4={startup=1.44,active=1.33,recovery=.96,travel=1.12,zone="belly",stun=.78,damage=1.22,kind="kick",side=-1},
			Light5={startup=1.8,active=1.33,recovery=.94,travel=1.08,zone="head",stun=.84,damage=1.22,side=1},
			Light3={startup=2.33,active=1.1,recovery=1.0,impulseZ=60,kind="kick",damage=1.28,side=-1},Heavy={startup=1.0,recovery=1.04},
			DashAttack={startup=1.7,travel=1.1},Air1={startup=1.5,damage=1.15},Air2={startup=1.778,damage=1.15},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.375},AirSpike={startup=2.222},AirSwitch={startup=1.8},Slam={startup=1.533},AirFlip={startup=1.353},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			Tackle={startup=1.5},MirrorClone={startup=1.455},Headbutt={startup=1.7},HeadDive={startup=1.417},Throw={startup=2.75},ThrowUp={startup=1.667},
		},
		Skin = { 240, 204, 170 }, Hair = { 250, 206, 70 }, Outfit = { 244, 130, 36 },
		Techniques = {
			{ Id = "ShadowClone", Name = "Shadow Clone", Cost = 12, Channel = 0.18, Active = 0.05, Recovery = 0.12, Cooldown = 1.2, Interruptible = true, Flow = true, Range = 30, Hint = "A clone at his side (two at most) • one blow dispels it • routes, the Rasengan and the swap use them" },
			{ Id = "CloneRasengan", Name = "Rasengan", Cost = 22, CloneCost = 12, Channel = 0.45, SoloChannel = 0.6, CloakChannel = 0.2, Active = 0.08, Recovery = 0.45, Cooldown = 6, Interruptible = true, Range = 10, Damage = 22,
				-- (User 28/10) Shaped in the open, it stays in his hand to run with.
				HoldState = { Time = 3, Drain = 5, Strike = "DashAttack", Air = "Slam", Variant = "Rasengan", AirVariant = "RasenganDrop", Damage = 22,
					Reaction = "Knockback", Impulse = Vector3.new(0, 22, 74), Stun = .62, Rasengan = true, World = { contact = "energy", element = "wind" }, Style = "burst", Name = "Rasengan", Reach = 9, Event = "Rasengan" }, Hint = "A clone shapes it at his side • strike the clone and it fails • ends a clean string" },
			{ Id = "MassShadowClone", Name = "Multi Shadow Clone", Cost = 40, Channel = 0.3, Active = 0.08, Recovery = 0.2, Cooldown = 18, Interruptible = true, Range = 26, Hint = "A crowd of ten clones rings the opponent • press again: take a clone's body (the stick picks it)" },
			{ Id = "NarutoRendan", Name = "Naruto Uzumaki Rendan", CardName = "Uzumaki Rendan", Family = "Sequence", Opener = "Launcher", Cost = 22, Channel = 0.12, Active = 0.04, Recovery = 0.3, Cooldown = 9, Interruptible = true, Range = 13, Hint = "His clones send him up, then the heel down" },
		},
	},
	-- Roster wave (DEC-015): Temari between the Chunin Exam and the Sasuke
	-- retrieval (15). A long-range zoner: she does not close the distance, she
	-- paints it. Her wind leaves lanes (Zones) that slow the way up, carry the
	-- way down and turn blades aside; the iron fan pushes and sends blades back.
	-- Sheet: docs/characters/TEMARI.md (implementation state at its end).
	Gale = {
		Name = "Temari", FullName = "Temari of the Sand", Age = 15, Title = "THE WIND FAN", Color = { 168, 140, 214 },
		Routes = "rising: Updraft, the fan scoops the body into rising air (convert at range: Kamaitachi or Gust)  ·  low: Fan Slam  ·  around: Fan Pirouette, the gust throws the body aside  ·  air: drive / Fan Dive",
		Description = "The wind fan: she paints the distance. Wind lanes slow, carry and turn blades aside; the fan pushes and sends them back. Hold the range or be caught.",
		Health = 130, Chakra = 120, ChakraRegen = 8, Speed = 17.5, SprintScale = 0.95, JumpScale = 1.0, AirControlScale = 1.3, AccelerationScale = 0.95,
		CombatTravel = 0.55, CombatDamage = 1, DashScale = 1, GuardStrength = 0.1, PreferredRange = 16,
		ComboToolCancel = true, CombatStyle = "Wind", Tool = "Gust",
		-- Heavy after two clean hits is the scoop into the updraft.
		LauncherMove = "Updraft",
		-- Motion family (VelmoraMotionEngine.familyOf, GaleMotion): her own
		-- stance, gait, clips and intro; the iron fan is drawn by GaleFX (on the
		-- back at rest, in the hand for her strikes, opened for the wind).
		Motion = { body = "Gale", weapons = "none", clips = "Gale", intro = "Gale", springy = false },
		-- Her tool is the fan, not a blade (Gale.gust): a cone of wind that
		-- pushes the body out and sends the blades in it back at their thrower;
		-- fire in it grows. With the chakra modifier (Wind) it reaches further
		-- and leaves a short lane. Inside a clean string it is free; away + tool
		-- there hops her back behind it.
		Gust = { Range = 18, Cone = 0.8, Push = 40, GuardPush = 2, Recover = 0.55, Release = 0.1, Infused = 1.35, Lane = 3, LaneLife = 2.6, Hop = 6 },
		-- Holding jump in the air: the open fan carries her (fall capped).
		Glide = { Fall = 12 },
		-- The wind's retreat: the kawarimi throws her further back.
		Substitution = { Mode = "hop", Distance = 14 },
		-- Zoner AI profile (AI:zone): too close under Close (the gust under Push),
		-- backs off at an angle under Keep (she holds ~20-40 studs).
		Zoner = { Close = 9, Push = 12, Keep = 20 },
		-- Awakening: Kuchiyose: Kirikiri Mai. Kamatari cuts across the arena (a
		-- big projectile that leaves a long lane); for the rest of it her lanes
		-- last longer, widen and send blades back at their thrower, and every
		-- gust leaves a lane. No damage multiplier; when it ends the fan stays
		-- shut for FanClosed seconds (no technique).
		Awakening = { Name = "KIRIKIRI MAI", Speed = 1.06, Regen = 1.4, Cooldown = 0.7, LaneLife = 1.5, LaneWidth = 1.3, Reflect = true, GustReach = 1.4, GustLane = true, FanClosed = 3,
			Summon = { Speed = 105, Range = 90, Damage = 15, Radius = 2.8, Lane = 4.5, LaneLife = 6 }, Color = { 196, 255, 232 } },
		AttackProfile = {
			-- The closed fan is a long iron club: further reach, a larger contact
			-- distance (she stops further away), slower and lighter than fists.
			Light1={startup=1.05,recovery=1.0,travel=.8,range=7.5,depth=5.4,offset=3.4,width=3.6,contact=5,damage=.9,kind="strike"},
			Light2={startup=1.1,recovery=1.0,travel=.8,range=7.6,depth=5.2,offset=3.4,width=8,contact=5,damage=.7,kind="slash"},
			-- The third opens the fan: a gust that throws the body away (the string makes distance).
			Light3={startup=1.12,recovery=1.05,travel=.6,range=7.8,depth=5.8,offset=3.6,width=7,contact=5,impulseZ=70,impulseY=16,damage=.55,kind="palm"},
			Heavy={startup=1.05,range=7.6,depth=5.4,offset=3.4,contact=5,kind="heavy"},
			DashAttack={travel=.85,range=7.5,contact=4.6},Air1={range=7,contact=4.6},Air2={range=7,contact=4.6},
		},
		Skin = { 240, 214, 188 }, Hair = { 226, 196, 120 }, Outfit = { 186, 170, 204 },
		Techniques = {
			-- The fan opens on the first moon: a wind scythe that leaves a lane of
			-- wind behind it (Zones "Wind": carried by the scythe as it flies).
			{ Id = "Kamaitachi", Name = "Kamaitachi", Element = "Wind", Cost = 12, Channel = 0.3, Active = 0.06, Recovery = 0.3, Cooldown = 2.8, Interruptible = true, Range = 46, Speed = 74, Damage = 8, Lane = 4, LaneLife = 3.6, Hint = "A wind scythe • its lane slows the way up, carries the way down, turns blades aside • knocks away (walls)" },
			-- Three moons: a wide gust that blows the blades away, throws the body
			-- (to a wall when one is behind it) and leaves a wide lane.
			{ Id = "GreatGust", Name = "Great Gust", Element = "Wind", Cost = 22, Channel = 0.5, Active = 0.2, Recovery = 0.42, Cooldown = 7, Interruptible = true, Range = 30, Cone = 0.74, Damage = 9, Push = 58, Lane = 5, LaneLife = 4.2, Hint = "Three moons: blades blown away, the body thrown back • a wide lane stays" },
			-- A whirlwind rises where the opponent stood a beat ago (Zones "Updraft").
			{ Id = "Cyclone", Name = "Rising Whirlwind", Element = "Wind", Cost = 16, Channel = 0.24, Active = 0.05, Recovery = 0.3, Cooldown = 5.5, Interruptible = true, Range = 34, Damage = 6, Delay = 0.45, Radius = 3.4, Life = 2.2, Lift = 50, Hint = "A whirlwind rises where the opponent stood • keep moving" },
		},
	},
	-- Roster 20 breadth pass (docs/characters/ROSTER_20.md). Tier A fighters
	-- built on the shared families (Server/Families): data first, bespoke code
	-- only where a mechanic needs it.
	-- Hinata at the Chunin Exam (12): the Gentle Fist family (Neji's palms and
	-- points) in a softer, closer and more defensive hand: Twin Lion Fists
	-- (her palms bite harder for a while) and a protective trigram sphere.
	Lavender = {
		Name = "Hinata", FullName = "Hinata Hyuga", Age = 12, Title = "THE GENTLE HEIRESS", Color = { 176, 150, 226 },
		Routes = "rising: palm heel under the chin  ·  low: sweep (closes two points)  ·  around: circular step onto a point  ·  air: twin palms (drive) / descending palm (spike) / spinning palm (switch)",
		Description = "The Gentle Fist, closer and softer than Neji's: palms that drain, Twin Lion Fists, a protective sphere of chakra.",
		Health = 120, Chakra = 120, ChakraRegen = 8, Speed = 18.5, SprintScale = 1.02, JumpScale = 1.0, AirControlScale = 1.0, AccelerationScale = 1.04,
		CombatTravel = 1.0, CombatDamage = 0.92, DashScale = 1.0, GuardStrength = 0.12, PreferredRange = 4.5,
		ComboToolCancel = true, CombatStyle = "GentleFist", Tool = "Kunai",
		ToolMastery = { Kind = "kunai", Count = 1, Speed = 84, Damage = 3, Recover = .85 },
		Byakugan = { BlindSpot = 0.9 },
		GentleFist = { Drain = 7, GuardDrain = 3.5, RegenCut = 0.12, MaxPoints = 4, Duration = 4.5 },
		-- Awakening: Byakugan, full resolve. No blind spot, her palms drain far
		-- more chakra and her body takes light blows without stopping (Heavy).
		Awakening = { Name = "BYAKUGAN • RESOLVE", Speed = 1.08, Damage = 1.06, Regen = 1.5, Cooldown = 0.6, NoBlindSpot = true, Drain = 2, Buff = { Heavy = true }, Color = { 200, 180, 255 } },
		Motion = { body = "GentleFist", weapons = "palms", springy = false,
			-- Her own guard: closer and more closed than Neji's, the lead palm low.
			stance = {root={y=-.5,pitch=6,yaw=30},torso={pitch=4,yaw=-12},head={pitch=-2,yaw=-18},
				la={raise=70,out=-14,twist=-40,elbow=40,wrist=-30},ra={raise=40,out=-10,twist=30,elbow=96,wrist=-20},
				rf={x=.25,z=.7,yaw=40},lf={x=-.1,z=-.72,yaw=-6},breath=1,tempo=6.5} },
		AttackProfile = {
			Light1={startup=.9,recovery=.88,travel=1.0,range=6.2,kind="tenketsu",zone="body"},Light2={startup=.92,recovery=.88,travel=1.0,range=6.4,kind="tenketsu"},
			Light3={startup=.98,recovery=.95,travel=1.04,impulseZ=50,kind="palm"},Heavy={startup=1.0,recovery=1.0,kind="palm"},
			Launcher={startup=.98,travel=.95,impulseY=54},DashAttack={startup=.94,travel=1.02},
			Air1={startup=.96,damage=1.15},Air2={startup=.98,damage=1.15},Slam={startup=1.0},
		},
		Skin = { 236, 214, 196 }, Hair = { 40, 36, 70 }, Outfit = { 214, 206, 226 },
		Techniques = {
			{ Id = "TwinLionFists", Name = "Twin Lion Fists", Family = "Buff", Cost = 22, Channel = 0.35, Active = 0.05, Recovery = 0.2, Cooldown = 12, Interruptible = true,
				Time = 7, Damage = 1.25, Speed = 1.06, Range = 20, Hint = "Chakra lions on both fists: her blows hit harder for 7 s" },
			{ Id = "VacuumPalm", Name = "Vacuum Palm", Cost = 14, Channel = 0.2, Active = 0.06, Recovery = 0.26, Cooldown = 3.2, Interruptible = true, Flow = true, Range = 28, Speed = 92, Damage = 6, Hint = "Air-pressure palm • pushes into walls • ends a clean string" },
			{ Id = "ProtectiveTrigrams", Name = "Protective Trigrams", Family = "Burst", Kind = "chakra", Cost = 20, Channel = 0.08, Active = 0.3, Recovery = 0.3, Cooldown = 7, Interruptible = false,
				Radius = 7, Clear = true, Damage = 5, Knock = 34, Lift = 12, Drain = 6, Range = 7, Hint = "A sphere of palms: blades in reach are cut down, a close attacker thrown away and drained" },
		},
	},
	-- Kakashi (the Copy Ninja): the all-rounder who reads and copies. One
	-- Sharingan (smaller windows than Itachi's), the Lightning Blade, his
	-- tracking hounds that bind, and a copied Water Dragon.
	Copycat = {
		Name = "Kakashi", FullName = "Kakashi Hatake", Age = 13, Title = "THE COPY NINJA", Color = { 170, 182, 196 },
		Routes = "rising: launcher  ·  low: sweep  ·  around: feint step  ·  air: drive / spike / switch",
		Description = "The Copy Ninja: the jutsu you cast in front of him is his next. A Sharingan that reads, hounds that hold and the Lightning Blade.",
		Health = 130, Chakra = 120, ChakraRegen = 7.6, Speed = 19, SprintScale = 1.08, JumpScale = 1.05, AirControlScale = 1.05, AccelerationScale = 1.06,
		CombatTravel = 1.06, CombatDamage = 0.98, DashScale = 1.05, GuardStrength = 0.1, PreferredRange = 7,
		ComboToolCancel = true, CombatStyle = "Control", Tool = "Kunai",
		ToolMastery = { Kind = "kunai", Count = 1, Speed = 92, Damage = 3, Recover = .62 },
		-- (User 29/10: "Kakashi petit, version Storm, un petit sabre dans le
		-- dos, sabre qu'il pourra utiliser".) The White Light Chakra Sabre, his
		-- father's tanto, sheathed across his back. B draws it instead of the
		-- shared kunai: the string, the routes on the ground and the heavy cut
		-- with it (Brawler.start: Reach, Contact, Damage); it is never thrown
		-- (R stays his kunai). Weapon is the shared shape for any carried blade.
		Weapon = { Kind = "Tanto", Name = "TANTO", Reach = 1.5, Contact = 0.9, Damage = 1.15, Throwable = false,
			Moves = { Light1 = true, Light2 = true, Light3 = true, Heavy = true, Launcher = true, Sweep = true, FeintStep = true, DashAttack = true, Air1 = true, Air2 = true, AirSpike = true } },
		-- (Stage 6, 13:42 decision) The Sharingan only while awakened (SharinganAwake).
		Sharingan = { ParryWindow = 0.26, PerfectDodge = 0.2, Counter = 0.8 }, SharinganAwake = true,
		-- Awakening: the Sharingan uncovered. Wider read windows, jutsu at a
		-- fraction of their cost, and his hounds hold half as long again.
		Awakening = { Name = "SHARINGAN UNCOVERED", Speed = 1.08, Regen = 1.4, Cooldown = 0.5, CostScale = 0.6, Windows = 1.4, BindScale = 1.5, Color = { 230, 50, 60 } },
		-- (06/11, « le Sharingan qui copie ») The Copy Ninja (Server/Copy): a jutsu
		-- cast in front of him takes his first slot (the Water Dragon, his first
		-- copy) for Life seconds or Uses casts; uncovered, from any angle.
		Copy = { Slot = 1, Life = 15, Uses = 1 },
		-- (06/11, « les chiens ninja qui sortent du sol ») His ninken (Server/Hounds):
		-- a Pack that digs at Dig studs/s to the legs, bites in Reach (the
		-- technique's Bind, ChaseBite after a chase), or runs him down at Run for
		-- Chase seconds when he dodged.
		Bodies = { hound = { Pack = 4, Dig = 46, Run = 30, Chase = 2.2, Reach = 2.4, ChaseBite = .7 } },
		Motion = { body = "Mirage", weapons = "kunai", springy = false,
			-- Slouched and relaxed, one hand low by the holster.
			stance = {root={y=-.32,pitch=4,yaw=24},torso={pitch=8,yaw=-10},head={pitch=6,yaw=-14},
				ra={raise=20,out=6,twist=10,elbow=50,wrist=0},la={raise=56,out=-20,twist=-30,elbow=80,wrist=-10},
				rf={x=.2,z=.55,yaw=30},lf={x=-.1,z=-.55,yaw=-6},breath=.8,tempo=5} },
		AttackProfile = {
			ChidoriThrust={startup=3},
			-- (25/12, DEC-070) Measured, a shade quicker each time, the last from the shoulder.
			Light1={startup=1.05,active=1.33,recovery=.92,travel=1.04,stun=.7,damage=1.16,side=1},
			Light2={startup=1.4,active=1.25,recovery=.9,travel=1.04,kind="kick",stun=.65,damage=1.16,zone="legs",side=-1},
			Light4={startup=1.44,active=1.25,recovery=.92,travel=1.04,stun=.79,damage=1.16,kind="slash",side=1},
			Light3={startup=2.25,active=1.1,recovery=.96,impulseZ=58,damage=1.21,zone="body",kind="slash",side=-1},Heavy={startup=.98},
			Launcher={startup=1.235,impulseY=56},DashAttack={startup=1.6,travel=1.08},Air1={startup=1.375,damage=1.15},Air2={startup=1.778,damage=1.15},
			-- (25/12, François: « après, vois les animes en l'air ») the blows of the air wound up as on the ground (tools/blender/p11_air.py)
			AirDrive={startup=2.125},AirSpike={startup=2.111},AirSwitch={startup=1.4},Slam={startup=1.4},AirFlip={startup=1.235},
			-- and those of the ground that are not the string's (tools/blender/p12_moves.py)
			Sweep={startup=1.583},FeintStep={startup=1.6},KneeStrike={startup=2},Throw={startup=1.667},ThrowUp={startup=1.667},
		},
		Skin = { 226, 200, 178 }, Hair = { 214, 218, 222 }, Outfit = { 40, 50, 72 },
		Techniques = {
			{ Id = "WaterDragon", Name = "Water Dragon", Family = "Projectile", Kind = "waterdragon", Element = "Water", Cost = 28, Channel = 0.55, Active = 0.3, Recovery = 0.36, Cooldown = 7, Interruptible = true, Feintable = true,
				Range = 52, Speed = 60, Damage = 14, Radius = 2.4, Knock = 46, Lift = 18, Hint = "A copied dragon of water that throws the body far • a jutsu cast in front of him is copied here (15 s, one cast)" },
			{ Id = "LightningBlade", Name = "Lightning Blade", Family = "Strike", Move = "ChidoriThrust", Element = "Lightning", Cost = 32, Channel = 0.5, Active = 0.05, Recovery = 0.12, Cooldown = 9, Interruptible = true,
				-- (User 28/10) Like Sasuke's Chidori: formed, it stays in the hand.
				State = { Time = 2.6, Drain = 6, Strike = "ChidoriThrust", Air = "ChidoriThrust", Damage = 22, World = { contact = "energy", element = "lightning" }, Style = "chidori", Name = "Lightning Blade" },
				Range = 20, Damage = 22, Hint = "Charge, then a lightning thrust • a miss leaves him open", AI = { Min = 4, Max = 16, Punish = true } },
			{ Id = "TrackingFang", Name = "Summoning: Tracking Fang", CardName = "Tracking Fang", Family = "Projectile", Kind = "hounds", Ground = true, Cost = 22, Channel = 0.3, Active = 0.08, Recovery = 0.3, Cooldown = 8, Interruptible = true,
				Range = 30, Speed = 50, Damage = 4, Radius = 1.6, Bind = 1.1, Hint = "Four hounds dig to his legs, burst out and hold him • dodged, they chase him • one blow sends a hound away" },
			{ Id = "LightningCut", Name = "Lightning Cut", Family = "Teleport", To = "Behind", Distance = 3.2, Move = "DashAttack", Armed = true, Element = "Lightning", Cost = 18, Channel = 0.08, Active = 0.02, Recovery = 0.16, Cooldown = 6, Interruptible = true, Range = 22, Damage = 14, Invuln = 0.12, Kind = "lightning", Hint = "Tantô drawn: through the body in one cut, out behind it" },
		},
	},
}
-- (DEC-032) The hand-seal jutsu of the eight, beyond their four quick slots.
for id,list in require(script.Parent.SealJutsu) do
	if type(list)=="table" and Fighters[id] and list[1] and list[1].Signs then Fighters[id].SealJutsu=list end
end
-- Roster 20 batches keep their fighters in their own data modules.
for _,wave in {require(script.Parent.Wave1),require(script.Parent.Wave2),require(script.Parent.Wave3),require(script.Parent.Wave4)} do
	for id,def in wave.fighters or {} do Fighters[id]=def end
end
return Fighters
