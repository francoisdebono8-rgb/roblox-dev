> Section of ../SKILL.md, word for word. Paths are relative to the skill's folder.

### AN AUTHORED CLIP BREAKS THE CLIPS YOU DID NOT AUTHOR

Roblox's default `Animate` script plays idle, walk, run, jump and fall at **Core**
priority. Anything authored and played at `Idle` or above **masks them on every
joint it poses**. A full-body idle loop - the correct fix for a character standing
holding a weapon - therefore stops the legs moving when the player walks, and it
does so on ONLY the character that has the custom idle, which makes it read as a
problem with that character's weapon.

Author the idle at `Core`, or leave the legs out of it, or author the locomotion
set too. Then **check it per character in a playtest: stand, walk, run, jump,
land, watching the LEGS.** Add a `locomotion` row to the pre-handover matrix, one
per playable character. No static check can see this - both clips are correct on
their own, and the defect exists only while they play together.
