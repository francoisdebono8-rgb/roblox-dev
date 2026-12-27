-- Semantic bindings shared by client, HUD and QA.
-- Keyboard is grouped around WASD so combat never needs a reach across the board;
-- PS5: the face buttons keep the existing layout; R1 modifies jutsu.
local Controls = {
	Keyboard = {
		-- Home row first: the actions used constantly sit under the left hand and
		-- the mouse, and substitution stays deliberately out of the way on X.
		Light = Enum.UserInputType.MouseButton1,
		Heavy = Enum.UserInputType.MouseButton2,
		Jump = Enum.KeyCode.Space,
		Dodge = Enum.KeyCode.Q,
		Guard = Enum.KeyCode.F,
		Grab = Enum.KeyCode.V,
		Tool = Enum.KeyCode.R,
		-- Chakra button (user 29/10): held, the press it is held with is infused
		-- (a strike, a jump, a dodge, the tool). Pad: L2.
		Chakra = Enum.KeyCode.Z,
		Pursuit = Enum.KeyCode.E,
		Substitute = Enum.KeyCode.X,
		Feint = Enum.KeyCode.G,
		WallDetach = Enum.KeyCode.C,
		Lock = Enum.KeyCode.LeftShift,
		Sprint = Enum.KeyCode.LeftControl,
		Technique5 = Enum.KeyCode.Five,
		Awaken = Enum.KeyCode.T,
		-- The ultimate (stage 6): its bar full, one blow opens the sequence. Pad R1 + L1.
		Ultimate = Enum.KeyCode.Y,
		-- Draw / sheathe a kunai (any fighter, DEC-030); R then throws it.
		Arm = Enum.KeyCode.B,
		-- (Audit 04/11) Escape is Roblox's own menu: the game never receives it.
		Skip = Enum.KeyCode.Backspace,
	},
	Gamepad = {
		Light = Enum.KeyCode.ButtonX,
		Heavy = Enum.KeyCode.ButtonY,
		Jump = Enum.KeyCode.ButtonA,
		Dodge = Enum.KeyCode.ButtonB,
		Guard = Enum.KeyCode.ButtonL1,
		Tool = Enum.KeyCode.ButtonR2,
		-- (User 29/10) The chakra button: held, the next press is infused
		-- (ChakraFlow). Grab moved to L1 + □ as in Storm (Input).
		Chakra = Enum.KeyCode.ButtonL2,
		Lock = Enum.KeyCode.ButtonR3,
		Sprint = Enum.KeyCode.ButtonL3,
		Modifier = Enum.KeyCode.ButtonR1,
		Technique5 = Enum.KeyCode.DPadUp,
		Awaken = Enum.KeyCode.DPadDown,
		Arm = Enum.KeyCode.DPadLeft,
		-- Re-engage on a pad is never a D-pad press (CORE_COMBAT_CONVERGENCE_2 §3):
		-- × chases inside a chase window (Input), and outside one a dodge (○)
		-- toward a locked opponent while sprinting (L3) is the chakra dash (the
		-- server reads the sprint and the stick: Brawler.dashIntent).
		Substitute = Enum.KeyCode.DPadRight,
		Skip = Enum.KeyCode.ButtonSelect,
	},
	-- Human-readable key names so HUD and tutorial copy cannot drift from bindings.
	KeyLabel = {
		Light = "LMB", Heavy = "RMB", Jump = "SPACE", Dodge = "Q", Guard = "F",
		-- (05/11) The escape is taught on the dodge key (Q while hit, Combat:request);
		-- X still does it.
		Grab = "V", Tool = "R", Chakra = "Z", Pursuit = "E", Substitute = "Q", Feint = "G",
		WallDetach = "C", Seals = "C + 1-4", Lock = "SHIFT", Sprint = "SHIFT", Technique5 = "5", Awaken = "T", Ultimate = "Y", Arm = "B", Skip = "BACKSPACE", ChakraLoad = "Z + action",
	},
	-- HUD copy for the keyboard layout, kept next to the bindings it documents.
	Hint = "LMB light \u{00B7} RMB heavy",
	Help = "WASD move   SPACE jump   Q dodge (hit: escape)   LMB light   RMB heavy   F guard   V grab / throw break   E re-engage (chase / chakra dash)   R tool   hold Z + any action: chakra-infused (strike, heavy, jump, dodge, tool)   G feint   T awaken   Y ultimate (bar full)   B kunai (draw / sheathe, R throws it)   SHIFT held: run   SHIFT tapped: lock   1-4 jutsu   hold C + 1-4 (Gaara 1-5): seal jutsu",
	-- The directional combo grammar, shared by every fighter.
	-- The string's routes on buttons (04/11, user: « le plus simple à faire et
	-- à jouer, sans perdre de mouvement »; Brawler.buttonRoute): no direction.
	Grammar = "CLEAN HITS  1 hit → RMB: heavy  |  2 hits → RMB: launch · Q: around · SPACE: rising · R: retreat  |  3 hits → RMB: low  |  air hit → RMB: spike · Q: switch · SPACE: drive",
	GrammarPad = "CLEAN HITS  1 hit → △: heavy  |  2 hits → △: launch · ○: around · ×: rising · R2: retreat  |  3 hits → △: low  |  air hit → △: spike · ○: switch · ×: drive",
	-- (05/11, user on the pad) One meaning per chord: R1 + L1 is the ultimate,
	-- the seal jutsu are L2 + R1 (chakra + jutsu), the escape is ○ while hit.
	HelpPad = "L move · L3 sprint   R camera · R3 lock   □ light   △ heavy   ○ dodge (hit: escape)   × jump / chase   sprint + ○ toward: chakra dash   L1 guard   L1 + □ grab   R2 tool   hold L2 + any action: chakra-infused   R1 + □/△/○/×: jutsu 1-4   hold L2 + R1 + □/△/○/× (Gaara: D-pad ↑ too): seal jutsu   R1 + L1 ultimate (bar full)   R1 + R2 feint   D-pad ← kunai · ↓ awaken · ↑ jutsu 5",
	PadLabel = {Light="□",Heavy="△",Dodge="○",Jump="×",Guard="L1",Modifier="R1",Grab="L1 + □",Tool="R2",Chakra="L2",Sprint="L3",Lock="R3",Pursuit="×",Dash="L3 + ○",Substitute="○",Arm="D-pad ←",Feint="R1 + R2",WallDetach="R1 + L1",Ultimate="R1 + L1",ChakraLoad="L2 + action",Seals="L2 + R1 + □△○×",
		Technique5="D-pad ↑",Awaken="D-pad ↓",Skip="TOUCHPAD"},
	-- (Stage 6) One order for everyone: □ pressure, △ signature, ○ movement
	-- or defence, × control or combo.
	TechniquePad = {"R1 + □","R1 + △","R1 + ○","R1 + ×","D-pad ↑"},
}

