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
			{ name = "S5_wrong", from = 3.3, to = 5.02, kind = "anchor", eye = { 4.5, 5.0, 14.5 }, look = { 0, 5.5, -10.5 }, fov = 30, fov2 = 27 }, -- (SAND2_3) x 4.5: Gaara's hair no longer over the bubble; on to the contact
			-- tight side on: the Chidori into the sand, the shield breaks
			{ name = "S6_break", from = 5.02, to = 5.35, kind = "two", side = 0, d = 8, h = 1, lh = 0.5, fov = 55, rate = 8 }, -- from the contact: at the release the pair is 8 studs apart (the log in an empty frame)
			-- wider: the spinning kick, Gaara thrown
			{ name = "S7_kick", from = 5.35, to = 6.6, kind = "two", side = 0, d = 11, h = 1.5, lh = 0.5, fov = 60, rate = 6 },
			-- behind where he lands: he flies at the lens, the avatar standing
			{ name = "S8_end", from = 6.6, to = 8.6, kind = "anchor", eye = { 1.5, 5.2, 32.5 }, look = { 0, 2.8, 3.5 }, fov = 40, fov2 = 30 },
		},
		outfit = { top = "TopTunicBlack", bottom = "BottomPantsDark", arms = "ArmsGuards", feet = "FeetSandals", headband = "HeadbandBlue" },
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
		spec = { street = "GentleFist", avatar = { kit = "Lion", nodes = { "ChidoriFocus", "WallChidori" } },
			foe = { kit = "Leaf" },
			koAtEnd = true, koAt = 4.0, koHold = 5,
			-- v3 (21 h): the exchange first. The avatar attacks, Lee guards; Lee's
			-- string lands (too fast); his Dynamic Entry throws him toward the
			-- hall (about 10 studs left to sprint: 46 studs/s within 6, a high climb)
			beats = {
				{ t = 0.0, who = "foe", act = "guard" },
				{ t = 0.1, who = "avatar", act = "light" }, -- blocked
				{ t = 0.4, who = "avatar", act = "light" }, -- blocked
				{ t = 0.65, who = "foe", act = "unguard" },
				{ t = 0.7, who = "foe", act = "light" }, -- Lee's string: too fast
				{ t = 0.75, who = "foe", act = "say", line = "Too slow!", hold = 1.0 },
				{ t = 0.95, who = "foe", act = "light" },
				{ t = 1.2, who = "foe", act = "light" },
				{ t = 1.5, who = "foe", act = "DynamicEntry" }, -- thrown toward the hall
				{ t = 2.6, who = "avatar", act = "run", toward = { -1, 0, 0 }, hold = 1.4 }, -- CTRL + W into the front
				{ t = 3.3, who = "avatar", act = "Chidori" }, -- 2 / R1 + △ on the wall: 0.3 s
				{ t = 3.35, who = "avatar", act = "say", line = "Up here.", hold = 0.9 },
				{ t = 3.5, who = "foe", act = "walk", toward = "left", hold = 0.2 }, -- Lee looks for him on the ground
				{ t = 3.8, who = "foe", act = "walk", toward = "right", hold = 0.2 },
				{ t = 4.05, who = "avatar", act = "light" }, -- LMB / □ from the wall: the dive
				{ t = 5.4, who = "avatar", act = "say", line = "Always look up.", hold = 1.6 },
			} },
		shots = {
			-- over Lee's shoulder: the avatar attacks, Lee's guard takes it
			{ name = "P1_attack", from = 0, to = 0.7, kind = "front", who = "avatar", d = 6.5, off = 2, h = 0.5, lh = 0, fov = 60, lock = true },
			-- reverse, over the avatar's shoulder: Lee's string, « Too slow! »
			{ name = "P2_lee", from = 0.7, to = 1.5, kind = "front", who = "foe", d = 6.5, off = -2, h = 0.5, lh = 0, fov = 60, lock = true },
			-- side on, wide: the Dynamic Entry, the avatar thrown toward the hall
			{ name = "P3_thrown", from = 1.5, to = 2.6, kind = "two", side = 0, d = 14, h = 2, lh = 1, fov = 64, rate = 4 },
			-- along the front: he runs in and climbs it, whole, no cut
			{ name = "P4_climb", from = 2.6, to = 3.4, kind = "anchor", eye = { 8, 7, -19.4 }, look = { 0, 9, -22.7 }, fov = 66 },
			-- from below, beside him: the Chidori forms, « Up here. »
			{ name = "P5_charge", from = 3.4, to = 4.0, kind = "anchor", eye = { 5.5, 1.2, -21.5 }, look = { 0, 10.5, -22.8 }, fov = 72, fov2 = 62 }, -- (21 h 51) also the cold open of the edit
			-- LOOK UP: low behind Lee, the avatar up the front, the dive at the lens (UP_6 S3)
			{ name = "P6_lookup", from = 4.0, to = 4.45, kind = "anchor", eye = { 3.5, 3, 9.5 }, look = { 0, 8.5, -21.5 }, fov = 42 },
			-- the impact, side on (UP_6 S4)
			{ name = "P7_impact", from = 4.45, to = 5.2, kind = "two", side = 0, d = 11, h = 1.5, lh = 0.5, fov = 60, rate = 6 },
			-- the line; off 4: Lee flies along his facing (UP_6: over the lens until 0.7 s after)
			{ name = "P8_end", from = 5.2, to = 7.4, kind = "front", who = "avatar", d = 11, off = 4, h = 0, lh = 1.2, fov = 62, rate = 3 },
		},
		-- the hall's front, found from the place's centre: the avatar 24 studs
		-- from it, Lee 12 further, on the line out of it
		place = function(c)
			local HubMap = require(game.ReplicatedStorage:FindFirstChild("HubMap", true))
			local site
			for _, s in HubMap.Streets do if s.key == c.spec.street then site = s end end
			local o = HubMap.Origin + site.at
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { workspace:FindFirstChild("NinjaDuels") }
			local hit = workspace:Raycast(o + Vector3.new(0, 8, 0), Vector3.new(-site.radius - 4, 0, 0), rp)
			assert(hit and hit.Instance:GetAttribute("NinjaWall"), "no climbable front west of the Hyūga centre")
			local face = hit.Position.X - o.X
			c.spec.avatar.at = { face + 22, 0, 0 }
			c.spec.foe.at = { face + 27, 0, 0 }
			return string.format("front %.1f studs west of the centre (%s)", -face, hit.Instance:GetFullName())
		end,
		-- (20 h 23, François: the bare arms read as separate balls, R15's three
		-- rigid pieces) sleeves and forearm guards, until the ANIMATEUR's fix
		outfit = { top = "TopTunicBlack", bottom = "BottomPantsDark", arms = "ArmsGuards", feet = "FeetSandals", headband = "HeadbandBlue" },
	},
}

-- (19/12 21 h 10, François: « on met en place pour que ça soit rapide ») Run this
-- file once per Play: it keeps the takes in _G.NDCM_TAKE; then each take is
-- one line in the server command bar: return _G.NDCM_TAKE("sand2", 1)
_G.NDCM_CLIPS = CLIPS
_G.NDCM_TAKE = function(CLIP, TAKE)
	local clip = CLIPS[CLIP]
	assert(clip, "CLIP: floor, sand, sand2, find or up")
	local placed = clip.place and clip.place(clip)
	if placed then print("[NDCM] " .. placed) end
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
				local nd = workspace:FindFirstChild("NinjaDuels")
				local pf = nd and nd:FindFirstChild("PlayerFighter", true)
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
return _G.NDCM_TAKE(CLIP, TAKE)
