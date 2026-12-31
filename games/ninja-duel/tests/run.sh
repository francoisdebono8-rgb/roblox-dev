#!/usr/bin/env bash
# Run every headless Ninja Duel suite. Works from the repository root or from
# games/ninja-duel. Exit code is non-zero if any suite fails.
set -uo pipefail
cd "$(dirname "$0")/.."

TOOLS=${NINJA_DUEL_TOOLS:-/private/tmp/ninja-duel-tools}
LUAU=${LUAU:-$TOOLS/luau}
LUNE=${LUNE:-$TOOLS/lune}
# (20/11) where tests/install_tools.sh puts them
command -v "$LUAU" >/dev/null 2>&1 || { [ -x "$HOME/.ninja-duel-tools/luau" ] && LUAU=$HOME/.ninja-duel-tools/luau; }
command -v "$LUNE" >/dev/null 2>&1 || { [ -x "$HOME/.ninja-duel-tools/lune" ] && LUNE=$HOME/.ninja-duel-tools/lune; }
command -v "$LUAU" >/dev/null 2>&1 || LUAU=$(command -v luau || true)
command -v "$LUNE" >/dev/null 2>&1 || LUNE=$(command -v lune || true)
if [ -z "${LUAU:-}" ] || [ -z "${LUNE:-}" ]; then
  echo "luau and lune are required; set LUAU / LUNE or install both" >&2
  exit 2
fi

