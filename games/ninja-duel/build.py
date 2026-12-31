"""Build reviewed Ninja Duel sources plus explicitly extracted donor assets."""
from pathlib import Path
import argparse
import hashlib
import json
import re
import xml.etree.ElementTree as ET
import shutil

ROOT = Path(__file__).resolve().parent
parser = argparse.ArgumentParser()
parser.add_argument('--qa', action='store_true')
parser.add_argument('--debug', action='store_true', help='Separate Studio-only inspector place; no automatic native QA')
parser.add_argument('--capture', action='store_true', help='Filming place: the Debug place plus the capture tools (tools/capture/studio); never the release')
# (19/12, audit du code B1) a release whose suites could not run is refused unless asked
parser.add_argument('--allow-untested', action='store_true', help='Release only: write it even when the automated suites are SKIPPED (luau/lune missing)')
args = parser.parse_args()
import sys
# (19/12, audit du code B3: « les contrôles de build.py reposent sur des
# assert, désactivés par python -O ») a check that stops the build whatever
# the interpreter's flags.
def check(condition,message):
    if not condition: sys.exit('Build refused: '+message)
if args.qa+args.debug+args.capture>1: parser.error('choose one profile: --debug, --qa or --capture')
# One source, four variants of the same commit (issue #45): release (GAME),
# debug (DEV), qa (QA) and capture (FILM). They all embed the same runtime
# sources; only the Studio-only tools differ. runtimeFingerprint (below) is the
# hash of what the release ships, identical in every profile of one commit.
PROFILE='qa' if args.qa else 'capture' if args.capture else 'debug' if args.debug else 'release'
STUDIO_ONLY=PROFILE!='release'
# Studio-only modules: Debug and QA places, never the normal build
# (tests/test_build_isolation.py). Inspector: DevHooks, CombatInspector,
# CombatDebug. Codex's dev tools (docs/tools/DEVTOOLS.md): F6 panel, setups,
# profiler, report, self-test, and the optional chakra lab (Chakra*).
# (19/12, audit du code B4: « un nouveau DevXxx.luau oublié part en release »)
# besides this list, every source whose name starts with Dev is Studio-only
# by convention (dev_tool below).
DEBUG_SOURCES={'DevHooks.luau','CombatInspector.luau','CombatDebug.client.luau',
    'DevTools.luau','DevCommands.luau','DevScenarios.luau','DevProfiler.luau','DevReport.luau','DevQA.luau','DevMetrics.luau',
    'DevClient.luau','DevVolumes.luau','DevVisual.luau','ChakraLab.luau','ChakraDev.luau','ChakraStudioView.luau','ChakraStudioQA.luau','DevRosterCheck.luau','DevGateCheck.luau','DevFlight.luau','TutorialBot.luau','TutorialProbe.luau','Repro.luau','DevChallengeFilm.luau','DevSceneFilm.luau'}
def dev_tool(p):
    return p.name in DEBUG_SOURCES or p.name.startswith('Dev')
# (26/12) What the place does not carry: data nothing in it can read. The sources keep it (their generators
# write them); every player downloaded it, 11 MB of 48, and unpacked it at every arrival.
#   clips    one written again under its name in a later file: the files are laid in the order of their
#            indexes and the last one wins (Client/AuthoredClips, Client/AuthoredJutsu over it: AuthoredMotion)
#   models   of the village before François's, those his does not ask for (Shared/RoundVillage.Models)
#   KK1      the maquette his village replaced (Shared/DistrictKit)
# Same clips on screen, checked below at every build, and on the four places by tests/test_build_isolation.py.
def source_text(relative): return (ROOT/relative).read_text(encoding='utf-8')
CLIP=re.compile(r'^\t\["([^"]+)"\]=\{.*?^\t\}\},\n',re.M|re.S)
MODEL=re.compile(r'^\t\{"([^"]+)",\{name=.*?"\}\},\n',re.M|re.S)
SLIM={} # source path -> its text in the place
LEFT_OUT=set()
def visible(texts):
    """The clips the game plays: {name: text}, `texts` the files in the order they are laid."""
    return {m.group(1):m.group(0) for text in texts for m in CLIP.finditer(text)}
