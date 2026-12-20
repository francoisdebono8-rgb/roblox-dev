-- (19/12, CM, series « YOUR AVATAR CAN DO THIS », docs/reports/cm-serie-avatar-2026-12-19)
-- Server command bar, Studio Play, common place. One take of one clip of the
-- series: its written scene (Server/DevSceneFilm through NDDev) and its shot
-- list for NDCM_SHOTS (workspace NDShots). Order: run NDCM_SHOTS on the client
-- once; per take: video_capture start, set CLIP and TAKE here and run it,
-- wait for the scene (about 10 s), workspace NDRec nil, video_capture stop,
-- then {"args":["sceneFilmResult"]} (stalls 0; the K.O. where planned).
-- The keys shown in the edit come from Shared/Controls and the kits
-- (Fighters, SealJutsu, ChakraMoves), drawn by tools/marketing/video/
-- series_edit.py: Legion 3 (pad R1 + ○) = Multi Shadow Clone; Clone Ambush =
-- the signs 1 then 2 (C + 1 > 2, pad L2 + R1 + □ > △); Copycat's chakra dash
-- (Z + Q, pad L2 + ○) = Headhunter; Doton Headhunter = 2 then 3; Lion 2 (pad
-- R1 + △) = Chidori; the substitution is Q (pad ○) while hit or bound.
-- The last line's lens looks at the head + 1.9 so the bubble sits under the
-- edit's call to play.
local CLIP = "up" -- "floor" | "sand" | "find" | "up"
local TAKE = 5
local HS = game:GetService("HttpService")

