# Riotguard Werebeasts - Sealed Interim 0.2.6a

An interim build of the six werebear body meshes from Riotguard Werebeasts 0.2.6. In these meshes the separate anus meshes (`3BA_Anus` and `3BA_AnusRim`) are removed, and the opening in the werebear body is closed. It lets you keep using werebears until Riotguard releases his own fix.

This is a stopgap. Remove it once Riotguard's official fix is out.

## Requirements
- Riotguard Werebeasts 0.2.6, installed and working.

## Install (Mod Organizer 2)
1. Install this archive as a new mod. Name it **Riotguard Werebeasts Sealed Interim -** (the trailing " -" marks it as an update/patch for Riotguard Werebeasts).
2. In the left pane, place it **directly below Riotguard Werebeasts** so its six meshes win.
3. It adds no plugin. Nothing to enable in the right pane.

## Important: do not rebuild werebears in BodySlide
- While this mod is installed, do **not** build any werebear BodySlide project (Werebear Male - Base / Base (With Head) / Aroused / Aroused (Headless), Werebear Female - SMP / SMP (With Head)).
- Riotguard's BodySlide projects still contain the anus meshes. A BodySlide build restores them, and its output can overwrite these files.
- If you already built werebears in BodySlide, delete those built werebear meshes from your BodySlide output mod (or turn off that output) so this mod's meshes are used.
- Werewolf BodySlide projects are not affected. Build those as usual.

## What changed
- Removed shapes: `3BA_Anus` and `3BA_AnusRim`, in all six meshes.
- `werebear_body`: the opening is closed with 102 triangles made from the existing edge vertices. No vertices were added, removed or moved, so the vertex count and order are unchanged.
- The vertices around the closed opening were reweighted from the anus bones onto the pelvis and butt bones, with a smooth blend into the surrounding skin.
- `werebear_body` skin partition rebuilt cleanly: every vertex mapped, full bone palette, consistent triangle data.
- Unchanged: `Collision Anus`, the anus bones, every SMP XML and PPA config, all other shapes (fur, head, eyes, mouth, genital and collision shapes), all werewolf files, and all BodySlide projects.

## Files
```
meshes/actors/dlc02/werebear/body/werebear.nif          male, headless
meshes/actors/dlc02/werebear/body/werebear_female.nif   female, headless
meshes/BeastForm/werebear/werebear_withhead.nif         male, with head
meshes/BeastForm/werebear/werebear_female_withhead.nif  female, with head
meshes/BeastForm/werebear/werebearHard_smp.nif          aroused male, with head
meshes/BeastForm/werebear/werebearHard_headless_smp.nif aroused male, headless
```

## Uninstall
Disable or delete this mod in MO2. Riotguard Werebeasts' own meshes are used again.

## Status
Checked with numeric mesh checks only. **Not yet tested in game.**

## Credits
- **Riotguard**: werebear meshes, anus work and the Werebear Anatomica update. All the original work in these meshes is his.
- **That Guy (Coronerra)**: this interim edit and packaging.
