# PPA override audit, Riotguard Werebeasts 0.2.5

Every value in the three override files was checked against what can actually be measured from the shipped nifs, the TWO 4.1 skeleton and the PPA 0.0.41 definitions. Files:

- `SKSE\Plugins\ppa-override-configs\beast_anatomy_werewolf.toml` (default, TWO CF cock) = **WW**
- `Optional - PPA SOS cock variant (use instead of the default file)\...\beast_anatomy_werewolf_sos.toml` = **SOS**
- `SKSE\Plugins\ppa-override-configs\beast_anatomy_werebear.toml` = **WB**

Blocks: 1 = male body (penis, anus, mouth, hands), 2 = male vagina-on-anus, 3 = female (WB and WW only).

**Status words:** `measured` (taken from the shipped mesh or skeleton by a stated method), `already-measured-kept` (measured in an earlier version, re-checked, unchanged), `estimate-replaced` (an earlier estimate or copy replaced by a measurement), `default-copied` (a PPA default or an AIO/example value, not derived from our meshes), `unknown` (no way to derive it from the PPA 0.0.41 reference or the meshes; the old value is kept and may be wrong).

**What PPA 0.0.41 does and does not say.** The beta reference gives one-line meanings only: Girth "average width of the penis"; TipExtension "length of the tip segment"; BaseOffset "offset for curve projection casting ... use NifSkope"; `Position.Offset` = the entrance; waypoint offsets are relative to the previous point; Hands `DetectionRadius` / `GripLength` / `ReleaseDistance` defaults 10 / 2 / 5 with a one-line meaning each. It does not say whether Girth is a radius or a diameter, how BaseOffset is applied, or how a hand mesh maps to the three Hands numbers, and it does not document `Priority`, `Predicates`, `Name` or `CollisionCylinder*` at all. Those are marked `unknown` rather than guessed.

## Changed in 0.2.5

| File / block / key | Old (0.2.4) | New (0.2.5) | Source | Status |
| --- | --- | --- | --- | --- |
| WW b1 `Penis.Girth` | 1.85 (near-tip median radius) | 2.35 | Average slice radius over the whole shaft of CanineRedHard `WereWolfPenis` (28 one-unit slices, WWD 2 frame) = 2.353. The old near-tip method gave 1.846. If PPA's "width" is a diameter the number would be 4.706. | measured; radius-vs-diameter **unknown** |
| WB b1 `Penis.Girth` | 1.38 (near-tip median radius) | 2.32 | Same method on the werebear cock (14 slices) = 2.319; near-tip 1.383; diameter reading 4.639. | measured; radius-vs-diameter **unknown** |
| WW b3 `Vagina.Position.Offset` | [0.0, 2.65, -10.71] | [0.0, 2.97, -11.09] | Rim loop (52 verts, mean radius 1.35) shared by `Female Light` and `Female Insides`, pelvis space | estimate-replaced (re-derived from geometry) |
| WW b3 `Vagina` first waypoint | [0.0, -2.3, 5.5] | [0.0, -2.18, 5.59] | Canal direction from 54 `Female Insides` verts weighted >= 0.5 to `VaginaDeep1`, centroid to entrance, unit vector x 6 | estimate-replaced |
| WW b3 `Anus.Position.Offset` | [0.0, -3.82, -10.28] | [0.0, -3.81, -10.13] | Rim loop (32 verts, radius 0.24) shared by `Female Light` and `Female Insides` | estimate-replaced |
| WW b3 `Anus` first waypoint | [0.0, -1.0, 5.9] | [0.0, -1.72, 5.75] | 11 `Female Insides` verts weighted >= 0.5 to `NPC Anus Deep2`, unit direction x 6 | estimate-replaced |
| SOS b3 vagina and anus entries and waypoints | same four values as WW b3 old | same four values as WW b3 new | Same female body, same measurement | estimate-replaced |
| WB b3 `Vagina.Position.Offset` | [0.0, 5.17, -10.98] | [0.0, 4.91, -10.12] | Centroid of the werebear `OBF_Labia` vulva (shipped werebear female nif), pelvis space | estimate-replaced |

## Kept (measured earlier, re-checked)

