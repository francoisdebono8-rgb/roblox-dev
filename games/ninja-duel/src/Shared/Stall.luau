-- (DEV 27/12, the DESIGN's V8: docs/design/systeme/maquettes/a-integrer/marche*.svg) What the market of Konoha pastes on its
-- wall (Client/MarketInk): a poster for each thing it sells for Ryō, the colours of one cut together on it; a word for each
-- kind of thing, and the walls a word takes, one after the other.
-- Nothing else is there: what everyone has from the start and what is earned hang at the tailor's (Client/Dressing), what is
-- sold for Robux is in the shop: the two moneys are never on one page. (A weapon's first look is here too: nowhere else gives
-- it back.)
-- Pure: Shared/Shop has the prices and the states, the server sells.
local Shop=require(script.Parent.Shop)
local S={}
-- the six words of the drawing, and one more: three frames for the face are sold for Ryō too. A kind: its name, what is said of
-- its next wall, the slots it holds.
S.WORDS={
	{id="Outfit",name="Outfits",kinds={{name="Tops",more="More tops",slots={"top"}},{name="Legs",more="More for the legs",slots={"bottom"}},{name="Arms",more="More for the arms",slots={"arms"}},
		{name="Feet",more="More for the feet",slots={"feet"}},{name="Head",more="More for the head",slots={"headband","mask"}},{name="On the back",more="More for the back",slots={"cape","back"}}}},
	{id="Hair",name="Hair",kinds={{name="Cuts",more="More cuts",slots={"hair"}},{name="Colours",more="More colours",slots={"hairColor"}}}},
	{id="Chakra",name="Chakra",kinds={{name="Chakra",more="More chakra",slots={"chakra"}}}},
	{id="Victory",name="Poses",kinds={{name="Victory poses",more="More poses",slots={"victory"}},{name="Emotes",more="More emotes",slots={"emote"}}}},
	{id="Aura",name="Auras",kinds={{name="Auras",more="More auras",slots={"aura"}}}},
	{id="Weapons",name="Weapons",kinds={{name="Weapons",more="More weapons",slots={"kunai","shuriken","tanto","gourd"}}}},
	{id="Frames",name="Frames",kinds={{name="Frames",more="More frames",slots={"frame"}}}},
}
-- (27/12) What the shop has for Robux: the same walls, at another counter (Client/ShopInk). Its fighters are Client/ShopGoods's.
S.SHOP={
	{id="Sets",name="Outfits",kinds={{name="Outfits",more="More outfits",slots={"set"}}}},
	{id="Rare",name="Rare looks",kinds={{name="Rare looks",more="More rare looks",slots={"hairColor","chakra","frame","kunai","tanto"}}}},
}
-- whose first look is pasted too
S.KEPT={kunai=true,shuriken=true,tanto=true,gourd=true}
-- what is said of a thing whose colour is not what one asks first
S.ABOUT={hair="Any hair colour goes with it",hairColor="It goes with any cut",chakra="Your jutsu, your colour",victory="For when you win",emote="To play in the village",
	aura="In the village and in duels",kunai="The one you draw and throw",shuriken="For whoever throws shuriken",frame="Round your face, in every duel"}
S.COUNT={"one","two","three","four","five","six"}
-- the part of a look that is its colour, the first it has
S.MAIN={"Vest","Cloth","Cape","Scarf","Hair","Band","Mask","Leather","Pad","Wrap","Guard","Weights","Sheath","Paper","Wood","Metal","Sandal","Chakra","Aura","Blade","Body","Frame"}
S.SHADES={{"white",240,238,232},{"cream",226,214,180},{"silver",190,194,202},{"grey",122,126,134},{"charcoal",70,68,78},{"black",28,28,34},
	{"midnight blue",42,46,62},{"navy",42,50,92},{"blue",60,96,170},{"sky blue",168,208,226},{"teal",32,128,130},{"mint",150,210,180},{"green",46,140,60},{"forest green",52,74,52},{"olive",98,112,72},{"moss green",112,150,94},
	{"yellow",240,208,80},{"gold",208,168,84},{"orange",236,122,34},{"brick",134,66,42},{"red",190,48,46},{"rose",196,60,92},{"pink",236,150,184},{"pink",224,84,126},{"plum",120,60,120},{"violet",150,90,210},
	{"brown",104,78,58},{"dark brown",60,48,40},{"tan",150,120,86}}

-- « TRACK JACKET (CRIMSON) » → « TRACK JACKET », « CRIMSON »; « GENIN TUNIC • NAVY » the same way.
local function trim(t:string):string return (string.gsub(string.gsub(t,"^%s+",""),"%s+$","")) end
function S.naming(name:string):(string,string?)
	local cut,colour=string.match(name,"^(.-)%s*%((.-)%)%s*$")
	if cut and cut~="" then return cut,colour end
	local from,to=string.find(name,"•",1,true)
	if from and to then return trim(string.sub(name,1,from-1)),trim(string.sub(name,to+1)) end
	return name,nil
end
-- The colour of a look: {r,g,b}, nil for what has none (a gesture).
function S.tint(item):{number}?
	for _,k in S.MAIN do local c=item.colors and item.colors[k];if c then return c end end
	return nil
end
-- Its word: the nearest one (a redder pair of colours is told apart by its red and its blue).
function S.shade(c:{number}):string
	local best,far="",math.huge
	for _,q in S.SHADES do
		local mid=(c[1]+q[2])/2
		local r,g,b=c[1]-q[2],c[2]-q[3],c[3]-q[4]
		local d=(2+mid/256)*r*r+4*g*g+(2+(255-mid)/256)*b*b
		if d<far then best,far=q[1],d end
	end
	return best
end
-- What a look's colour is called: by its name, else by what is seen.
function S.colour(item):string?
	local _,said=S.naming(item.name)
	if said then return string.lower(said) end
	local c=S.tint(item)
	return if c then S.shade(c) else nil
end
-- « Indigo, two more colours »; for the rest, what it is for.
function S.line(poster,at:number):string
	local item=poster.items[at]
	local say=S.ABOUT[item.slot]
	if say then return say end
	local more=#poster.items-1
	local said=S.colour(item) or ""
	said=string.upper(string.sub(said,1,1))..string.sub(said,2)
	return if more>0 then said..", "..(S.COUNT[more] or tostring(more)).." more colour"..(if more>1 then "s" else "") else said
end

function S.has(style,item):boolean return item.base==true or (style~=nil and style.owned~=nil and style.owned[item.id]==true) end
function S.word(id:string?,words:any?):any
	local list=words or S.WORDS
	for _,w in list do if w.id==id then return w end end
	return list[1]
end
-- The word a slot is under (nil: the market sells none of it).
function S.wordOf(slot:string?):string?
	for _,w in S.WORDS do for _,k in w.kinds do if table.find(k.slots,slot) then return w.id end end end
	return nil
end
-- The posters of a word, kind by kind, in the catalogue's order; what he has already, all its colours, after what he can still
-- get. A poster: {key, slot, kind, name, items}. `robux`: the shop's counter.
function S.posters(word,style,robux:boolean?):{any}
	local out={}
	for k,kind in word.kinds do
		local wanted,his={},{}
		for _,slot in kind.slots do
			local by={}
			for _,item in Shop.inSlot(slot) do
				if if robux then item.robux~=nil else item.ryo or (S.KEPT[slot] and item.base and not item.none) then
					local name=S.naming(item.name)
					local p=by[name]
					if not p then p={key=slot..":"..name,slot=slot,kind=k,name=name,items={}};by[name]=p;table.insert(wanted,p) end
					table.insert(p.items,item)
				end
			end
		end
		for _,p in wanted do
			local all=true
			for _,item in p.items do if not S.has(style,item) then all=false end end
			table.insert(if all then his else out,p)
		end
		for _,p in his do table.insert(out,p) end
	end
	return out
end
-- The walls, `n` posters at most on each (the one he looks at is one of them): a kind never shares its wall, and the last one
-- of a kind is not left with one or two when the others can give it some.
function S.walls(posters,n:number):{any}
	local out={}
	local i=1
	while i<=#posters do
		local j=i
		while posters[j+1] and posters[j+1].kind==posters[i].kind do j+=1 end
		local all=j-i+1
		local walls=math.ceil(all/n)
		for w=0,walls-1 do
			-- (the first ones are the fuller)
			local from,to=i+math.ceil(all*w/walls),i+math.ceil(all*(w+1)/walls)-1
			table.insert(out,{kind=posters[i].kind,posters=table.move(posters,from,to,1,{})})
		end
		i=j+1
	end
	return out
end
-- What the next wall holds, in a word; nil when there is no other.
function S.after(word,walls,at:number):string?
	if #walls<2 then return nil end
	local here,next=walls[at],walls[at%#walls+1]
	local kind=word.kinds[next.kind]
	return if next.kind==here.kind then kind.more else kind.name
end
-- Where a look is: its wall, its poster on it, its colour on that.
function S.find(walls,id:string?):(number?,number?,number?)
	for w,wall in walls do for p,poster in wall.posters do for c,item in poster.items do if item.id==id then return w,p,c end end end end
	return nil,nil,nil
end
-- The colour a poster opens on: the one he wears, else the first he does not have.
function S.opens(poster,style):number
	local e=style and style.equipped
	for i,item in poster.items do if e and e[item.slot]==item.id then return i end end
	for i,item in poster.items do if not S.has(style,item) then return i end end
	return 1
end
-- How many duels won pay what he is short of (the day's first win pays more: he gets there sooner).
function S.wins(short:number):number return math.max(1,math.ceil(short/Shop.duelRyo({won=true}))) end
return S