def slim_clips():
    files=['src/Client/'+n+'.luau' for index in ('AuthoredClips','AuthoredJutsu')
           for n in re.findall(r'require\(script\.Parent\.('+index+r'\d+[a-z]?)\)',source_text('src/Client/'+index+'.luau'))]
    texts=[source_text(f) for f in files]
    check(sum(len(CLIP.findall(t)) for t in texts)==sum(len(re.findall(r'^\t\["',t,re.M)) for t in texts),'a clip file is not written as the others: its clips cannot be told apart')
    last={m.group(1):(i,m.start()) for i,t in enumerate(texts) for m in CLIP.finditer(t)}
    gone=weight=0
    for i,(f,t) in enumerate(zip(files,texts)):
        def keep(m):
            return m.group(0) if last[m.group(1)]==(i,m.start()) else ''
        slim=CLIP.sub(keep,t)
        if slim!=t:
            gone+=len(CLIP.findall(t))-len(CLIP.findall(slim));weight+=len(t)-len(slim)
            SLIM[f]=slim
    after=[SLIM.get(f,t) for f,t in zip(files,texts)]
    check(visible(after)==visible(texts) and sum(len(CLIP.findall(t)) for t in after)==len(last),'the clips left in the place are not those the game plays')
    return f'{gone} clips a later file replaces ({weight/1e6:.1f} MB)'
def slim_village():
    his='\nDistrictKit.KONOHA_V2=true\n' in source_text('src/Shared/DistrictKit.luau')
    there=his and re.search(r'^\t\tRound = true \},',source_text('src/Shared/Config.luau'),re.M)
    said=[]
    if his:
        LEFT_OUT.update({'src/Shared/KonohaKK1.luau','src/Shared/KonohaKK1Ground.luau'})
        said.append(f'the KK1 maquette ({sum((ROOT/f).stat().st_size for f in LEFT_OUT)/1e6:.1f} MB)')
    if there:
        found=re.search(r'^R\.Models=\{([^}]*)\}',source_text('src/Shared/RoundVillage.luau'),re.M)
        names=set(re.findall(r'(\w+)=true',found.group(1))) if found else set()
        check(names,'Shared/RoundVillage.Models does not say which models of the village before stay')
        gone=set();kept=set();weight=0
        for p in sorted((ROOT/'src/Client').glob('HubMeshData*.luau')):
            if not p.stem[len('HubMeshData'):].isdigit(): continue
            t=p.read_text(encoding='utf-8')
            check(len(MODEL.findall(t))==len(re.findall(r'^\t\{"',t,re.M)),p.name+' is not written as the others: its models cannot be told apart')
            for name in MODEL.findall(t): (kept if name in names else gone).add(name)
            slim=MODEL.sub(lambda m:m.group(0) if m.group(1) in names else '',t)
            if slim!=t: weight+=len(t)-len(slim);SLIM[p.relative_to(ROOT).as_posix()]=slim
        check(kept==names,'models named by Shared/RoundVillage.Models and not drawn: '+', '.join(sorted(names-kept)))
        said.append(f'{len(gone)} models of the village before ({weight/1e6:.1f} MB)')
    return ', '.join(said)
print('Left out of the place:',', '.join(x for x in (slim_clips(),slim_village()) if x))
def path_of(p): return p.relative_to(ROOT).as_posix()
def shipped(p):
    """A source as the place carries it."""
    return SLIM.get(path_of(p)) or p.read_text(encoding='utf-8')
def included(p):
    return (args.qa or p.stem!='NativeQA') and (STUDIO_ONLY or not dev_tool(p)) and path_of(p) not in LEFT_OUT
def runtime(p):
    return p.stem!='NativeQA' and not dev_tool(p) and path_of(p) not in LEFT_OUT