| File / block / key | Value | Source | Status |
| --- | --- | --- | --- |
| WW b1 `Penis.TipExtension` | 2.65 | Furthest vertex past `WWD 9` along +X = 2.653 (matches "length of the tip segment") | already-measured-kept |
| WB b1 `Penis.TipExtension` | 2.69 | Same method on the werebear cock = 2.688 | already-measured-kept |
| SOS b1 `Penis.Girth` 2.3, `TipExtension` 4.8 | 2.3 / 4.8 | Measured on the SOS cock (median radius within 4 units of `Gen06` 2.4; 2.3 within 2 units; furthest vertex past `Gen06` +Y 4.83). The SOS cock is not shipped here, so these were not re-measured in 0.2.5. Radius-vs-diameter unknown. | already-measured-kept |
| WW and SOS b1 `Mouth` Offset [0.0, 20.76, -1.57], waypoint 1 [0.0, -13.18, -0.29] (b3 identical) | measured 0.2.3 | Shipped werewolf `werewolfteeth.nif`, head-local frame of `NPC Head [Head]` (front-most and rear-most 1.0 unit). What PPA's mouth Offset means (lips or deeper) is not documented | already-measured-kept |
| WB b1 `Mouth` Offset [0.0, 20.99, -3.44], waypoint 1 [0.0, -13.13, -2.69]; b3 [0.0, 20.99, -3.44] | measured 0.2.2 | Werebear head, same method | already-measured-kept |
| WW b1/b2 male `Anus.Position.Offset` [0.0, -3.75, -10.14], waypoint [0.06, 0.49, 5.98] (also the b2 vagina-on-anus block) | measured 0.2.1 | `3BA_AnusRim` centroid and canal axis of `Werewolf Male - Base` (Riotguard Anatomica body) | already-measured-kept |
| WB b3 `Vagina` first waypoint [0.0, -1.74, 5.74] (unchanged from 0.2.4) | as in the file | Canal direction x 6. Re-checked in 0.2.5: direction from the new entry (0.00, 4.91, -10.12) to the centroid of the 193 werebear canal vertices weighted >= 0.5 to `VaginaDeep1` (0.00, 2.75, -2.98) is (0.00, -0.29, 0.96); x 6 = (0.00, -1.74, 5.74), i.e. the same numbers (the old entry gives the same result). The original 0.2.0 derivation is not recorded in the files, so this rests on the 0.2.5 re-check. | already-measured-kept |
| WB b1/b2 male `Anus.Position.Offset` [-0.04, -4.03, -13.54], waypoint [0.06, 0.68, 5.96] | measured 0.2.1 | `3BA_AnusRim` centroid and canal axis of the shipped werebear nif | already-measured-kept |
| `DeepNode` ("NPC Anus Deep2", "VaginaDeep1") in every block | as listed | The bone only the canal skin is weighted to; checked in all eleven body nifs (0.2.1). Whether overrides accept `DeepNode` is not verified in game. | already-measured-kept |
| WW and SOS b3 `Vagina` / `Anus` node names (`NPC L Pussy02`, `NPC R Pussy02`, `VaginaB1`, `Clitoral1`, `NPC LT/RT/LB/RB Anus2`) | as listed | Bones present in the shipped TWO 4.1 skeleton | already-measured-kept |

## Left unknown (the old number is kept; do not read it as measured)

| File / block / key | Value | Why unknown | Status |
| --- | --- | --- | --- |
| WW and SOS b1 `Hands.Left/Right` DetectionRadius / GripLength / ReleaseDistance | 15.0 / 3.0 / 7.5 | Hand geometry was measured (hand bone to `Finger22` 25.76; `Finger20` to `Finger22` 10.92; knuckle span `Finger10` to `Finger40` 8.10; mesh width 18.69; farthest vertex 33.92), but PPA 0.0.41 gives no human hand geometry and no formula from a hand mesh to these three numbers. The 15.0 was an estimate. | unknown |
| WB b1 `Hands.Left/Right` | 14.2 / 3.0 / 7.1 | Werewolf estimate scaled by a measured hand ratio, not an independent measurement. The werebear hand geometry is the same as the werewolf one except mesh width 19.30 and farthest vertex 32.08 (same skeleton). | unknown |
| WW, SOS and WB `Mouth` waypoint 2 (`NPC Neck [Neck]`) [0.0, 1.0, 1.0] and waypoint 3 (`NPC Spine2 [Spn2]`) [0.0, 4.0, 0.0] | PPA human defaults | Slab and ring centroids were computed on the bodies (see `PPA_measurements_0.2.5.txt`) but the rings picked were not trustworthy (the neck slab included arm geometry on the werewolf; the werebear rings had 5 to 7 vertices) and PPA gives no rule for turning a ring into a waypoint offset. Not written. | default-copied (human defaults), unknown for these bodies |
| WW, SOS and WB penis `BaseOffset` | [0.0, 0.0, 0.0] (SOS: [0.0, 1.206299, 1.206299], an AIO value) | PPA only says "use NifSkope". Measured for reference: first-3-unit centerline offset (y, z) in the `WWD 2` frame (-0.47, 0.00) werewolf CanineRedHard, (2.18, -0.01) werebear cock; shaft starts at x 2.40 (werewolf) and -2.01 (werebear). No documented way to convert those to the key. | unknown |
| Anus and Vagina `Scale`, `ScaleMax`, `GripStrength`, `GripClampForward`, `GripClampBackward`, `RubIntensity`, `OpeningOffset*` in every block | as in the files | Copied PPA defaults or AIO/example tuning scaled for our body size; no measurement exists for them. | default-copied |
| `Anus.Position.CollisionCylinderRadius` 1.5 (WB 2.0), `CollisionCylinderHeightModifier` 1.0 | as in the files | Not documented in the 0.0.41 reference. | default-copied / unknown |
| Anus and Vagina depth waypoint 2 (`NPC Spine1 [Spn1]` [0.0, 4.0, 0.0]) | as in the files | PPA default from the 0.0.41 examples. | default-copied |
| `Penis.Bones`, `LocalForwardAxis`, `RotateBase`, `PreserveHavokState`, `ClipFix` | as in the files | Bone chain from the shipped skeleton; axis and flags copied from the PPA 0.0.41 werewolf example. | default-copied |
| `Name`, `Priority` (200 / 210 / 220), `Predicates`, `Races` | as in the files | Not described in the 0.0.41 reference. `Races` ownership is deliberate: the werewolf files list only `Skyrim.esm|0CDD84`; the werebear file lists only `Dragonborn.esm|01E17B`. | unknown (ownership kept) |
| `ToggleAnusSMP`, `ToggleVaginaSMP` | false | Left false so PPA owns the openings; not a measured quantity. | default-copied |

Full measurement log: `PPA_measurements_0.2.5.txt` (same folder). Nothing here has been tested in game or in PPA.