-- (24/12, DEC-070) The pad in hand. The labels are written for a PlayStation's (□ △ ○
-- ×, L1, R1…), as the duel always was; the village said « A », « X », « Y », « B »,
-- another pad's. On an Xbox's they are read as its letters. `Controls.face("A")`: the
-- button by its place (A the bottom one, B the right, X the left, Y the top).
Controls.PadFace={"□","△","○","×","D↑"}
Controls.padStyle="ps"
local PS={A="×",B="○",X="□",Y="△"}
local XBOX={["□"]="X",["△"]="Y",["○"]="B",["×"]="A"}
local SHOULDER={L1="LB",R1="RB",L2="LT",R2="RT",L3="LS",R3="RS",OPTIONS="MENU",TOUCHPAD="VIEW"}
function Controls.face(letter) return if Controls.padStyle=="xbox" then letter else PS[letter] or letter end
-- (pure) A line that names pad buttons, for the pad in hand.
function Controls.padText(text,style)
	if (style or Controls.padStyle)~="xbox" or type(text)~="string" then return text end
	for from,to in XBOX do text=string.gsub(text,from,to) end
	return (string.gsub(text,"%f[%w](%u+%d?)%f[%W]",function(w) return SHOULDER[w] end))
end
-- `read(KeyCode)`: UserInputService:GetStringForKeyCode, which answers for the pad
-- connected last (« ButtonCross » on a PlayStation's). Returns the style, and puts the
-- labels in it.
local WRITTEN=nil
function Controls.usePad(read)
	local ok,name=pcall(read,Enum.KeyCode.ButtonA)
	local style=if ok and name=="ButtonA" then "xbox" else "ps"
	if not WRITTEN then
		WRITTEN={PadLabel=table.clone(Controls.PadLabel),TechniquePad=table.clone(Controls.TechniquePad),PadFace=table.clone(Controls.PadFace),HelpPad=Controls.HelpPad,GrammarPad=Controls.GrammarPad}
	end
	if style==Controls.padStyle then return style end
	Controls.padStyle=style
	for _,key in {"PadLabel","TechniquePad","PadFace"} do for k,v in WRITTEN[key] do Controls[key][k]=Controls.padText(v,style) end end
	Controls.HelpPad=Controls.padText(WRITTEN.HelpPad,style);Controls.GrammarPad=Controls.padText(WRITTEN.GrammarPad,style)
	return style
end

function Controls.comboHelp(graph,pad)
 local K,P=Controls.KeyLabel,Controls.PadLabel
 local heavy=if pad then P.Heavy else K.Heavy
 local dodge=if pad then P.Dodge else K.Dodge
 local jump=if pad then P.Jump else K.Jump
 local tool=if pad then P.Tool else K.Tool
 local routes=graph.routes or {}
 local parts={"CLEAN HITS"}
 if graph.heavyAfterOne then table.insert(parts,"1 hit → "..heavy..": heavy") end
 local two={heavy..": launch"}
 if routes.side then table.insert(two,dodge..": around") end
 if routes.up then table.insert(two,jump..": rising") end
 if graph.disengage then table.insert(two,tool..": retreat") end
 table.insert(parts,"2 hits → "..table.concat(two," · "))
 if routes.down then table.insert(parts,"3 hits → "..heavy..": low") end
 local air={}
 if routes.airDown then table.insert(air,heavy..": spike") end
 if routes.airSide then table.insert(air,dodge..": switch") end
 if routes.airUp then table.insert(air,jump..": drive") end
 if #air>0 then table.insert(parts,"air hit → "..table.concat(air," · ")) end
 return table.concat(parts,"  ·  ")
end

-- (Studio audit 03/11, a French Mac: bug B01) Roblox reads letter keys by
-- their place on the keyboard (KeyCode.W is the key left of E), so on an
-- AZERTY keyboard the dodge (KeyCode.Q) is the key labelled A and the
-- chakra (KeyCode.Z) the one labelled W, while the help, the HUD and the
-- tutorial said "Q dodge", "hold Z": the player pressed Q and moved left.
-- The client reads its own labels (UserInputService:GetStringForKeyCode)
-- and every text naming a key is shown with them.
local LETTERS={"W","A","S","D","Q","Z","E","F","V","R","X","G","T","Y","B","C"}
function Controls.localize(text,map)
	map=map or Controls.layout
	if not map or type(text)~="string" then return text end
	text=text:gsub("%f[%w]WASD%f[%W]",function() return (map.W or "W")..(map.A or "A")..(map.S or "S")..(map.D or "D") end)
	-- "A" alone is the article ("RASENGAN • A CLONE FOR IT"): no text names
	-- the left key by itself, only inside WASD.
	return (text:gsub("%f[%w](%u)%f[%W]",function(c) return if c=="A" then c else map[c] or c end))
end
-- (27/12) What a page writes on a key it draws: the letter printed on the one the game calls `letter` (« Q », the next
-- wall, is his A).
function Controls.cap(letter) return Controls.layout and Controls.layout[letter] or letter end
-- (27/12) A move's key is found by its place, the map's by its letter. On a French keyboard the M is right of the L, where
-- Roblox says Semicolon, and its KeyCode.M is the comma: he pressed M and no map came.
local ELSEWHERE={"Semicolon","Comma","Period","Slash","Quote","LeftBracket","RightBracket","BackSlash","Minus","Equals"}
function Controls.isMap(code) return code~=nil and (code==Enum.KeyCode.M or code==Controls.mapKey) end
-- stringFor(KeyCode) -> the label on this keyboard. Returns true when the
-- layout differs from the one the texts are written for (QWERTY).
function Controls.useLayout(stringFor)
	local map,changed={},false
	Controls.mapKey=nil
	local function printed(k) local ok,label=pcall(stringFor,Enum.KeyCode[k]);return if ok and type(label)=="string" then string.upper(label) else nil end
	if printed("M")~="M" then
		for _,k in ELSEWHERE do if printed(k)=="M" then Controls.mapKey=Enum.KeyCode[k];break end end
	end
	for _,k in LETTERS do
		local ok,label=pcall(stringFor,Enum.KeyCode[k])
		if ok and type(label)=="string" and #label==1 then
			map[k]=string.upper(label)
			if map[k]~=k then changed=true end
		end
	end
	if not changed then return false end
	Controls.layout=map
	for action,label in Controls.KeyLabel do Controls.KeyLabel[action]=Controls.localize(label,map) end
	Controls.Help=Controls.localize(Controls.Help,map)
	Controls.Grammar=Controls.localize(Controls.Grammar,map)
	return true
end
function Controls.isGamepad(kind)
 return kind~=nil and kind.Name:match("^Gamepad")~=nil
end
return Controls
