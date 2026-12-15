================================================================
 PIXEL BESTIARY: DEMONS & FIRE  (v1.0)
 PIXEL BESTIARY SERIES - Pack B4 - animated side-view monsters
================================================================
6 infernal monsters for platformers, side-scrollers, metroidvanias and side-view RPGs. Every monster faces RIGHT
(flip horizontally for left) in a side view with a slight 3/4 angle and comes with a full set: idle, move, attack
(with hit frame), hurt, death and spawn - the elite and the boss get a special move. Living fire is animated on the
bodies (flame manes, burning tails, fiery skulls).

  Regulars (32 x 32)   hellhound (run + walk, flame mane, horns), salamander (fire lizard), imp (winged,
                       throws fireballs), flame skull (floating, horned, wreathed in fire)
  Elite    (64 x 64)   cerberus (three-headed hellhound, roar special)
  Boss     (64 x 64)   demon lord (horned, winged; claw slash + hellfire special, rises from a ring of fire)
  FX                   hellfire bolt, fire impacts (32 + 64), lava splash, fire portal, burning ground, brimstone poof

----------------------------------------------------------------
HONEST COUNT
----------------------------------------------------------------
46 original animations - 333 original frames (counted by code: global md5 dedupe over every frame cell in the
pack, empty cells skipped; a frame that appears twice counts once).
NOT counted in those numbers (listed for transparency):
  colour variants (Recolors/: soulfire hellhound / cerberus / skull, frost salamander, goblin-green imp, void demon lord) .. 39 animations, 262 frames
  rotations / shifts <= 3 px / mirrors found among originals ............................ 0 frames (checked by code)
  left-facing versions: not included as files - flip horizontally in your engine.
Per category (originals):
  01_Hellhounds_Salamanders  13 animations     94 frames
  02_Imps_Flame_Skulls      12 animations     83 frames
  03_Elite_Boss             14 animations    106 frames
  04_Projectiles_FX          7 animations     50 frames

----------------------------------------------------------------
GAMEPLAY DATA (Data/monster_database.json + .csv, Data/monsters.json)
----------------------------------------------------------------
  per animation: monster, role (regular / elite / boss), anim, anim_type (idle / move / attack / hurt / death / spawn /
  special), file, sheet, cell size, frames, fps, duration, loop / once, anchor + anchor_px (feet = bottom-center),
  hit_frame (frame where damage lands / projectile spawns), hurtbox [x, y, w, h] (body box from the idle frame),
  attack_hitbox [x, y, w, h] (reach box on the hit frame, attacks only). Boxes are auto-measured from the pixels -
  a good starting point, tweak them to taste.
  Wiring tips: imp attack frame 4 = throw: spawn hellfire_bolt_loop_16 at the hand, play fire_impact_32 on hit.
  demon_lord_hellfire frames 0-3 = telegraph (fire gathers in the claws), the ground erupts in front on frame 4.
  demon_lord_spawn rises out of a ring of fire (or play demon_portal_loop_64 under it). cerberus roar frame 4 = fear or
  summon hellhounds (their spawn bursts out of a pillar of flame). burning_ground_loop_32x16 = hazard tile.

----------------------------------------------------------------
FOLDERS
----------------------------------------------------------------
  01_Hellhounds_Salamanders ... 04_Projectiles_FX  horizontal strips: name_WxH_Nf.png (N frames of W x H, left -> right)
  Spritesheets/                         grid sheets (column count in the file name)
  Recolors/                             colour variants (tagged, not in the headline count)
  Data/                                 monster database (json + csv), monsters.json (one row per monster)
  Engine/Godot4/  Engine/Unity/         SpriteFrames .tres per category, Unity import notes
  Example_Scenes/  Previews/  Palette/  6 example screens, overview pages + GIFs, FX64 palette files

----------------------------------------------------------------
ENGINE SETUP (short)
----------------------------------------------------------------
  Godot 4: Engine/Godot4/README_GODOT.txt (Nearest filter, load the .tres, offset = -anchor_px, flip_h for left).
  Unity: Engine/Unity/UNITY_IMPORT_NOTES.txt (PPU 16, Point, Grid By Cell Size, pivot = feet; SpriteRenderer.flipX for left).
  GameMaker: 'Import Strip Image' with frames = N from the file name, origin = anchor_px; image_xscale = -1 for left.

----------------------------------------------------------------
STYLE
----------------------------------------------------------------
Same 66-colour FX64 palette as the PIXEL FX series (files in Palette/). Monster bodies have the series outline
K #2b1e2f; magic, glows and sparks have no outline. Hits: 1 white flash frame, then recoil. Every size is drawn
natively (no scaled sprites). Matches the PIXEL FX packs (A1-A8) and PIXEL BESTIARY B1-B3.

----------------------------------------------------------------
THE PIXEL BESTIARY SERIES
----------------------------------------------------------------
  B1  Undead                 skeletons, zombie, ghost, skeleton knight, lich
  B2  Slimes & Critters      slime, bat, rat, spider, mushroom, king slime, broodmother
  B3  Beasts                 wolf, boar, snake, scorpion, hawk, dire bear, alpha wolf
  B4  Demons & Fire          hellhound, salamander, imp, flame skull, cerberus, demon lord
  B5  Golems & Elementals    stone, ice, fire, wind
  B6  Aliens & Robots        drones, mechs, aliens
  B7  Swamp & Sea            frogmen, crabs, eels
  B8  Dragons & Titans       dragons, giants, bosses
  Sister series: PIXEL FX (A1-A8, effects) and PIXEL ARSENAL (coming next: heroes, weapons, ships).

----------------------------------------------------------------
MADE WITH
----------------------------------------------------------------
Made with AI assistance - programmatically generated pixel art (Python + Pillow, every creature drawn pixel by pixel in code),
reviewed and curated. Cleanup pass (no orphan pixels, palette enforced) + a verifier that checks every frame.