local CLIPS = {
	-- 1. « WATCH THE FLOOR »: Neji sees everything... except the floor. The
	-- avatar with Naruto's kit; the exam hall. From DevSceneFilm's NejiGround
	-- (crowd out, Kaiten, the clone from the floor kicks him up), every beat
	-- 0.5 s later for Neji's line.
	floor = {
		-- (19/12, 14 h 18, the pilot's stats at 47 min: 88,4 % swiped, the worst
		-- entry of the channel; the best ever, 41 %, opened on a clone wave) The
		-- clip opens on its strongest image: the ten clones popping round Neji.
		-- The edit starts at scene 0.45, when the first clones appear.
		spec = { street = "Hall", avatar = { kit = "Legion" }, foe = { kit = "GentleFist" }, gap = 10,
			koAt = 2.9, koHold = 6.5, -- (FLOOR_18) the duel ended at 8.0, before the call to play's end
			beats = {
				{ t = 0.1, who = "avatar", act = "MassShadowClone" }, -- keys 3 / R1 + ○ (in the description: frame 0 holds the hook)
				-- (FLOOR_10) Byakugan later than 0.5: the clones reached Neji before his
				-- Rotation and stayed in every later shot; his line shows from S1 on
				{ t = 0.5, who = "foe", act = "ByakuganSight" },
				-- (FLOOR_11) his line at 1.0, on his shot: at 0.6 the empty top of his
				-- bubble showed over the avatar's shot
				{ t = 0.85, who = "foe", act = "say", line = "I see everything.", hold = 0.95 }, -- (FLOOR_16) gone before his Rotation's dome hides it (from 1.8)
				{ t = 1.6, who = "foe", act = "Rotation" },
				{ t = 1.95, who = "avatar", act = "CloneAmbush" }, -- keys C + 1 > 2 / L2 + R1 + □ > △
				{ t = 5.95, who = "avatar", act = "say", line = "Except the floor.", hold = 1.3 }, -- (v2) gone before the call to play takes its place
			} },
		shots = {
			-- the avatar from the front, high enough to see the clones pop round him
			-- (19/12 16 h 59, François: « au début on voit pas bien nos personnages ») the
			-- avatar from the front, over the clones' heads (at h 1.2 one popped in the lens)
			{ name = "S0_avatar", from = 0, to = 0.85, kind = "front", who = "avatar", d = 8, off = 3, h = 5, lh = -2, fov = 62, lock = true }, -- d 8: at 9.5 the lens stood by Neji, his arm in the corner
			-- (FLOOR_5/6) Neji from the front, high: the clones run under the lens
			{ name = "S1_neji", from = 0.85, to = 2.4, kind = "front", who = "foe", d = 11, off = 3, h = 6, lh = 0.5, fov = 66, lock = true },
			-- (FLOOR_11) from 2.4: his Rotation spins on to about 2.3 and showed his back
			{ name = "S3_floor", from = 2.4, to = 3.3, kind = "anchor", eye = { -5, 2.5, 0 }, look = { 0, 5.4, 5.5 }, fov = 70 }, -- (FLOOR_14) off the clone's path: at { -3, 2.2, -4 } it rose by the lens
			-- (FLOOR_3) a fixed lens low on Neji's side looking up: he goes 16 studs up
			-- at line 8 and lands at 12 (the two-shot lost him over the frame)
			{ name = "S4_fly", from = 3.3, to = 5.9, kind = "anchor", eye = { -15, 2, 7 }, look = { 0, 9.5, 9 }, fov = 74 },
			-- (François: « le cadrage des bulles est à retravailler ») the line from the
			-- ground behind Neji K.O. (he lands near line 12): Neji in the foreground,
			-- the avatar facing us with his bubble
			{ name = "S5_line", from = 5.9, to = 9.3, kind = "anchor", eye = { 2.5, 1.6, 24 }, look = { 0, 5.2, -5 }, fov = 26, fov2 = 21.5 }, -- (v6) a slow push-in: his idle alone read as a freeze under the call to play
		},
		-- (19/12) the base Genin tunic's sleeves (UpperArm_Cloth/Trim) stand out like
		-- fins over the arms (sent to the ANIMATEUR): the avatar wears the top
		-- François chose in Konoha, the sleeveless one
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
	-- 2. « WATCH THE SAND » (10 s, take SAND_9, 19/12 evening): Gaara's Sand
	-- Coffin binds the avatar and holds him (François, 19 h 29: « insister sur
	-- le moment où mon personnage est capturé »: bound from 0.56 to 1.5, the
	-- lens zooms in); Q: a log is left in the sand; « Wrong guy. »; the
	-- Chidori breaks his sand shield (22 damage, over its Break of 17: no
	-- hit, Gaara stunned 0.5 s, no charge left) and the heavy that follows
	-- knocks him out (François: « le coup final à la fin »). He flies at the
	-- lens and the last shot holds the avatar standing in the street.
	-- (SAND_1/SAND_2: the Chidori alone never lands, the sand covers his front
	-- and flanks and he turns to the avatar.) Vertical frame: a two-shot of a
	-- 10-stud gap cuts both bodies (SAND_1), so one body per shot until the
	-- blow; the last lens stands before the crate at 31 studs (SAND_7).
	sand = {
		spec = { street = "MarketLane", avatar = { kit = "Lion" }, foe = { kit = "Sand" }, gap = 10,
			koAtEnd = true, koAt = 4.1, koHold = 6.5,
			beats = {
				{ t = 0.1, who = "foe", act = "SandCoffin" },
				{ t = 1.5, who = "avatar", act = "substitute" }, -- keys Q / ○ (bound from 0.56; the burial would come at 1.61)
				{ t = 2.4, who = "avatar", act = "Chidori" }, -- keys 2 / R1 + △, formed at 3.05
				{ t = 2.7, who = "avatar", act = "say", line = "Wrong guy.", hold = 1.2 },
				{ t = 4.0, who = "avatar", act = "light" }, -- the Chidori released: the sand shield breaks (4.2)
				{ t = 4.35, who = "avatar", act = "heavy" }, -- lands at 5.28: the K.O.
			} },
		shots = {
			{ name = "S1_gaara", from = 0, to = 0.55, kind = "front", who = "foe", d = 8, off = -2.5, h = 0, lh = 0, fov = 60, lock = true },
			{ name = "S2_bound", from = 0.55, to = 1.5, kind = "front", who = "avatar", d = 8, off = 2, h = 0, lh = -0.5, fov = 62, fov2 = 42, lock = true },
			-- the log where the avatar stood (anchor: it stays when he hops away)
			{ name = "S3_log", from = 1.5, to = 2.3, kind = "anchor", eye = { 2.8, 4, 3 }, look = { 0, 2.2, -6 }, fov = 58 },
			-- over Gaara's shoulder, the log between them, the avatar 8 studs back
			{ name = "S4_ots", from = 2.3, to = 4.15, kind = "anchor", eye = { 2.5, 5.5, 12 }, look = { 0, 5.5, -13 }, fov = 30, fov2 = 27 },
			{ name = "S5_hit", from = 4.15, to = 6.3, kind = "two", side = 0, d = 11, h = 1.5, lh = 0.5, fov = 60, rate = 6 },
			-- behind where Gaara lands (z 24): he flies at the lens, the avatar stands
			{ name = "S6_end", from = 6.3, to = 10.5, kind = "anchor", eye = { 1.5, 5.2, 30 }, look = { 0, 2.8, 1 }, fov = 40, fov2 = 30 },
		},
		-- the same outfit as clip 1: the series' face stays the same from clip to clip
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
	-- 2 bis. « WATCH THE SAND » v2 (19/12 21 h, François: « pas que dans la
	-- musicalité, mais aussi dans la vision globale des plans, des échanges,
	-- des combats »). The problem first, in a real exchange: the avatar's
	-- string, three blows, each stopped by the sand (Combat: the shield takes
	-- a charge per blow, 3 charges, it covers his front and flanks, he faces
	-- the attacker); Gaara answers with the Sand Coffin; the log; « Wrong
	-- guy. »; the Chidori breaks the sand (22 over its Break 17: Gaara stunned
	-- 0.5 s; one charge is back by then, regen 3.5 s); the spinning kick.
	-- Shot grammar: the one who acts from the front, over the other's
	-- shoulder (never his back); tight on the blows; wide on the flight.
	-- Anchor (gap 5): the avatar at z -2.5, Gaara at z +2.5. NOT YET SHOT.
	sand2 = {
		spec = { street = "MarketLane", avatar = { kit = "Lion" }, foe = { kit = "Sand" }, gap = 5,
			koAtEnd = true, koAt = 5.2, koHold = 6,
			beats = {
				{ t = 0.1, who = "avatar", act = "light" }, -- the sand stops it
				{ t = 0.4, who = "avatar", act = "light" }, -- and this one
				{ t = 0.7, who = "avatar", act = "light" }, -- and the third: the problem
				{ t = 1.1, who = "foe", act = "SandCoffin" }, -- his answer (binds about 0.56 s later)
				{ t = 2.5, who = "avatar", act = "substitute" }, -- Q / ○, before the burial (about 2.7)
				{ t = 3.3, who = "avatar", act = "Chidori" }, -- 2 / R1 + △
				{ t = 3.5, who = "avatar", act = "say", line = "Wrong guy.", hold = 1.2 },
				{ t = 4.9, who = "avatar", act = "light" }, -- the Chidori breaks the sand
				{ t = 5.25, who = "avatar", act = "heavy" }, -- the spinning kick: the K.O.
			} },
		shots = {
			-- over Gaara's shoulder: the avatar's three blows, the sand bursting between them
			{ name = "S1_string", from = 0, to = 1.1, kind = "two", side = 0, d = 10, h = 1.2, lh = 0.2, fov = 52, fov2 = 45, lock = true }, -- (SAND2_1/2: over his shoulder, the sand wall filled the lens) side on, pushing in
			-- reverse, over the avatar's shoulder: Gaara has not moved; his hand out, the coffin
			{ name = "S2_gaara", from = 1.1, to = 1.7, kind = "front", who = "foe", d = 6.5, off = -3.5, h = 1, lh = 0.3, fov = 55, lock = true },
			-- the capture, held, a slow push in
			{ name = "S3_bound", from = 1.7, to = 2.55, kind = "front", who = "avatar", d = 7, off = 4, h = 0.3, lh = -0.5, fov = 60, fov2 = 44, lock = true }, -- off 4: Gaara out of the lens (gap 5)
			-- the log where he stood, the avatar 8 studs back
			{ name = "S4_log", from = 2.55, to = 3.3, kind = "anchor", eye = { 2.8, 4, 5.5 }, look = { 0, 2.2, -3.5 }, fov = 58 },
			-- over Gaara's shoulder, long lens: the Chidori, « Wrong guy. »
			{ name = "S5_wrong", from = 3.3, to = 5.02, kind = "front", who = "avatar", d = 11, off = 7, h = 1.2, lh = 1.0, fov = 55, fov2 = 46, lock = true }, -- (SAND2_5 to 7: the anchor at fov 30 cut « Wrong guy. » or put Gaara over it) in front of him, 7 to the side: the bubble whole
			-- tight side on: the Chidori into the sand, the shield breaks
			{ name = "S6_break", from = 5.02, to = 5.35, kind = "two", side = 0, d = 8, h = 1, lh = 0.5, fov = 55, rate = 8 }, -- from the contact: at the release the pair is 8 studs apart (the log in an empty frame)
			-- wider: the spinning kick, Gaara thrown
			{ name = "S7_kick", from = 5.35, to = 6.6, kind = "two", side = 0, d = 11, h = 1.5, lh = 0.5, fov = 60, rate = 6 },
			-- behind where he lands: he flies at the lens, the avatar standing
			{ name = "S8_end", from = 6.6, to = 8.6, kind = "anchor", eye = { 1.5, 5.2, 32.5 }, look = { 0, 2.8, 3.5 }, fov = 40, fov2 = 30 },
		},
		outfit = { set = "SetSeriesHero", headband = "HeadbandBlue" }, -- 23 h 40, the ANIMATEUR: the series outfit
	},
	-- 3. « WATCH HIS FEET » (take FIND_10, 19/12 evening; François 19 h 49:
	-- « tout est à revoir », the fireball, the context, the end and the
	-- finish were not understood). The Plaza (the training ground is too
	-- dark on a phone). A high shot from the avatar's side puts both in the
	-- vertical frame: Sasuke's « Too slow. », his Great Fireball down the
	-- frame, the avatar gone in a flash, the fire on the empty place, the
	-- avatar already behind Sasuke. Side on: the earth hand pulls Sasuke in
	-- up to the neck (2.88 to 3.83) and throws him out, knocked out (koAt
	-- 3.7). A wide shot where he lands; the avatar answers « Too slow. ».
	-- Next take (FIND_11, lost when the Mac slept): the high shot closer
	-- (eye {0, 10.5, -11.5}, look {0, 1.8, 2.5}, fov 56), the last shot d 11.
	find = {
		spec = { street = "Plaza", avatar = { kit = "Copycat" }, foe = { kit = "Lion" }, gap = 9,
			koAtEnd = true, koAt = 3.7, koHold = 6,
			beats = {
				{ t = 0.6, who = "foe", act = "say", line = "Too slow.", hold = 1.0 },
				{ t = 1.3, who = "foe", act = "FireBloom" },
				{ t = 1.5, who = "avatar", act = "Headhunter" }, -- keys Z + Q / L2 + ○
				{ t = 2.0, who = "avatar", act = "EarthHeadhunter" }, -- keys C + 2 / L2 + R1 + △
				{ t = 5.9, who = "avatar", act = "say", line = "Too slow.", hold = 1.3 },
			} },
		shots = {
			{ name = "S1_top", from = 0, to = 2.3, kind = "anchor", eye = { 0, 15, -15 }, look = { 0, 1, 1.5 }, fov = 58 },
			{ name = "S2_feet", from = 2.3, to = 4.1, kind = "two", side = 0, d = 13, h = 2, lh = 1, fov = 52, rate = 3 },
			-- where he lands (z about -22)
			{ name = "S3_land", from = 4.1, to = 5.8, kind = "anchor", eye = { -6, 3.5, -30 }, look = { 0, 1.5, -18 }, fov = 55 },
			{ name = "S4_line", from = 5.8, to = 9.2, kind = "front", who = "avatar", d = 8, off = 2, h = 0, lh = 1.2, fov = 58, rate = 3 },
		},
		outfit = { top = "TopSleeveless", bottom = "BottomPantsDark", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
	-- 3 (replaces « WATCH HIS FEET », François 20 h 04: « change complet de
	-- move d'attaque et de scénographie », he chose LOOK UP). Decor (20 h 18):
	-- the front of the Hyūga hall (GentleFist, HyugaWestHall.Walls): the
	-- houses' eaves stop the head 7 studs up (UP_1, UP_3). UP_6 (v1, the
	-- avatar sprinting away from Lee) proved the run, the climb, the Chidori
	-- formed on the wall in 0.32 s (WallCharge), « Up here. », the WallDive
	-- (Server/Brawler: a strike off a climb dives, DiveRange 50, no height
	-- needed), the impact and the K.O. (damage at 2.36, not forced).
	-- v2, François 20 h 40: « on doit bien voir le pb initial, notre perso
	-- monte sur le bâtiment, charge son Chidori et fonce sur Lee, tout bien
	-- visible, avec des changements de plans » (board PLANCHE_LOOK_UP). The
	-- problem: Lee is too fast; his Dynamic Entry throws the avatar back
	-- toward the hall; he gets up, sprints at the front, climbs it, the
	-- Chidori on the wall, Lee looks for him on the ground, the dive, the
	-- K.O., « Always look up. ». Positions from the hall's front (`place`
	-- below, so the village ×1.5 of DEC-060 changes nothing).
	-- v3 (21 h, François: « la vision globale des plans, des échanges, des
	-- combats »): the problem in a real exchange (the avatar's blows on Lee's
	-- guard, Lee's string that lands, « Too slow! », his Dynamic Entry), shot
	-- over the shoulder of the one who does not act. The avatar 22 studs from
	-- the front, Lee 5 further. Anchor: z = avatar -> Lee (+X world), the
	-- front at z -24.5, the climb about (0, y, -22.8).
	-- NOT YET SHOT: P1-P3 (how far does the Dynamic Entry throw him?) and the
	-- timings after them are first guesses: first take, then set run /
	-- Chidori / light on what the sceneFilmResult events say.
	up = {
		-- v6 (20/12, 13 h 46, François : « un petit affrontement au début, notre
		-- perso monte le mur en courant face au mur, qu'il aille tout en haut du
		-- bâtiment en regardant Lee, active son Chidori et lui fonce dessus »).
		-- The exam hall's back (HallAlley, 51 studs): an exchange first (he
		-- attacks, Lee guards, Lee hits back three times), he sprints into the
		-- wall and runs up it to the top, over onto the roof (DEV, 20/12:
		-- Motor.overTop), turns to Lee below, the Chidori formed up there, the
		-- leap down onto Lee, K.O., « Always look up. ». The wall: world +z.
		-- Shot as UP_31 (UP_23 to UP_31). Lee walks off after his whirlwind: the
		-- Motor turns a body standing on a wall to its foe within 40 studs
		-- (StandFace), he would climb with his back to the wall. On the roof he
		-- steps off and the light comes once under 44 studs from Lee: the dive's
		-- window is 0.5 s at 88 studs/s (Brawler: WallDive), a leap from the roof
		-- dived from 64 studs and missed (UP_24 to UP_27).
		spec = { street = "HallAlley", avatar = { kit = "Lion", nodes = { "ChidoriFocus", "WallChidori" }, at = { 0, 0, 7.3 } },
			foe = { kit = "Leaf", at = { 0, 0, 1.3 } },
			koAtEnd = true, koAt = 8.1, koHold = 5,
			-- v7 (20/12, 14 h 20, to shoot once INBOX-CM-WALLRUN is on the place):
			-- François 14 h 05 « on voit pas assez que Lee me met la misère » : he
			-- strikes, Lee parries, three hits and the Leaf Hurricane (tested : a
			-- fourth hit at 1.63 s, RouteDown), « Too slow! » over him on the
			-- ground; then the v6 run, everything 1.0 s later.
			beats = {
				{ t = 0.0, who = "foe", act = "guard" },
				{ t = 0.1, who = "avatar", act = "light" },
				-- (UP_40/UP_42: a second light at 0.35 landed on Lee, his heavy became the
				-- LeafRising launcher and the climb started mid-air: one strike, parried)
				{ t = 0.6, who = "foe", act = "unguard" },
				{ t = 0.7, who = "foe", act = "light" },
				{ t = 0.95, who = "foe", act = "light" },
				{ t = 1.2, who = "foe", act = "light" },
				{ t = 1.5, who = "foe", act = "heavy" }, -- Leaf Hurricane: down
				{ t = 1.7, who = "foe", act = "say", line = "Too slow!", hold = 1.2 },
				{ t = 2.4, who = "foe", act = "walk", toward = { 0, 0, -1 }, hold = 1.5 }, -- past 40 studs off (StandFace)
				{ t = 2.8, who = "avatar", act = "run", toward = { 0, 0, 1 }, hold = 3.4 }, -- (UP_32: 3.95 ran him 12 studs into the roof; UP_43: 3.72 overshot onto the roof once the climb no longer slows at 16 studs, ad987685) -- CTRL + W into the wall, up it, over onto the roof
				{ t = 6.0, who = "foe", act = "walk", toward = { 0, 0, 1 }, hold = 1.7 }, -- back to the wall's foot
				{ t = 7.0, who = "avatar", act = "Chidori" }, -- 2 / R1 + △ on the roof, turned to Lee
				{ t = 7.05, who = "avatar", act = "say", line = "Up here.", hold = 1.0 },
				{ t = 7.55, who = "avatar", act = "walk", toward = { 0, 0, -1 }, hold = 0.25 }, -- off the roof's edge
				{ t = 8.0, who = "avatar", act = "light" }, -- LMB / □ in the air: the dive onto Lee
				{ t = 9.4, who = "avatar", act = "say", line = "Always look up.", hold = 1.8 },
			} },
		-- anchor frame: origin between them at the start, z avatar → foe (world -z,
		-- away from the wall: its face at about z -18.6, the roof 51 up), x world +x
		shots = {
			{ name = "P1_hits", from = 0, to = 1.6, kind = "anchor", eye = { 15, 3.5, -1 }, look = { 0, 3, 0 }, fov = 55 }, -- closer: each hit lands (UP_34: 12 cut him in half)
			{ name = "P1_down", from = 1.6, to = 3.0, kind = "anchor", eye = { 14, 3.5, -5 }, look = { 0, 3, -4.7 }, fov = 58 }, -- in profile: him thrown back, Lee over him, « Too slow! » whole (UP_34/35: a two-shot behind Lee, then a lens inside him)
			{ name = "P2_wall", from = 3.0, to = 6.6, kind = "watch", who = "avatar", eye = { 14, 5, -16 }, eye2 = { 14, 46, -16 }, lh = 0, fov = 55, rate = 10 }, -- (UP_39) a crane beside the wall that rises with him: couché sur la façade, the stride big in the lens
			{ name = "P3_roof", from = 6.6, to = 8.0, kind = "anchor", eye = { 4, 50, -8 }, look = { 0, 54, -20 }, fov = 55 },
			{ name = "P4_dive", from = 8.0, to = 9.0, kind = "watch", who = "avatar", eye = { 7, 3, -2 }, lh = 0, fov = 55, fov2 = 66, rate = 10 },
			{ name = "P5_end", from = 9.0, to = 11.4, kind = "watch", who = "avatar", eye = { -9, 3.5, -4 }, lh = 1.2, fov = 60, rate = 3 },
		},
		outfit = { set = "SetSeriesHero", headband = "HeadbandBlue" },
	},
	up5 = {
		-- v5 (20/12, 0 h 10): François, 22 h 51 « pas très compréhensible », 23 h 02
		-- « le mur est trop petit » (the Hyūga front, 23 studs: the run was over
		-- before it read). Here the exam hall's back, 51 studs (DEV: HallAlley,
		-- INBOX-CM-MUR), the run up the wall standing (ANIMATEUR), the series' own
		-- outfit (SetSeriesHero). About 10 s, each moment the time to read:
		-- Lee hits him (the problem seen; INBOX-CM-LOOKUP3 lets him run up the wall
		-- after it), he sprints into the wall and up it in one shot, stands high,
		-- Lee looks for him at its foot, the Chidori, « Up here. », the dive in one
		-- wide shot, K.O., « Always look up. ». The wall: world +z of the alley.
		spec = { street = "HallAlley", avatar = { kit = "Lion", nodes = { "ChidoriFocus", "WallChidori" }, at = { 0, 0, 7.3 } },
			foe = { kit = "Leaf", at = { 0, 0, 1.3 } },
			koAtEnd = true, koAt = 5.6, koHold = 5,
			beats = {
				{ t = 0.0, who = "foe", act = "say", line = "Too slow!", hold = 1.0 },
				{ t = 0.15, who = "foe", act = "light" },
				{ t = 0.45, who = "foe", act = "light" },
				{ t = 0.75, who = "foe", act = "light" },
				{ t = 1.4, who = "avatar", act = "run", toward = { 0, 0, 1 }, hold = 2.4 }, -- CTRL + W into the wall
				{ t = 1.8, who = "foe", act = "say", line = "Running away?", hold = 1.0 },
				{ t = 3.8, who = "avatar", act = "stop" }, -- he stands on the wall, high
				{ t = 3.9, who = "foe", act = "walk", toward = { 0, 0, 1 }, hold = 0.7 }, -- to its foot
				{ t = 4.65, who = "foe", act = "say", line = "Where'd he go?", hold = 1.0 },
				{ t = 4.7, who = "foe", act = "walk", toward = "left", hold = 0.25 },
				{ t = 5.0, who = "foe", act = "walk", toward = "right", hold = 0.25 },
				{ t = 5.4, who = "avatar", act = "Chidori" }, -- 2 / R1 + △ on the wall: 0.3 s
				{ t = 5.45, who = "avatar", act = "say", line = "Up here.", hold = 1.0 },
				{ t = 5.75, who = "avatar", act = "light" }, -- LMB / □ from the wall: the dive
				{ t = 7.8, who = "avatar", act = "say", line = "Always look up.", hold = 1.8 },
			} },
		-- anchor frame: origin between them at the start, z avatar → foe (world -z,
		-- away from the wall: its face at about z -18.6), x world +x. Tuned on
		-- UP_16 to UP_22 (UP_17: the last take's bare body filmed, the stale bodies
		-- now skipped; UP_19/20: Studio in the background, 2 and 17 images a second)
		shots = {
			{ name = "P1_hits", from = 0, to = 1.4, kind = "anchor", eye = { 16, 4, -3 }, look = { 0, 3, -1 }, fov = 60 }, -- both in the lens, Lee 3/4 front
			{ name = "P2_wall", from = 1.4, to = 4.2, kind = "watch", who = "avatar", eye = { 28, 9, -16 }, lh = 0, fov = 60, fov2 = 42, rate = 8 }, -- the run, the climb, the stand: one shot
			{ name = "P3_where", from = 4.2, to = 5.4, kind = "front", who = "foe", d = 15, off = 0, h = 1.5, lh = 1, fov = 62, rate = 4 }, -- (UP_21) d 12: « Where'd he go? » cut
			{ name = "P4_uphere", from = 5.4, to = 5.8, kind = "anchor", eye = { 6, 1.5, -3 }, look = { 0, 30, -16 }, fov = 55 }, -- from Lee's feet, up to the Chidori
			{ name = "P5_dive", from = 5.8, to = 6.9, kind = "watch", who = "both", eye = { 22, 10, -6 }, lh = 1, fov = 66, rate = 6 }, -- the dive in one wide shot
			{ name = "P6_end", from = 6.9, to = 10.0, kind = "watch", who = "avatar", eye = { -9, 3.5, -4 }, lh = 1.2, fov = 60, rate = 3 }, -- (UP_16/18) a front lens had Lee flung through it
		},
		outfit = { set = "SetSeriesHero", headband = "HeadbandBlue" },
	},
}

-- (19/12 21 h 10, François: « on met en place pour que ça soit rapide ») Run this
-- file once per Play: it keeps the takes in _G.NDCM_TAKE; then each take is
-- one line in the server command bar: return _G.NDCM_TAKE("sand2", 1)
_G.NDCM_CLIPS = CLIPS
-- (20/12, take UP_17) the last take's duel bodies can still stand under
-- NinjaDuels when the next scene starts: the first PlayerFighter found was the
-- old one, stripped bare; the lens filmed it and the outfit went on it. They are
-- marked NDStale before each take; the lens (NDCM_SHOTS) and the outfit skip them.
local function fresh(name)
	local nd = workspace:FindFirstChild("NinjaDuels")
	if not nd then return nil end
	for _, d in nd:GetDescendants() do
		if d.Name == name and d:IsA("Model") and not d:GetAttribute("NDStale") then return d end
	end
end
_G.NDCM_TAKE = function(CLIP, TAKE)
	local clip = CLIPS[CLIP]
	assert(clip, "CLIP: floor, sand, sand2, find or up")
	local placed = clip.place and clip.place(clip)
	if placed then print("[NDCM] " .. placed) end
	local duels = workspace:FindFirstChild("NinjaDuels")
	if duels then
		for _, d in duels:GetDescendants() do
			if d:IsA("Model") and (d.Name == "PlayerFighter" or d.Name == "AIFighter") then d:SetAttribute("NDStale", true) end
		end
	end
	clip.spec.take = 400 + TAKE
	workspace:SetAttribute("NDShots", HS:JSONEncode(clip.shots))
	workspace:SetAttribute("NDRec", string.upper(CLIP) .. "_" .. TAKE)
	workspace:SetAttribute("NDDevResult", "ready")
	workspace:SetAttribute("NDDev", HS:JSONEncode({ args = { "sceneFilm", clip.spec } }))
	if clip.outfit then
		-- the duel body comes with the base outfit (Progression off in Studio): his own,
		-- as soon as the body stands, before the first beat (the clones copy it)
		task.spawn(function()
			local Outfit = require(game.ServerScriptService.NinjaDuelServer.Outfit)
			local want = table.concat(Outfit.items(clip.outfit), ",")
			local t1 = os.clock()
			while os.clock() - t1 < 3 do -- the body may be the last take's, then a new one
				local pf = fresh("PlayerFighter")
				local worn = pf and pf:FindFirstChild("NinjaOutfit")
				if pf and not (worn and worn:GetAttribute("NinjaOutfit") == want) then
					local holder = Outfit.wear(pf, clip.outfit)
					-- (19/12 20 h 25, takes UP_2 and UP_4: the avatar turned but never
					-- ran) Parts welded on after AvatarBody.rig hand the body's network
					-- ownership back to the player (measured: nil -> VNM08080), and the
					-- server's Motor no longer moves it. As the rig does: the pieces in
					-- the fighters' group, the root the server's again.
					if holder then
						for _, p in holder:GetDescendants() do
							if p:IsA("BasePart") then p.CollisionGroup = "NinjaFighters" end
						end
					end
					local root = pf:FindFirstChild("HumanoidRootPart")
					if root then pcall(function() root:SetNetworkOwner(nil) end) end
				end
				task.wait()
			end
		end)
	end
	local t = os.clock()
	while os.clock() - t < 6 do
		local r = workspace:GetAttribute("NDDevResult")
		if r and r ~= "ready" and r ~= "" then
			local ok, d = pcall(HS.JSONDecode, HS, r)
			if ok and d.startedAt then
				local t0 = d.startedAt + (d.startsIn or 0.6)
				workspace:SetAttribute("NDCamT0", t0)
				workspace:SetAttribute("NDSceneT0", t0)
			end
			return r
		end
		task.wait(0.05)
	end
	return "no answer"
end
-- (UP_24) the scene can reuse the last take's bodies: marked stale, the lens lost
-- them. Once the scene has started, a name with a single body left is that body.
local function unstale()
	local duels = workspace:FindFirstChild("NinjaDuels")
	if not duels then return end
	for _, name in { "PlayerFighter", "AIFighter" } do
		local found = {}
		for _, d in duels:GetDescendants() do
			if d.Name == name and d:IsA("Model") then table.insert(found, d) end
		end
		if #found == 1 then found[1]:SetAttribute("NDStale", nil) end
	end
end
local take = _G.NDCM_TAKE
_G.NDCM_TAKE = function(clip, n)
	local r = take(clip, n)
	for _, dt in { 0.1, 0.3, 0.6, 1.0 } do task.delay(dt, unstale) end
	return r
end
return _G.NDCM_TAKE(CLIP, TAKE)
