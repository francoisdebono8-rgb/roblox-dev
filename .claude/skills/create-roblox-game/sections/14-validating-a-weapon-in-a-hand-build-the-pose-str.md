> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### VALIDATING A WEAPON IN A HAND: BUILD THE POSE STRIP FIRST

Every wrong weapon this project shipped passed a numeric check, and every one of
them was signed off from a wide screenshot in which the defect was three pixels
across. The fix is not more checks. It is one instrument, built before the first
weapon is welded, that answers all of the questions at once and costs a single
screenshot per run.

**THE POSE STRIP.** In EDIT mode, away from the map: N real R15 rigs in a row,
each frozen at a different time through one clip, each carrying the weapon welded
by *the shipped grip code*, with a marker on the hand and the camera side-on.
One screenshot shows the whole animation. It runs in about four seconds, needs no
playtest, no round timer and no window juggling, and it can be re-run after every
change to a constant. Build it once in your project (for example `src/server/Dev/PoseStrip.luau`); nothing in this pack ships one, so the numbers below are the spec.

```lua
require(SSS.Server.Dev.PoseStrip:Clone())({
    weapon = "Glaive", clip = "M1_A", count = 6,     -- an animation
    weapons = { "Katana", "Glaive" },                -- or all fighters, one pose
    sweep = { {1,0,0}, {3,0,0} },                           -- or candidate grips
    poseSweep = { { RightLowerArm = {90,0,0} }, ... },      -- or candidate stances
})
```

It prints, per cell:

| number | what it catches | target |
|---|---|---|
| `gripErr` | distance from the hand to the handle LINE | < 0.05 |
| `through` | samples of the handle line inside a limb that is not the hand | 0 to 2 of 25 |
| `pitch` | degrees the weapon points above horizontal | the pose you chose |
| `reach` | how far along the character's facing the tip sits | the pose you chose |

Six things that make it work, each of which was a silent failure first:

1. **It requires the same module the game does.** The grip construction lives in
   `Shared/Grip.luau` and both the strip and the live service call it. A check
   that runs its own copy of the maths is a picture of something the player never
   sees.
2. **It requires a CLONE of that module.** `require()` is cached for the Studio
   session, so after an edit the strip keeps welding with the old code and shows
   a fix that is not there. Clone the folder, require the clone, destroy it.
3. **It poses the rig by hand, down the joint tree.** Writing a pose into
   `Motor6D.C0` or `.Transform` does nothing in edit mode - the joint solver is
   physics and physics is not running - and a rig from
   `Players:CreateHumanoidModelFromDescription` has **no Motor6Ds at all** there
   (measured: motors = 0; the Humanoid builds them on spawn). Read the joints
   off the `RigAttachment` pairs and set every CFrame yourself:
   `child.CFrame = parent.CFrame * parentAtt.CFrame * pose * childAtt.CFrame:Inverse()`,
   everything anchored. Both mistakes produce N identical rigs in the rest pose
   while every number printed looks healthy.
4. **Leave the weapon's TEXTURE ON while the grip is in question.** Flooding it
   with a colour separates a pale blade from a pale arm, and it is worth having
   as an option - but it also erases the only cue that says which end you are
   holding. One flooded strip signed off a katana that a live playtest
   then showed being held by the blade: a flooded sword looks identical either
   way round, a textured one has a red grip and a gold guard. Flood only for a
   silhouette question, never for a grip question.
5. **It draws the cell index into the shot.** The camera looks down -X, so
   screen-right is -Z and the cells appear in the OPPOSITE order to the list that
   made them. A bar of `i + 1` studs at each rig's feet, countable at a glance.
   Without it a candidate gets credited with its neighbour's silhouette.
6. **It uses a long lens pulled back, not a wide one up close,** and frames low
   enough to include the weapon. At FOV 70 a five-stud character is eighty pixels
   tall and a hand-sized error is invisible. FOV 30 and back off.

#### The two things the strip cannot tell you, and what does

**Which end is the handle.** Every candidate grip that puts the hand somewhere on
the weapon's long axis scores a perfect `gripErr` - the line runs the whole
length, and both ends are on it. One game shipped a katana held *by the blade,
pommel in the air*, reading 0.017 studs of grip error the whole time.

**Do not try to infer it from the shape. Two heuristics were tried and both
failed on a weapon the other one handled:**

- *"the widest feature is the business end, so the hand goes on the far side of
  it"* - true for a glaive, whose axe head flares at the top; FALSE for a katana,
  whose widest feature is the TSUBA, the guard, which sits against the hand.
- *"a tip is an outlier against the median width, a butt is not"* - true for the
  glaive (butt 0.25, head 2.64, median 0.25); FALSE for the katana, because the
  blade TAPERS: the profile runs `0.34 0.34 0.34 [0.52 guard] 0.26 ... 0.17 0.04`
  and the tapered tip sits CLOSER to the median than the handle does.

**Judge a shape by a landmark, not by an extreme.** State the handle end per
weapon, verified once from a picture with the weapon's real TEXTURE showing - a
red grip and a gold guard are unmistakable - and make an unlisted weapon warn
rather than guess. It is one line of data per weapon and it cannot be got wrong
silently.

**And judge the direction only AFTER the end is right.** The katana's quarter
turn was first "verified" against the Blender sheet in a build that was holding
the sword by the blade, so every silhouette compared was of the wrong object. It
had to be redone from scratch.

**The handle is not the bounding-box axis.** `MeshPart.CFrame` is the centre of
the BOX. A glaive measured 0.99 x 8.60 x 3.02 - three studs deep only
because the axe head flares sideways at the top - and the shaft runs along one
EDGE. Rays across it hit material only at local Z 0.75 to 0.91 along the grip,
while at the blade end they span the full -1.36 to 1.36. Putting the hand on the
box's centre axis put it **0.83 studs off the shaft**, which read exactly as "the
character is not grabbing it" while every containment check passed. Probe for the handle's
real lateral offset and slide the weld by it.