# The capture tools (ported 07/11 from claude/ninja-duel-tutorial-v2
# tools/marketing/factory/studio, see tools/capture/README.md): where each one
# lives in the filming place, as the CLIPS factory's make_clip_place.py put them.
CAPTURE=ROOT/'tools/capture/studio'
CAPTURE_LAYOUT=[('ReplicatedStorage','ModuleScript','ClipKit','ClipKit.client.luau'),('ReplicatedStorage','ModuleScript','HiraishinKunai','HiraishinKunai.luau'),
    ('ServerStorage','ModuleScript','ShotRunner','ShotRunner.server.luau'),('ServerStorage','ModuleScript','Sets','Sets.luau'),('ServerStorage','ModuleScript','SetSnapshot','SetSnapshot.luau'),
    ('ServerScriptService','Script','NDFactoryBoot','NDFactoryBoot.server.luau'),
    # (13/11) the filming assistant (F4), loaded by Client/DevClient when present.
    ('ReplicatedStorage','ModuleScript','ClipAssist','ClipAssist.luau'),
    # (13/11) the CM's replay (FILM08) and its director, and the line of sight they share.
    ('ReplicatedStorage','ModuleScript','ClipSight','ClipSight.luau'),('ReplicatedStorage','ModuleScript','NDReplay','NDReplay.luau'),('ReplicatedStorage','ModuleScript','NDDirector','NDDirector.luau'),
    # (13/11 evening) what a viewer sees and what happens in a match, shared by F4, the replay and the director.
    ('ReplicatedStorage','ModuleScript','ClipJudge','ClipJudge.luau')]
capture_files=[CAPTURE/f for *_,f in CAPTURE_LAYOUT] if args.capture else []
import subprocess
def git(*a):
    try: return subprocess.run(['git',*a],cwd=ROOT,capture_output=True,text=True,timeout=20).stdout.strip()
    except Exception: return ''
# What goes into the place; dist/ is the build's own output.
INPUTS=('src','assets','build.py','vendor','tools/capture')
HEAD_COMMIT=git('rev-parse','HEAD') or 'unknown'
# sourceCommit: the last commit that changed those inputs, so a later commit that
# only adds dist/ or docs rebuilds the same bytes. (A --depth clone cannot see
# history: there it is HEAD; actualiser_places.sh clones with the history.)
SOURCE_COMMIT=(git('log','-1','--format=%H','--',*INPUTS) if git('rev-parse','--is-shallow-repository')=='false' else '') or HEAD_COMMIT
SOURCE_DIRTY=bool(git('status','--porcelain','--',*INPUTS))
xml = ET.Element('roblox', version='4')
serial = 0

def item(parent, cls, name, properties=None):
    global serial
    serial += 1
    node = ET.SubElement(parent, 'Item', {'class': cls, 'referent': f'ND{serial}'})
    props = ET.SubElement(node, 'Properties')
    ET.SubElement(props, 'string', name='Name').text = name
    for key, kind, value in properties or []:
        prop = ET.SubElement(props, kind, name=key)
        if isinstance(value, dict):
            for k, v in value.items(): ET.SubElement(prop, k).text = str(v)
        else: prop.text = str(value)
    return node

def sources(parent, directory):
    for source in sorted(directory.glob('*.luau')):
        if not included(source): continue
        cls = 'Script' if source.name.endswith('.server.luau') else 'LocalScript' if source.name.endswith('.client.luau') else 'ModuleScript'
        name = source.name.split('.')[0]
        item(parent, cls, name, [('Source','ProtectedString',shipped(source))])

