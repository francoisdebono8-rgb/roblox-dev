local fs=require("@lune/fs");local serde=require("@lune/serde")
local H=require("../tests/Harness")
local A=H.load("Client/AuthoredMotion")
local out={}
for _,c in {"Victory.KunaiTwirl","Victory.Bow","Emote.Laugh","Emote.HandSeals","Emote.Stretch","Emote.Meditate","Emote.PushUps","Emote.Wave"} do
	local L=A.length(c);local o={}
	for i=0,24 do local p={};for n,cf in A.sample(c,L*i/24) or {} do p[n]={cf:GetComponents()} end;o[i+1]={t=L*i/24,j=p} end
	out[c]=o
end
fs.writeFile("/tmp/dz/poses_more.json",serde.encode("json",out))
