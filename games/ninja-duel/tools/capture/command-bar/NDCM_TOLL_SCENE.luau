-- « He wants ALL my money »: the scene of takes TOLL_814 and after.
local S = {}
S.purse = { theft = 2.74, belt = 4.26, beltSide = -1.2, hits = { 4.86, 9.03 }, ko = 10.07, toss = 11.9 }
S.shots = {
	{ name = "S1_charge", from = -3, to = 0.8, track = "foe", lh = -1.0, eye = { 4, 2.4, -9 }, fov = 38 },
	{ name = "S2_toll", from = 0.8, to = 1.78, track = "foe", lh = 0.75, front = { 8.4, 2.6, 0.1 }, toOther = true, lockFront = true, fov = 55 },
	{ name = "S3_no", from = 1.78, to = 2.36, track = "avatar", lh = 0.1, front = { 6.2, -3.4, 0.4 }, toOther = true, lockFront = true, fov = 66 },
	{ name = "S4_theft", from = 2.36, to = 3.25, track = "both", lh = -0.8, pair = { 13, 1.8, -2 }, fixed = true, fit = 1.75, maxd = 17, fov = 58, rate = 14 },
	{ name = "S5_mine", from = 3.25, to = 4.26, track = "foe", lh = 0.7, front = { 8.4, 2.4, 0 }, toOther = true, lockFront = true, fov = 55 },
	{ name = "S6_salto", from = 4.26, to = 5.12, track = "both", lh = -0.2, pair = { 14, 1.2, 1.5 }, fixed = true, fit = 1.75, maxd = 21, fov = 60, rate = 16 },
	{ name = "S7_lands", from = 5.12, to = 6.6, track = "foe", lh = -0.9, beside = { 10, 1.8, -3 }, fov = 58, rate = 18 },
	{ name = "S8_back", from = 6.6, to = 7.36, track = "foe", lh = -0.6, front = { 9, 3, -0.6 }, toOther = true, lockFront = true, fov = 48 },
	{ name = "S9_block", from = 7.36, to = 8.42, track = "both", lh = -0.8, pair = { 11, 1.6, -2 }, fixed = true, fit = 1.6, maxd = 17, fov = 58, rate = 14 },
	{ name = "S10_lift", from = 8.42, to = 9.6, track = "both", lh = -0.5, pair = { 11.5, 0.8, 2 }, fixed = true, fit = 1.6, maxd = 17, fov = 60, rate = 14 },
	{ name = "S11_kick", from = 9.6, to = 11.12, track = "both", lh = -0.7, pair = { 13.5, 1.8, -0.5 }, fixed = true, bias = 0.45, fit = 1.6, maxd = 18, fov = 60, rate = 14 },
	{ name = "S12_line", from = 11.12, to = 20, track = "avatar", lh = 0.8, front = { 10, 4, 0.8 }, lockFront = true, fov = 52 },
}
function S.spec(take)
	return {
		street = "Legion", intro = false, gap = 20, take = take, lead = 3,
		avatar = { kit = "Lion" }, foe = { kit = "Flashstep" }, koAt = 9.65, koHold = 4.5,
		beats = {
			{ t = 0.1, who = "foe", act = "run", toward = "foe", hold = 0.25 }, { t = 0.4, who = "foe", act = "stop" },
			{ t = 0.8, who = "foe", act = "say", line = "Pay the toll.", hold = 0.95 }, { t = 1.8, who = "avatar", act = "say", line = "No.", hold = 0.5 },
			{ t = 2.4, who = "foe", act = "heavy" }, { t = 3.3, who = "foe", act = "say", line = "Mine now.", hold = 0.92 },
			{ t = 4.28, who = "avatar", act = "run", toward = "foe", hold = 0.2 }, { t = 4.46, who = "avatar", act = "jump" }, { t = 4.64, who = "avatar", act = "heavy" },
			{ t = 6.6, who = "foe", act = "run", toward = "foe", hold = 0.75 }, { t = 7.35, who = "foe", act = "stop" },
			{ t = 7.4, who = "avatar", act = "guard", hold = 0.75 }, { t = 7.5, who = "foe", act = "heavy" },
			{ t = 8.42, who = "avatar", act = "run", toward = "foe", hold = 0.1 }, { t = 8.56, who = "avatar", act = "light" }, { t = 8.94, who = "avatar", act = "heavy" },
			{ t = 9.75, who = "avatar", act = "heavy" }, { t = 11.3, who = "avatar", act = "say", line = "Toll's closed.", hold = 2.4 },
		},
	}
end
return S
