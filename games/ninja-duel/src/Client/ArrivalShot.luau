-- (21/12, François: « la scène d'entrée pas revue ») The arrival: a new player
-- appeared at the forest's far end with a line of text and nothing else. Now
-- three short shots, once, before he takes control:
--   1. over the treetops, along the path: where he is going (the gate ahead);
--   2. low in front of him: who he is (his own avatar, in his first outfit);
--   3. behind him, rising to the walk's camera: his turn.
-- Any move, jump, key, click or touch ends it at once: it never holds him.
-- Pure (the time in, the camera out), so the tests read it; Client/ForestIntro
-- plays it. The camera stays over the path (the trees stand off it).
local Shot={}

Shot.CUTS={2.8,5.0,6.8}     -- the end of each shot, seconds
Shot.GRACE=.35              -- a key still down from the loading screen skips nothing
Shot.WALK={back=12.5,up=5}  -- where the walk's own camera takes over

local function ease(x) x=math.clamp(x,0,1) return x*x*(3-2*x) end
local function mix(a,b,x) return a+(b-a)*x end

function Shot.length() return Shot.CUTS[#Shot.CUTS] end
-- Which shot is on at `t`, and how far through it (0..1); nil once over.
function Shot.part(t)
	local from=0
	for i,to in Shot.CUTS do
		if t<to then return i,(t-from)/(to-from) end
		from=to
	end
	return nil,1
end
-- The camera at `t`: its place, the point it looks at, its field of view.
-- `at` his root, `ahead` the way to the gate (flat, unit).
function Shot.view(t,at,ahead)
	local i,k=Shot.part(t)
	if not i then return nil end
	local up=Vector3.new(0,1,0)
	local side=Vector3.new(-ahead.Z,0,ahead.X)
	if i==1 then
		local e=ease(k)
		local eye=at-ahead*mix(30,14,e)+up*mix(34,20,e)
		return eye,at+ahead*90+up*mix(10,6,e),mix(62,56,e)
	elseif i==2 then
		-- his face, from under his eyes: a slow push in
		local eye=at+ahead*mix(9.5,7.2,k)+side*1.8+up*mix(.2,.9,k)
		return eye,at+up*1.7,mix(46,42,k)
	end
	local e=ease(k)
	local eye=at-ahead*mix(6.5,Shot.WALK.back,e)+up*mix(1.2,Shot.WALK.up,e)
	return eye,at+ahead*mix(14,6,e)+up*2,mix(58,70,e)
end
-- Whether what he did at `t` ends it.
function Shot.skipped(t,moving,pressed) return t>=Shot.GRACE and (moving==true or pressed==true) end

return Shot
