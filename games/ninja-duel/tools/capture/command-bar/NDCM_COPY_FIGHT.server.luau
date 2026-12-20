-- (21 h 15, François: « montre-le plus large, la vidéo doit réellement faire 12 s,
-- ils se battent un peu au début, j'envoie ma boule de feu, il la copie puis
-- l'esquive, me la renvoie, je me la prends, quand je me relève je lui lance
-- direct le fil enflammé »)
_G.NDFightSpec = function(n, T)
	T = T or {}
	local F = T.fire0 or 2.6 -- the avatar's fireball
	local hitAt = F + 1.55 -- the copy lands on him (WIRE_11: copy cast + 0.55)
	local wire = hitAt + (T.up or 0.87)
	local fire = wire + (T.fireAfter or 0.85)
	return {
		street = "Legion", intro = false, gap = T.gap or 13, take = 600 + n,
		avatar = { kit = "Lion", nodes = { "LearnWireTrap" } }, foe = { kit = "Copycat" },
		koAt = fire - 0.2, koHold = 4.5,
		beats = {
			{ t = 0.7, who = "avatar", act = "run", toward = "foe", hold = T.runIn or 0.4 },
			{ t = 1.0, who = "foe", act = "guard" },
			{ t = 1.15, who = "avatar", act = "light" },
			{ t = 1.4, who = "avatar", act = "light" },
			{ t = 1.55, who = "foe", act = "unguard" },
			{ t = 1.58, who = "avatar", act = "guard" },
			{ t = 1.65, who = "foe", act = "light" },
			{ t = 1.9, who = "foe", act = "light" },
			{ t = 2.05, who = "avatar", act = "unguard" },
			{ t = 2.1, who = "avatar", act = "dash", toward = "away" },
			{ t = F, who = "avatar", act = "FireBloom" },
			{ t = F + 0.15, who = "foe", act = "dash", toward = "left" },
			{ t = F + 1.0, who = "foe", act = "WaterDragon" },
			{ t = F + 1.05, who = "foe", act = "say", line = "Thanks for the jutsu.", hold = 1.3 },
			{ t = wire - 0.02, who = "foe", act = "run", toward = "foe", hold = 0.6 },
			{ t = wire, who = "avatar", act = "WireTrap" },
			{ t = fire, who = "avatar", act = "PhoenixFlower" },
			{ t = fire + (T.lineAfter or 2.0), who = "avatar", act = "say", line = "Copy that.", hold = 3 },
		},
	}
end
return "fight spec ready"
