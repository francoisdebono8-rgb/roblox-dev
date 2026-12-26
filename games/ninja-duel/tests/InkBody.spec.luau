-- (DESIGN 26/12) The inked body (Client/InkBody): the line's ring and width, what gets a line inside, twelve images a
-- second, the shoulder that follows a lifted arm. How it looks is a Studio check.
local H=require("./Harness")
local fs=require("@lune/fs")
local CFrame=require("@lune/roblox").CFrame
local IB=H.load("Client/InkBody")
local passed=0
local function test(name,fn) local ok,err=pcall(fn);assert(ok,name..": "..tostring(err));passed+=1;print("PASS "..name) end
test("the line stands at the same distance all round, and its middle is him",function()
	for _,n in {IB.AROUND,IB.AROUND_SMALL} do
		local ring=IB.ring(n,3)
		assert(#ring==n)
		local x,y=0,0
		for _,v in ring do x+=v.X;y+=v.Y;assert(math.abs(math.sqrt(v.X^2+v.Y^2)-3)<1e-4) end
		assert(math.abs(x)<1e-3 and math.abs(y)<1e-3,"he is not in the middle of his line")
	end
end)
test("neither a hair nor a rope, from the smallest phone to a large screen",function()
	assert(IB.width(180)==1.5 and IB.width(4000)==4)
	assert(IB.width(650)>2.8 and IB.width(650)<3.4)
end)
test("inside, only what stands in front of him: never what a cloth covers",function()
	for _,n in {"Head","LeftHand","RightLowerArm","Head_Band_0"} do assert(IB.inner(n,false,false),n) end
	assert(IB.inner("Handle",true,false),"his hair")
	for _,n in {"UpperTorso","LeftUpperArm","RightUpperLeg","LeftFoot"} do assert(not IB.inner(n,false,false),n) end
	assert(not IB.inner("Handle",true,true),"a layered cloth has no copy of its own")
	assert(IB.inner("Head",false,true),"a dynamic head")
	assert(IB.BACK>IB.OVER*2,"the copy could come in front")
end)
test("twelve images a second",function()
	local last,n=0,0
	for i=1,60 do local now=i/60;if IB.due(last,now) then last=now;n+=1 end end
	assert(n>=10 and n<=12,n)
	assert(IB.due(5,1),"a clock that went back would freeze him")
end)
test("a lifted arm takes its shoulder along, a hanging or a level one does not",function()
	local up={RightShoulder=CFrame.Angles(math.rad(176),0,0),LeftShoulder=CFrame.Angles(math.rad(20),0,0)}
	IB.shrug(up)
	assert(up.RightShoulder.Position.X>.2 and up.RightShoulder.Position.Y>.2)
	assert(up.LeftShoulder.Position.Magnitude<1e-6)
	local other={LeftShoulder=CFrame.Angles(math.rad(176),0,0)};IB.shrug(other)
	assert(other.LeftShoulder.Position.X<-.2,"towards the outside on both sides")
end)
test("the body of a page is inked, and leaves nothing behind",function()
	local s=fs.readFile("src/Client/FightBody.luau")
	for _,w in {"Ink.new","self.ink:follow()","self.ink:fade(","self.ink:gone()","Ink.shrug(T)"} do assert(string.find(s,w,1,true),w) end
	assert(string.find(fs.readFile("src/Client/MovePreview.luau"),"body.Archivable=true",1,true),"his own body cannot be copied")
end)
print("NinjaDuel inked body: "..passed.." PASS (headless; the look is a Studio check)")
