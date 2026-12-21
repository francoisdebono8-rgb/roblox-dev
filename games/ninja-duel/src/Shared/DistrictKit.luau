-- (20/12, DEC-061, KONOHA-002; François: « pour les quartiers je n'ai pas la
-- prétention de pouvoir en créer un, mais il existe des piliers de référence
-- j'imagine ») The village district by district, as the beautiful places of
-- Roblox are made: a modular kit of pieces drawn in Blender at the game's
-- scale (DEC-060), checked by eye on the reference boards, uploaded once,
-- placed by hand. Not generated: where a district is done, the houses and
-- props the generator put there (Server/Hub) go, and its own pieces stand
-- in their place; they stop a body by their own mesh (no box beside the
-- drawing) and a fighter runs on the walls the kit says are walls.
--
-- The ANIMATEUR draws the pieces (docs/reports/konoha-kit/: the boards, the
-- three pillars of DEC-061); their numbers come here once uploaded. A
-- district is built only once François has seen its fixed views (the
-- OUTILLEUR's planches) and said yes: `enabled`.
--
-- Pieces[name]:
--   mesh       its render mesh (rbxassetid://…), at the game's size
--   asset      instead of mesh (21/12, François: « je suis d'accord qu'on en
--              importe », trees first): a whole Model from the Creator Store,
--              taken on his account. Everything in it but its shapes and looks
--              is thrown away (Server/District: no script of anyone runs here).
--   source     with asset: its page and its author, to know what we use
--   texture    (optional) its colour map (rbxassetid://…)
--   solid      "mesh": stops a body by its own shape (precise convex
--              decomposition); "box": by its bounding box (a crate); "none":
--              walked through (a curtain, a hanging sign)
--   wall       (optional) a fighter runs and stands on it (NinjaWall)
--   breakable  (optional) its toughness: a street duel breaks it
--              (WorldBreakable), the duel's end puts it back
-- Districts[i]:
--   id, name   its id (the street's key in HubMap.Streets where it has one)
--   area       {x0, z0, x1, z1}: the world rectangle it owns (after the
--              village's scale); what the generator put inside goes
--   placed     {{piece=name, at=CFrame (world)}, …}
--   enabled    built in the game (François's yes on its planches)
--   sweep      (optional, DEC-062) the village's other folders it replaces
--              in its area, beyond the houses: {"Forest"} for a forest zone.
--              What the game needs there (a camp, a trigger) is marked
--              NinjaKeep and stays.
-- (DEC-062) A "district" is any zone made by hand from the kit: a street, the
-- forest outside the great gate, the gate itself, the Hokage cliff.
local DistrictKit={}

DistrictKit.SOLIDS={mesh=true,box=true,none=true}

DistrictKit.Pieces={}

-- The pilot (DEC-061): the back alleys and Ichiraku's street, empty until the
-- ANIMATEUR's first pieces are uploaded.
DistrictKit.Districts={}

function DistrictKit.piece(name) return name and DistrictKit.Pieces[name] or nil end
local function id(v) return type(v)=="string" and string.match(v,"^rbxassetid://%d+$")~=nil end
-- A piece the builder can make: what a test asks of the data.
function DistrictKit.complete(piece)
	if type(piece)=="table" and piece.asset~=nil then
		return piece.mesh==nil and id(piece.asset) and type(piece.source)=="string" and #piece.source>0
			and DistrictKit.SOLIDS[piece.solid or "mesh"]==true
			and (piece.breakable==nil or (type(piece.breakable)=="number" and piece.breakable>0))
	end
	return type(piece)=="table" and id(piece.mesh) and (piece.texture==nil or id(piece.texture))
		and DistrictKit.SOLIDS[piece.solid or "mesh"]==true
		and (piece.breakable==nil or (type(piece.breakable)=="number" and piece.breakable>0))
end
-- Whether (x, z) is inside a district's area.
function DistrictKit.inside(district,x,z)
	local a=district.area
	return a~=nil and x>=math.min(a[1],a[3]) and x<=math.max(a[1],a[3]) and z>=math.min(a[2],a[4]) and z<=math.max(a[2],a[4])
end

return DistrictKit
