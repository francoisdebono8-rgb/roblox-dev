-- (DEV 27/12, the DESIGN's V8) What the market pastes on its wall (Shared/Stall): everything it sells for Ryō, once, and nothing
-- else; the colours of a cut on one poster; what each is called; the walls of a word; what he has goes last.
local H=require("./Harness")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
local Shop=H.load("Shared/Shop")
local S=H.load("Shared/Stall")
local function all(style) local out={};for _,w in S.WORDS do for _,p in S.posters(w,style) do table.insert(out,p) end end return out end

test("everything sold for Ryō is on one poster, and one only; nothing for Robux, nothing earned, nothing everyone has but a weapon's first look",function()
	local seen={}
	for _,p in all(nil) do for _,item in p.items do
		assert(not seen[item.id],item.id.." is pasted twice");seen[item.id]=true
		assert(item.slot==p.slot and not item.robux and not item.earned and not item.hidden,item.id)
		assert(item.ryo or (S.KEPT[item.slot] and item.base),item.id.." is not for sale")
		assert(not item.none,item.id)
	end end
	local n=0
	for _,item in Shop.Items do if item.ryo and not item.hidden then n+=1;assert(seen[item.id],item.id.." is nowhere on the market") end end
	assert(n>90,tostring(n))
	assert(seen.KunaiSteel and seen.TantoWhite and not seen.TopTunicNavy and not seen.CapeVIP and not seen.AuraEmber and not seen.KunaiGold)
end)
test("a slot's word: the six of the drawing, and the frames",function()
	local names={};for i,w in S.WORDS do names[i]=w.name end
	assert(table.concat(names," ")=="Outfits Hair Chakra Poses Auras Weapons Frames")
	assert(S.wordOf("top")=="Outfit" and S.wordOf("mask")=="Outfit" and S.wordOf("hairColor")=="Hair" and S.wordOf("emote")=="Victory" and S.wordOf("gourd")=="Weapons" and S.wordOf("title")==nil and S.wordOf(nil)==nil)
	assert(S.word("Aura").name=="Auras" and S.word("nothing").id=="Outfit" and S.word(nil).id=="Outfit")
	-- (every slot sold for Ryō has its word)
	for _,item in Shop.Items do if item.ryo then assert(S.wordOf(item.slot),item.slot) end end
end)
test("the colours of a cut are together, each called by its name, else by what is seen",function()
	local by={};for _,p in all(nil) do by[p.key]=p end
	local j=by["top:TRACK JACKET"];assert(#j.items==2 and j.items[1].id=="TopTrackJacketOrange")
	assert(S.line(j,1)=="Orange, one more colour" and S.line(j,2)=="Crimson, one more colour",S.line(j,1).." / "..S.line(j,2))
	assert(S.line(by["top:SHORT HAORI"],1)=="Sky blue",S.line(by["top:SHORT HAORI"],1))
	local a,b=S.naming("GENIN TUNIC • NAVY");assert(a=="GENIN TUNIC" and b=="NAVY");a,b=S.naming("LONG CAPE");assert(a=="LONG CAPE" and b==nil);a,b=S.naming("TURTLENECK (TEAL)");assert(a=="TURTLENECK" and b=="TEAL")
	-- (two capes of one cut, two names, two prices: two posters)
	assert(#by["cape:TRAVEL CAPE"].items==1 and #by["cape:SHORT CAPE"].items==1)
	local three={slot="top",items={{slot="top",name="A (RED)"},{slot="top",name="A (BLUE)"},{slot="top",name="A (TEAL)"}}};assert(S.line(three,2)=="Blue, two more colours")
	-- what is worn is told by its colour, the rest by what it is for
	assert(S.line(by["chakra:JADE"],1)=="Your jutsu, your colour" and S.line(by["victory:TOO EASY"],1)=="For when you win" and S.line(by["hair:TWIN BUNS"],1)=="Any hair colour goes with it")
	assert(S.colour(by["victory:TOO EASY"].items[1])==nil and S.tint(by["victory:TOO EASY"].items[1])==nil)
end)
test("each piece of clothing has the word of the colour that is seen on it",function()
	local want={TopTrackJacketOrange="orange",TopMeshShirt="charcoal",TopHaori="sky blue",TopChuninVest="moss green",TopGiWhite="white",TopTurtleneckPlum="plum",TopSashTop="midnight blue",BottomHakamaNavy="navy",BottomCargo="olive",BottomLeggings="green",
		BottomWrapPants="tan",BottomWrapSkirt="rose",BottomLongShorts="blue",ArmsWarmers="white",ArmsGauntlets="brown",ArmsBracers="brick",ArmsFingerless="black",ArmsElbowPads="blue",ArmsLongSleeves="red",FeetBoots="dark brown",FeetTabi="white",FeetGeta="tan",
		FeetLegWeights="orange",FeetShinGuards="silver",FeetWrapped="cream",FeetOpenBoots="midnight blue",MaskCloth="midnight blue",MaskFox="white",MaskRespirator="grey",CapeTravel="brick",CapeShortRed="red",CapeLongWhite="white",CloakHooded="brown",ScarfRed="red",
		BackPouch="tan",BackSword="black",BackFuma="silver",HeadbandBlack="black",HeadbandRed="red",HeadbandHachimaki="white",HeadbandBandana="blue",HeadbandBow="pink",HeadbandNeck="navy",HeadbandWaist="plum"}
	local wrong={}
	for id,word in want do local got=S.colour(Shop.item(id));if got~=word then table.insert(wrong,id.." is "..tostring(got)..", not "..word) end end
	assert(#wrong==0,table.concat(wrong,"; "))
end)
test("the walls of a word: a kind has its own, none is left with a lone poster, all of them are there in order",function()
	for _,n in {7,5} do for _,w in S.WORDS do
		local posters=S.posters(w,nil)
		local walls=S.walls(posters,n)
		local i=0
		local of={};for _,p in posters do of[p.kind]=(of[p.kind] or 0)+1 end
		for _,wall in walls do
			assert(#wall.posters<=n and #wall.posters>=1,w.id)
			assert(#wall.posters>=math.min(3,of[wall.kind]),w.id..": a wall of "..#wall.posters)
			for _,p in wall.posters do i+=1;assert(p==posters[i] and p.kind==wall.kind) end
		end
		assert(i==#posters,w.id..": "..i.." of "..#posters)
	end end
	local w=S.word("Outfit")
	local walls=S.walls(S.posters(w,nil),7)
	assert(#walls[1].posters==7 and walls[1].posters[1].name=="TRACK JACKET" and #walls[2].posters==6)
	local phone=S.walls(S.posters(w,nil),5);assert(#phone[1].posters==4 and #phone[2].posters==3 and phone[1].kind==phone[2].kind,"the first wall of a kind is not the fuller")
	-- what the next one holds is said; the last one leads back to the first
	assert(S.after(w,walls,1)=="Legs" and S.after(w,walls,#walls)=="Tops",tostring(S.after(w,walls,1)))
	local head;for i,q in walls do if w.kinds[q.kind].name=="Head" then head=head or i end end
	assert(S.after(w,walls,head)=="More for the head" and S.after(w,walls,head+1)=="On the back")
	local c=S.word("Chakra");assert(S.after(c,S.walls(S.posters(c,nil),7),1)==nil)
	assert(#S.walls({},7)==0)
end)
test("what he has all of goes last; one colour of it does not; the page opens a poster on what he can still get, or wears",function()
	local style={owned={TopHaori=true,TopGiBlue=true},equipped={}}
	local list=S.posters(S.word("Outfit"),style)
	local at={};for i,p in list do at[p.key]=i end
	assert(at["top:SHORT HAORI"]==7 and at["top:TRACK JACKET"]==1 and at["top:SASH TOP"]==6 and at["bottom:HAKAMA"]==8,tostring(at["top:SHORT HAORI"]))
	local gi=list[at["top:TRAINING GI"]]
	assert(S.opens(gi,style)==1 and S.opens(gi,{owned={TopGiWhite=true}})==2 and S.opens(gi,{owned={TopGiWhite=true,TopGiBlue=true}})==1)
	style.equipped.top="TopGiBlue";assert(S.opens(gi,style)==2 and S.opens(gi,nil)==1)
	assert(S.has(style,Shop.item("TopHaori")) and S.has(nil,Shop.item("KunaiSteel")) and not S.has(style,Shop.item("TopSashTop")) and not S.has(nil,Shop.item("TopHaori")))
	local walls=S.walls(list,7)
	local w,p,c=S.find(walls,"TopGiBlue");assert(w==1 and walls[w].posters[p]==gi and c==2);assert(S.find(walls,"TopTunicNavy")==nil and S.find(walls,nil)==nil)
end)
test("how many duels won it takes",function()
	local one=Shop.duelRyo({won=true})
	assert(S.wins(1)==1 and S.wins(one)==1 and S.wins(one+1)==2 and S.wins(360)==math.ceil(360/one))
end)
print("PASS "..passed.." checks of what the market pastes")