workspace = item(xml,'Workspace','Workspace', [('Gravity','float',140),('FallenPartsDestroyHeight','float',-100)])
# Only the QA build sets the explicit Studio-only test attribute.
replicated = item(xml, 'ReplicatedStorage','ReplicatedStorage')
shared=item(replicated,'Folder','NinjaDuel')
sources(shared,ROOT/'src/Shared')
# Extracted data-only dependencies, never a merged donor place or unknown script.
# (26/12, the OUTILLEUR's N6: « Requester does not have permission for Asset », four times at every start) The
# donor's four Animation objects are another account's, nothing plays them (Config.DonorAnimations is off:
# the bodies are posed by our own clips), and Client/Curtain asked for them all the same, with everything
# else in this folder. The file keeps them (its licence, its print in vendor/manifest.json).
DONOR_ANIMATIONS_OFF='DonorAnimations = false' in source_text('src/Shared/Config.luau')
DONOR_ANIMATIONS={18342131933,18342045122,18341956985,18341905406}
asset_files=sorted((ROOT/'assets').glob('*.rbxmx'))
for asset_file in asset_files:
    donor_xml=ET.parse(asset_file).getroot()
    check(not any(n.get('class') in ('Script','LocalScript','ModuleScript') for n in donor_xml.iter('Item')),f'{asset_file.name} carries a script')
    references={n.get('referent'):f'DONOR_{asset_file.stem}_{i}' for i,n in enumerate(donor_xml.iter('Item'))}
    for n in donor_xml.iter('Item'):
        n.set('referent',references[n.get('referent')])
    for ref in donor_xml.iter('Ref'):
        if ref.text in references: ref.text=references[ref.text]
    for node in donor_xml.findall('Item'):
        if asset_file.name=='BanglaAssets.rbxmx' and DONOR_ANIMATIONS_OFF:
            for folder in node.findall('Item'):
                if folder.findtext("Properties/string[@name='Name']")=='Animations': node.remove(folder)
        shared.append(node)
fingerprint=hashlib.sha256(b''.join(p.read_bytes() for p in sorted((ROOT/'src').rglob('*.luau')) if included(p))+b''.join(p.read_bytes() for p in asset_files)+b''.join(p.read_bytes() for p in capture_files)).hexdigest()
runtime_fingerprint=hashlib.sha256(b''.join(p.read_bytes() for p in sorted((ROOT/'src').rglob('*.luau')) if runtime(p))+b''.join(p.read_bytes() for p in asset_files)).hexdigest()
item(shared,'StringValue','BuildFingerprint',[('Value','string',fingerprint)])
# The build's identity, printed by Main and the capture tools: same runtime and
# commit in every profile of one commit.
item(shared,'StringValue','RuntimeFingerprint',[('Value','string',runtime_fingerprint)])
item(shared,'StringValue','BuildProfile',[('Value','string',PROFILE)])
item(shared,'StringValue','SourceCommit',[('Value','string',SOURCE_COMMIT[:12]+('-dirty' if SOURCE_DIRTY else ''))])
licenses=item(shared,'Folder','ThirdPartyLicenses')
for vendor in ('bangla','place1','velmora','lightningbeams'):
    item(licenses,'StringValue',vendor,[('Value','string',(ROOT/'vendor'/vendor/'LICENSE').read_text(encoding='utf-8'))])
server=item(xml,'ServerScriptService','ServerScriptService')
sources(item(server,'Folder','NinjaDuelServer'), ROOT/'src/Server')
starter=item(xml,'StarterPlayer','StarterPlayer', [('CameraMinZoomDistance','float',8),('CameraMaxZoomDistance','float',32)])
sources(item(item(starter,'StarterPlayerScripts','StarterPlayerScripts'),'Folder','NinjaDuelClient'),ROOT/'src/Client')
# (12/11) GlobalShadows written out: left out of the file it came up false (no
# shadow in the world); the client's look (Client/WorldLook) sets it too.
item(xml,'Lighting','Lighting', [('Technology','token',4),('LightingStyle','token',0),('PrioritizeLightingQuality','bool','true'),('GlobalShadows','bool','true'),('ClockTime','float',14),('Brightness','float',2.8),('Ambient','Color3',{'R':0.408,'G':0.4,'B':0.447}),('OutdoorAmbient','Color3',{'R':0.557,'G':0.557,'B':0.612})])
item(xml,'SoundService','SoundService')
# (31/12, François: the players' chat, yes in the village: Client/VillageChat) No script can turn Roblox's chat system on
# (TextChatService.ChatVersion is Roblox's own to write): the place says it. A place that does not is opened on the old one, which
# Roblox has removed: its messages come out blank.
chat=item(xml,'TextChatService','TextChatService',[('ChatVersion','token',1),('CreateDefaultTextChannels','bool','true'),('CreateDefaultCommands','bool','true')])
for cls in ('ChatWindowConfiguration','ChatInputBarConfiguration','BubbleChatConfiguration'):
    item(chat,cls,cls,[('Enabled','bool','true')])