status=0
run() {
  local label=$1; shift
  local output
  if output=$("$@" 2>&1); then
    printf '%-12s PASS  %s\n' "$label" "$(printf '%s\n' "$output" | tail -1)"
  else
    status=1
    printf '%-12s FAIL  %s\n' "$label" "$(printf '%s\n' "$output" | tail -1)"
    printf '%s\n' "$output" | grep -E '^(FAIL|.*Error)' | head -5
    # (26/12) a failure that does not come back must not be lost with its reason (AIVariety, once in twenty runs, « [Stack End] »)
    printf '%s\n' "$output" > "${TMPDIR:-/tmp}/nd-fail-$label.txt"
    printf '%s\n' "$output" | grep -vE '^(PASS|\[Stack|    Script|$)' | tail -3
  fi
}
run Rules      "$LUAU" tests/Rules.spec.luau
run Input      "$LUNE" run tests/Input.spec.luau
run Combat     "$LUNE" run tests/Combat.spec.luau
run Sequences  "$LUNE" run tests/Sequences.spec.luau
run CameraFeel "$LUNE" run tests/CameraFeel.spec.luau
run FeelPress  "$LUNE" run tests/FeelPress.spec.luau
run Regression "$LUNE" run tests/Regression.spec.luau
run Feedback   "$LUNE" run tests/Feedback.spec.luau
run Animation  "$LUNE" run tests/Animation.spec.luau
run Locomotion "$LUNE" run tests/Locomotion.spec.luau
run BodyRange  "$LUNE" run tests/BodyRange.spec.luau
run Film10Feet "$LUNE" run tests/Film10Feet.spec.luau
run AwakenFX "$LUNE" run tests/AwakenFX.spec.luau
run VfxHit "$LUNE" run tests/VfxHit.spec.luau
run LightBudget "$LUNE" run tests/LightBudget.spec.luau
run Lightning "$LUNE" run tests/Lightning.spec.luau
run Sharingan "$LUNE" run tests/Sharingan.spec.luau
run Toad "$LUNE" run tests/Toad.spec.luau
run Models "$LUNE" run tests/Models.spec.luau
run OutfitMeshes "$LUNE" run tests/OutfitMeshes.spec.luau
run FaceCam    "$LUNE" run tests/FaceCam.spec.luau
run Shadow "$LUNE" run tests/Shadow.spec.luau
run Movement   "$LUNE" run tests/Movement.spec.luau
run CombatFeel "$LUNE" run tests/CombatFeel.spec.luau
run Engagement "$LUNE" run tests/Engagement.spec.luau
run Look "$LUNE" run tests/Look.spec.luau
run Stage "$LUNE" run tests/Stage.spec.luau
run AIVariety "$LUNE" run tests/AIVariety.spec.luau
run HudText "$LUNE" run tests/HudText.spec.luau
run Soundscape "$LUNE" run tests/Soundscape.spec.luau
run HubFight "$LUNE" run tests/HubFight.spec.luau
run HubLeap "$LUNE" run tests/HubLeap.spec.luau
run HubFlips "$LUNE" run tests/HubFlips.spec.luau
run Strings "$LUNE" run tests/Strings.spec.luau
run Answers "$LUNE" run tests/Answers.spec.luau
run AirBlows "$LUNE" run tests/AirBlows.spec.luau
run Wire "$LUNE" run tests/Wire.spec.luau
run GroundBlows "$LUNE" run tests/GroundBlows.spec.luau
run JutsuGestures "$LUNE" run tests/JutsuGestures.spec.luau
run Rise "$LUNE" run tests/Rise.spec.luau
run Throws "$LUNE" run tests/Throws.spec.luau
run Arrive "$LUNE" run tests/Arrive.spec.luau
# (19/12, audit du code B4) in the build's gate, missing here
run Ultimates "$LUNE" run tests/Ultimates.spec.luau
run Interactions "$LUNE" run tests/Interactions.spec.luau
run Prediction "$LUNE" run tests/Prediction.spec.luau
run WallCombat "$LUNE" run tests/WallCombat.spec.luau
run Flight "$LUNE" run tests/Flight.spec.luau
run Story    "$LUNE" run tests/Story.spec.luau
run Leftovers "$LUNE" run tests/Leftovers.spec.luau
run Appearance "$LUNE" run tests/Appearance.spec.luau
run Avatar "$LUNE" run tests/Avatar.spec.luau
run Cloth "$LUNE" run tests/Cloth.spec.luau
run SyphoRig  "$LUNE" run tools/syphodev/rig_dump.luau --check tools/syphodev/rig.json
run SyphoLint python3 tools/syphodev/lint_src.py
# (25/12) a name nobody declared stops the script that reads it, in the game only
run Globals "$LUNE" run tests/Globals.spec.luau
run SyphoClips env LUNE="$LUNE" python3 tools/syphodev/audit_clips.py --gate
run Masters "$LUNE" run tests/Masters.spec.luau
run MastersView "$LUNE" run tests/MastersView.spec.luau
run Trees "$LUNE" run tests/Trees.spec.luau
run Hub "$LUNE" run tests/Hub.spec.luau
run Shop "$LUNE" run tests/Shop.spec.luau
run Rivals     "$LUNE" run tests/Rivals.spec.luau
run Exam       "$LUNE" run tests/Exam.spec.luau
run Codes      "$LUNE" run tests/Codes.spec.luau
run VillageDuel "$LUNE" run tests/VillageDuel.spec.luau
run Ranked     "$LUNE" run tests/Ranked.spec.luau
run NinjaTree  "$LUNE" run tests/NinjaTree.spec.luau
run NinjaArts  "$LUNE" run tests/NinjaArts.spec.luau
run FirstCombat "$LUNE" run tests/FirstCombat.spec.luau
run Solo     "$LUNE" run tests/Solo.spec.luau
run ChallFilm "$LUNE" run tests/ChallengeFilm.spec.luau
run SceneFilm "$LUNE" run tests/SceneFilm.spec.luau
run ProfileSafety "$LUNE" run tests/ProfileSafety.spec.luau
run Forest   "$LUNE" run tests/Forest.spec.luau
run Street   "$LUNE" run tests/Street.spec.luau
run Rooftop  "$LUNE" run tests/Rooftop.spec.luau
run KitTexts   "$LUNE" run tests/KitTexts.spec.luau
run PlayTexts  "$LUNE" run tests/PlayTexts.spec.luau
run Banter     "$LUNE" run tests/Banter.spec.luau
run HubLayout "$LUNE" run tests/HubLayout.spec.luau
run InkHud   "$LUNE" run tests/InkHud.spec.luau
run InkSkin  "$LUNE" run tests/InkSkin.spec.luau
run Pages    "$LUNE" run tests/Pages.spec.luau
run FightHud "$LUNE" run tests/FightHud.spec.luau
run FightEnd "$LUNE" run tests/FightEnd.spec.luau
run InkBody "$LUNE" run tests/InkBody.spec.luau
run FightPoster "$LUNE" run tests/FightPoster.spec.luau
run RankUp "$LUNE" run tests/RankUp.spec.luau
run RankPath "$LUNE" run tests/RankPath.spec.luau
run DevTour "$LUNE" run tests/DevTour.spec.luau
run VillageFlow "$LUNE" run tests/VillageFlow.spec.luau
run FirstSteps "$LUNE" run tests/FirstSteps.spec.luau
run VillageDuels "$LUNE" run tests/VillageDuels.spec.luau
run NoMix "$LUNE" run tests/NoMix.spec.luau
run VillagePhone "$LUNE" run tests/VillagePhone.spec.luau
run VillagePad "$LUNE" run tests/VillagePad.spec.luau
run VillagePublic "$LUNE" run tests/VillagePublic.spec.luau
run VillagePeople "$LUNE" run tests/VillagePeople.spec.luau
run VillageTravel "$LUNE" run tests/VillageTravel.spec.luau
run Onlookers "$LUNE" run tests/Onlookers.spec.luau
run LastJutsu "$LUNE" run tests/LastJutsu.spec.luau
run LastLight "$LUNE" run tests/LastLight.spec.luau
run GainInk "$LUNE" run tests/GainInk.spec.luau
run Say "$LUNE" run tests/Say.spec.luau
run InviteInk "$LUNE" run tests/InviteInk.spec.luau
run PageAsk "$LUNE" run tests/PageAsk.spec.luau
run CurtainInk "$LUNE" run tests/CurtainInk.spec.luau
run TalkInk "$LUNE" run tests/TalkInk.spec.luau
run CoachInk "$LUNE" run tests/CoachInk.spec.luau
run DuelPage "$LUNE" run tests/DuelPage.spec.luau
run CreatorInk "$LUNE" run tests/CreatorInk.spec.luau
run RacketInk "$LUNE" run tests/RacketInk.spec.luau
run ModelInk "$LUNE" run tests/ModelInk.spec.luau
run Scrolls "$LUNE" run tests/Scrolls.spec.luau
run DojoInk "$LUNE" run tests/DojoInk.spec.luau
run DuelPeople "$LUNE" run tests/DuelPeople.spec.luau
run DuelEight "$LUNE" run tests/DuelEight.spec.luau
run DuelTables "$LUNE" run tests/DuelTables.spec.luau
run Stall "$LUNE" run tests/Stall.spec.luau
run MarketInk "$LUNE" run tests/MarketInk.spec.luau
run SettingsInk "$LUNE" run tests/SettingsInk.spec.luau
run ControlsInk "$LUNE" run tests/ControlsInk.spec.luau
run EntryInk "$LUNE" run tests/EntryInk.spec.luau
run CupInk "$LUNE" run tests/CupInk.spec.luau
run ShopInk "$LUNE" run tests/ShopInk.spec.luau
run PickInk "$LUNE" run tests/PickInk.spec.luau
run InkStreet "$LUNE" run tests/InkStreet.spec.luau
run KonohaLayout "$LUNE" run tests/KonohaLayout.spec.luau
# (21/12) the village of François's plan: its own switch, read when the modules load
run VillagePlan env NINJA_VILLAGE=force "$LUNE" run tests/VillagePlan.spec.luau
# the round village's people, fights and things to do (Shared/RoundVillage)
run RoundVillage env NINJA_ROUND=on "$LUNE" run tests/RoundVillage.spec.luau
run DecorFade "$LUNE" run tests/DecorFade.spec.luau
run MeritAura "$LUNE" run tests/MeritAuraFX.spec.luau
run Infusions "$LUNE" run tests/InfusionFX.spec.luau
run StyleFX "$LUNE" run tests/StyleFX.spec.luau
run Loop       "$LUNE" run tests/Loop.spec.luau
run Outfit "$LUNE" run tests/Outfit.spec.luau
# (20/12, DEC-061) the outfits as layered clothing, the districts from the modular kit
run Garment "$LUNE" run tests/Garment.spec.luau
run ArrivalShot "$LUNE" run tests/ArrivalShot.spec.luau
run District "$LUNE" run tests/District.spec.luau
run Spacing "$LUNE" run tests/Spacing.spec.luau
run StepSpeeds "$LUNE" run tests/StepSpeeds.spec.luau
run ReactionSides "$LUNE" run tests/ReactionSides.spec.luau
run Travel "$LUNE" run tests/Travel.spec.luau
run Embodiment "$LUNE" run tests/Embodiment.spec.luau
run Fluidity   "$LUNE" run tests/Fluidity.spec.luau
run Control    "$LUNE" run tests/Control.spec.luau
run Branches   "$LUNE" run tests/Branches.spec.luau
run ComboModel "$LUNE" run tests/ComboModel.spec.luau
run Phase4     "$LUNE" run tests/Phase4.spec.luau
run Neji       "$LUNE" run tests/Neji.spec.luau
run Identity   "$LUNE" run tests/Identity.spec.luau
run Systems    "$LUNE" run tests/Systems.spec.luau
run Tools      "$LUNE" run tests/Tools.spec.luau
run Chakra     "$LUNE" run tests/Chakra.spec.luau
run ChakraFlow "$LUNE" run tests/ChakraFlow.spec.luau
run Seals      "$LUNE" run tests/Seals.spec.luau
run Lobby      "$LUNE" run tests/Lobby.spec.luau
run Tournament "$LUNE" run tests/Tournament.spec.luau
run FirstMin   "$LUNE" run tests/FirstMinute.spec.luau
run AirCombat  "$LUNE" run tests/AirCombat.spec.luau
run Sasuke     "$LUNE" run tests/Sasuke.spec.luau
run Gaara      "$LUNE" run tests/Gaara.spec.luau
run Lee        "$LUNE" run tests/Lee.spec.luau
run Naruto     "$LUNE" run tests/Naruto.spec.luau
run Kakashi    "$LUNE" run tests/Kakashi.spec.luau
run Temari     "$LUNE" run tests/Temari.spec.luau
run Roster     "$LUNE" run tests/Roster.spec.luau
run Roster20   "$LUNE" run tests/Roster20.spec.luau
run Converge   "$LUNE" run tests/Convergence.spec.luau
run Online     "$LUNE" run tests/Online.spec.luau
run Progression "$LUNE" run tests/Progression.spec.luau
run Profiles   "$LUNE" run tests/Profiles.spec.luau
run Preparation "$LUNE" run tests/Preparation.spec.luau
run DevInfra   "$LUNE" run tests/DevInfra.spec.luau
run Entonnoir  python3 tools/analytics/test_entonnoir.py
run PlaceCommune python3 tools/mac/test_place_commune.py
run Empreinte  python3 tools/kits/test_empreinte.py
run KitPrint   "$LUNE" run tests/KitPrint.spec.luau
run Planche    python3 tools/tenues/test_planche.py
# (20/12, OUTILLEUR, DEC-061) the board of a layered outfit, the board of a district
run PlancheSuperposee python3 tools/tenues/test_planche_superposee.py
run PlancheQuartier python3 tools/quartiers/test_planche_quartier.py
# (21/12, OUTILLEUR, DEC-064) the imported models beside a giant
run PlancheImports python3 tools/quartiers/test_planche_imports.py
# (21/12, OUTILLEUR, DEC-062 / DEC-063) the serial upload chain: plan, registry, accessory check, the numbers written
run Envoi python3 tools/envoi/test_envoi.py
# (23/12) the client's data in slices, the gains and what they open, the page of duels,
# the controls of the device in hand
run Preload    "$LUNE" run tests/Preload.spec.luau
run Gains      "$LUNE" run tests/Gains.spec.luau
run DuelBoard  "$LUNE" run tests/DuelBoard.spec.luau
run Controls   "$LUNE" run tests/ControlsSheet.spec.luau
# (21/12) a model out of Studio into Blender (DEC-065)
run VersBlender python3 tools/envoi/test_vers_blender.py
run Nodes      "$LUNE" run tests/Nodes.spec.luau
run NoeudsLus  python3 tools/kits/test_noeuds_lus.py
# (22/11, OUTILLEUR, étape 3) the beginner robot on the first combat (8 kits x 3 seeds),
# the robots' Studio code, the village tools (the plan's roofs, the CI dump)
run DuelBot    "$LUNE" run tests/DuelBot.spec.luau
run BotCode    python3 tools/duelbot/test_studio_code.py
run VillageTools python3 tools/syphodev/test_village_tools.py
# (23/11, OUTILLEUR, étapes 4-5) the publication pre-flight, the LAB copy with the robots,
# the test reading page, the fluidity snippets, the new player's Studio code
run Preflight  python3 tools/preflight/test_preflight.py
run Robots     python3 tools/robots/test_inject.py
run TestRead   python3 tools/testread/test_testread.py
run Perf       python3 tools/perf/test_perf.py
run NewPlayer  python3 tools/newplayer/test_studio_code.py
# (23/11, OUTILLEUR, passe commune 1) the collision robot and the survey of the screens
run Collision  python3 tools/collision/test_collision.py
run Releve     python3 tools/screens/test_releve.py
# (26/11, OUTILLEUR, passe commune 2) the duel witness, the training robot, the outfit check
run DuelAudit  python3 tools/duelaudit/test_report.py
# (26/11, OUTILLEUR, passe commune 3) the street's blows, the sound check, the kits' bench
run StreetBench python3 tools/streetfight/test_report.py
run HumanBot python3 tools/humanbot/test_report.py
# (18/12, CM) the edit list puts the decisive moment first; video_qc counts the distinct images a second
run Capture  python3 tools/capture/test_capture.py
# (18/12, CM) the video kit from the DESIGN's identity and the Short renderer
run VideoKit python3 tools/marketing/video/test_kit.py
run NativeTake python3 tools/capture/test_native_take.py
# (31/12, DEC-072) what a discussion reads, what a proof is worth: nothing lost, nothing taken that could have changed
run DevOutils python3 tools/test_dev_outils.py
exit $status