if args.capture:
    folders={}
    for service,cls,name,filename in CAPTURE_LAYOUT:
        if service=='ServerScriptService': parent=server
        else:
            if service not in folders:
                holder=replicated if service=='ReplicatedStorage' else item(xml,'ServerStorage','ServerStorage')
                folders[service]=item(holder,'Folder','NDFactory')
            parent=folders[service]
        item(parent,cls,name,[('Source','ProtectedString',(CAPTURE/filename).read_text(encoding='utf-8'))])
if STUDIO_ONLY:
    prefix='workspace:SetAttribute("NinjaDuelDebug",true)\n'
    if args.qa: prefix+='workspace:SetAttribute("NinjaDuelQA",true)\n'
    # (26/12, passe commune 6) the place François plays in opens on the DESIGN's new screens (Client/PageKit;
    # F3 shows those before them); the native battery and the release run the ones the public game has
    else: prefix+='workspace:SetAttribute("NinjaUI4",true)\n'
    for props in server.iter('Properties'):
        if props.findtext("string[@name='Name']") == 'Main':
            source = props.find("ProtectedString[@name='Source']")
            source.text = prefix+source.text
name={'release':'NinjaDuel.rbxlx','debug':'NinjaDuel-Debug.rbxlx','qa':'NinjaDuel-QA.rbxlx','capture':'NinjaDuel-Capture.rbxlx'}[PROFILE]
output=ROOT/'dist'/name
# (20/11, DEC-044) dist/ is no longer in Git: a fresh checkout has none
output.parent.mkdir(parents=True,exist_ok=True)
ET.indent(xml)
# (19/12, audit du code B2: « le .rbxlx est écrit avant la porte de tests ;
# si les tests échouent, dist/ contient un artefact neuf non testé ») written
# beside it first; it takes the place's name only once the suites passed.
staged=output.with_name(output.name+'.staged')
# Binary handle: identical LF bytes on macOS and Windows (text mode would emit CRLF).
with open(staged,'wb') as handle: ET.ElementTree(xml).write(handle,encoding='utf-8',xml_declaration=True)
expected = [shipped(p) for p in (ROOT/'src').rglob('*.luau') if included(p)]+[p.read_text(encoding='utf-8') for p in capture_files]
if STUDIO_ONLY:
    main_source=(ROOT/'src/Server/Main.server.luau').read_text(encoding='utf-8')
    expected[expected.index(main_source)]=prefix+main_source
embedded=[p.findtext("ProtectedString[@name='Source']") for p in xml.iter('Properties') if p.find("ProtectedString[@name='Source']") is not None]
if sorted(embedded)!=sorted(expected):
    staged.unlink(missing_ok=True)
    check(False,'Embedded sources differ from reviewed files')
external_ids={1778999,18342131933,18342045122,18341956985,18341905406,5835032207,8595980577,9117969717,656117400,656118852,656121766,656117878,656115606,656114359}
for asset_file in asset_files:
    external_ids.update(map(int,re.findall(r'rbxassetid://(\d+)',asset_file.read_text(encoding='utf-8'))))
if DONOR_ANIMATIONS_OFF: external_ids-=DONOR_ANIMATIONS
# Automated gate: every headless spec must pass on the exact sources built here.
TEST_RUNNERS=[('lune','tests/Input.spec.luau'),('luau','tests/Rules.spec.luau'),('lune','tests/Combat.spec.luau'),('lune','tests/Sequences.spec.luau'),('lune','tests/Regression.spec.luau'),('lune','tests/Feedback.spec.luau'),('lune','tests/Animation.spec.luau'),('lune','tests/Branches.spec.luau'),('lune','tests/Phase4.spec.luau'),('lune','tests/Neji.spec.luau'),('lune','tests/Systems.spec.luau'),('lune','tests/Tools.spec.luau'),('lune','tests/Sasuke.spec.luau'),('lune','tests/Gaara.spec.luau'),('lune','tests/Lee.spec.luau'),('lune','tests/Online.spec.luau'),('lune','tests/Progression.spec.luau'),('lune','tests/Profiles.spec.luau'),('lune','tests/Preparation.spec.luau'),('lune','tests/DevInfra.spec.luau'),('lune','tests/ComboModel.spec.luau'),('lune','tests/Chakra.spec.luau'),('lune','tests/ChakraFlow.spec.luau'),('lune','tests/AirCombat.spec.luau')]
# CORE4 identity pass (Mirage, Read, Wind Cut, tenketsu, awakenings, jutsu flow).
TEST_RUNNERS.append(('lune','tests/Identity.spec.luau'))
# Roster wave: Naruto, several bodies (Server/Bodies, Server/Legion, BodyViews, NarutoFX).
TEST_RUNNERS.append(('lune','tests/Naruto.spec.luau'))
# Roster wave: Temari (wind zones, the fan, the zoner AI).
TEST_RUNNERS.append(('lune','tests/Temari.spec.luau'))
# Roster 20 breadth pass: the Tier A floor for every fighter of Shared/Roster.
TEST_RUNNERS.append(('lune','tests/Roster.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Roster20.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Convergence.spec.luau'))
# (Audit 29/10) Suites that existed but were outside the gate (CombatFeel had
# been failing unseen), the fluidity regressions, and the player-control gate.
TEST_RUNNERS.append(('lune','tests/Movement.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Embodiment.spec.luau'))
TEST_RUNNERS.append(('lune','tests/CombatFeel.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Fluidity.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Control.spec.luau'))
# (Stage 6) the ultimates, the Tsukuyomi, Lee's gates, Kakashi's awake Sharingan.
TEST_RUNNERS.append(('lune','tests/Ultimates.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Globals.spec.luau'))
# (DESIGN 25/12) the pages after the UI audit, behind their switch
TEST_RUNNERS.append(('lune','tests/Pages.spec.luau'))
# (26/12) the duel's screen of the DESIGN's V7, against the mock-up's own measures
TEST_RUNNERS.append(('lune','tests/FightHud.spec.luau'))
TEST_RUNNERS.append(('lune','tests/FightEnd.spec.luau'))
TEST_RUNNERS.append(('lune','tests/InkBody.spec.luau'))
TEST_RUNNERS.append(('lune','tests/FightPoster.spec.luau'))
TEST_RUNNERS.append(('lune','tests/RankUp.spec.luau'))
TEST_RUNNERS.append(('lune','tests/RankPath.spec.luau'))
TEST_RUNNERS.append(('lune','tests/DevTour.spec.luau'))
# (27/12) the village with the real client, the real server and his real keys, the DESIGN's screens on
TEST_RUNNERS.append(('lune','tests/VillageFlow.spec.luau'))
TEST_RUNNERS.append(('lune','tests/FirstSteps.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillageDuels.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillagePhone.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillagePad.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillagePublic.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillagePeople.spec.luau'))
TEST_RUNNERS.append(('lune','tests/VillageTravel.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Onlookers.spec.luau'))
TEST_RUNNERS.append(('lune','tests/LastJutsu.spec.luau'))
TEST_RUNNERS.append(('lune','tests/LastLight.spec.luau'))
TEST_RUNNERS.append(('lune','tests/GainInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Say.spec.luau'))
TEST_RUNNERS.append(('lune','tests/InviteInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/PageAsk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/CurtainInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/TalkInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/CoachInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/DuelPage.spec.luau'))
TEST_RUNNERS.append(('lune','tests/CreatorInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/RacketInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/ModelInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Scrolls.spec.luau'))
TEST_RUNNERS.append(('lune','tests/DojoInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/DuelPeople.spec.luau'))
TEST_RUNNERS.append(('lune','tests/DuelTables.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Stall.spec.luau'))
TEST_RUNNERS.append(('lune','tests/MarketInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/SettingsInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/ControlsInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/EntryInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/CupInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/ShopInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/PickInk.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Interactions.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Prediction.spec.luau'))
# (OUTILLEUR, 19/11) The new player's loop played on the real server modules,
# gate to a node of the tree, for the three starters (tools/loopbot).
TEST_RUNNERS.append(('lune','tests/Loop.spec.luau'))
# (24/12, DEC-070) Reasons to come back: the ladder and the village's rivals, the week's tournament.
TEST_RUNNERS.append(('lune','tests/Rivals.spec.luau'))
# (19/12) The street's economy: the day's paid defeats, the racket, the snatch, the hunt.
TEST_RUNNERS.append(('lune','tests/Street.spec.luau'))
# (19/12, audit F1-F3) The duel's bodies against the world: the swept box, a duel on a roof.
TEST_RUNNERS.append(('lune','tests/Rooftop.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Exam.spec.luau'))
# (19/11) The CM's codes: checked, once per player, between their dates.
TEST_RUNNERS.append(('lune','tests/Codes.spec.luau'))
# (19/11) The OUTILLEUR's two-player test, fixed: a body stuck on a roof, Studio's test players, the funnel.
TEST_RUNNERS.append(('lune','tests/VillageDuel.spec.luau'))
# (20/11, DEC-043) The ladder, merit and the leaderboards.
TEST_RUNNERS.append(('lune','tests/Ranked.spec.luau'))
TEST_RUNNERS.append(('lune','tests/NinjaTree.spec.luau'))
TEST_RUNNERS.append(('lune','tests/NinjaArts.spec.luau'))
TEST_RUNNERS.append(('lune','tests/FirstCombat.spec.luau'))
TEST_RUNNERS.append(('lune','tests/Solo.spec.luau'))
# (20/11, DEC-043) The CM's words for the eight prodigies: titles on screen, « pourquoi ce kit », what only this kit does.
TEST_RUNNERS.append(('lune','tests/KitTexts.spec.luau'))
# (21/11, DEC-047) The CM's words for playing: the first combat's prompts, the things to do alone, the titles to earn.
TEST_RUNNERS.append(('lune','tests/PlayTexts.spec.luau'))
# (21/11, étape 2 ANIMATEUR) The natures on the kunai and the 3rd hit, the explosive tag, the smoke bomb.
TEST_RUNNERS.append(('lune','tests/InfusionFX.spec.luau'))
# (21/11, étape 3 ANIMATEUR) The poses, emotes and auras of the shop; the chakra colour.
TEST_RUNNERS.append(('lune','tests/StyleFX.spec.luau'))
READS_PLACES=('tests/Look.spec.luau',)
def run_automated():
    tool={}
    import os
    # Tool locations: explicit env (LUAU / LUNE), a shared tools folder
    # (NINJA_DUEL_TOOLS, macOS /private/tmp default, Windows %LOCALAPPDATA%), then PATH.
    # (19/12, audit du code B1) and ~/.ninja-duel-tools, where tests/install_tools.sh puts them
    folders=[os.environ.get('NINJA_DUEL_TOOLS',''),os.path.join(os.path.expanduser('~'),'.ninja-duel-tools'),'/private/tmp/ninja-duel-tools',os.path.join(os.environ.get('LOCALAPPDATA',''),'ninja-duel-tools')]
    for probe in ('luau','lune'):
        candidates=[os.environ.get(probe.upper(),'')]
        for folder in folders:
            if folder: candidates+=[os.path.join(folder,probe),os.path.join(folder,probe+'.exe')]
        candidates.append(probe)
        for candidate in candidates:
            if candidate and (shutil.which(candidate) or Path(candidate).is_file()):
                tool[probe]=candidate
                break
    results={}
    if len(tool)<2:
        return {'status':'SKIPPED','reason':'luau/lune not available in this environment','suites':{}}
    # (27/12) The suites read the sources, not the place being built: for one committed tree the four places had the same
    # answer four times, three quarters of an hour. With NINJA_TESTS_KEEP (a folder), the release's answer is kept there, for
    # that tree and those tools; a work place built next from the same tree, nothing changed in it, takes it. The release
    # always runs them all itself; what fails is never kept; what reads the places runs each time.
    kept=None
    keep=os.environ.get('NINJA_TESTS_KEEP','')
    tree=git('rev-parse','HEAD^{tree}') if keep else ''
    if tree and not git('status','--porcelain'):
        key=hashlib.sha256(json.dumps([tree]+[[k,os.path.getsize(shutil.which(v) or v),int(os.path.getmtime(shutil.which(v) or v))] for k,v in sorted(tool.items())]).encode()).hexdigest()[:24]
        kept=Path(keep)/('suites-'+key+'.json')
    old=json.loads(kept.read_text(encoding='utf-8')) if kept and PROFILE!='release' and kept.is_file() else None
    # (31/12, METH-002) tools/dev.py valide has just played these suites, or taken those whose files are all the same: its answer
    # serves the four places of that tree. A place to publish is built without it (tools/preflight: « Essais »).
    proof=os.environ.get('NINJA_TESTS_PROOF','')
    if proof and Path(proof).is_file() and not git('status','--porcelain'):
        given=json.loads(Path(proof).read_text(encoding='utf-8'))
        if given['tree']==git('rev-parse','HEAD^{tree}'): old={**given,'from':'dev.py valide'}
    if old and [r[1] for r in TEST_RUNNERS]!=list(old['suites']): old=None
    for engine,spec in TEST_RUNNERS:
        if old and spec not in READS_PLACES:
            results[spec]=old['suites'][spec]
            continue
        command=[tool[engine],'run',spec] if engine=='lune' else [tool[engine],spec]
        proc=subprocess.run(command,cwd=ROOT,capture_output=True,text=True,encoding='utf-8',errors='replace')
        tail=(proc.stdout or '').strip().splitlines()
        results[spec]={'exit':proc.returncode,'summary':tail[-1] if tail else ''}
    failed=[spec for spec,data in results.items() if data['exit']!=0]
    answer={'status':'PASS' if not failed else 'FAIL','failed':failed,'suites':results}
    if old: answer['taken']={'from':old.get('from','release'),'tree':tree,'commit':old['commit'],'at':old['at'],'run again':list(READS_PLACES)}
    elif kept and PROFILE=='release' and not failed:
        import datetime
        kept.parent.mkdir(parents=True,exist_ok=True)
        kept.write_text(json.dumps({'commit':HEAD_COMMIT,'tree':tree,'at':datetime.datetime.now(datetime.timezone.utc).isoformat(timespec='seconds'),'suites':results}),encoding='utf-8')
    return answer
automated=run_automated()
print('Automated suites:',automated['status'],'(from '+automated['taken']['from']+', same tree, '+automated['taken']['at']+')' if 'taken' in automated else '')
for spec,data in automated['suites'].items():
    print('  ',spec,data['exit'],data['summary'])
if automated['status']=='FAIL':
    staged.unlink(missing_ok=True)
    sys.exit('Automated suites failed: '+', '.join(automated['failed']))
# (19/12, audit du code B1: « il produit quand même la release, avec le code de sortie 0 »)
if automated['status']=='SKIPPED' and PROFILE=='release' and not args.allow_untested:
    staged.unlink(missing_ok=True)
    sys.exit('Automated suites SKIPPED: no release without them (install luau/lune: tests/install_tools.sh, or --allow-untested)')
staged.replace(output)

manifest={'version':'0.13.0-arena-combo','artifact':name,'sha256':hashlib.sha256(output.read_bytes()).hexdigest(),'sources':{p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in sorted((ROOT/'src').rglob('*.luau')) if included(p)},'sourceEquality':'PASS','debugOnly':STUDIO_ONLY,'buildFingerprint':fingerprint,
 'profile':PROFILE,'runtimeFingerprint':runtime_fingerprint,'sourceCommit':SOURCE_COMMIT,'headCommit':HEAD_COMMIT,'sourceDirty':SOURCE_DIRTY,
 'captureTools':{p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in capture_files},'donorAssets':{p.relative_to(ROOT).as_posix():hashlib.sha256(p.read_bytes()).hexdigest() for p in asset_files},'externalAssets':sorted(external_ids),
 'automatedQA':automated,
 # Native (Roblox Studio) and human-feel gates are recorded separately and are
 # only moved off PENDING by an actual Studio run on this exact artifact.
 'nativeQA':'PENDING', 'visualAcceptance':'PENDING', 'controllerFeel':'PENDING', 'animationPermission':'PENDING'}
output.with_suffix('.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8',newline='\n')
print(output)
print(manifest['sha256'])
