# Riotguard Werebeasts 0.2.6 (beta)

Werewolf and werebear body pack for **OStim Beast Form 1.1.1** (Growl setups: **1.1.3 or newer**, see below): everything Beast Form does not ship for the Riotguard werewolf and werebear bodies, in one FOMOD. Credit: **Riotguards, Coronerra and Frosferes**. Packaged by That Guy (Coronerra).

**Beta.** Nothing here has been tested in game, in BodySlide, in SMP, in PPA or in a nif viewer. 0.2.4 was a crash fix (the anus shapes `3BA_Anus` / `3BA_AnusRim` were stored without normals and tangents; they now use the standard skinned vertex format, still unproven in game). 0.2.5 adds a PPA value audit, per-setup plugin installs and a mesh sweep. See `CHANGES.md` for details and the "Not tested" list.

**0.2.6** has two changes:
1. **Werebear Anatomica update by Riotguards.** All six werebear BodySlide projects (Male - Base, Male - Base (With Head), Male - Aroused, Male - Aroused (Headless), Female - SMP, Female - SMP (With Head)) are replaced with Riotguards' update, byte for byte: the anus is now attached to the body (no see-through gap around the anus), and the Anatomica sliders from the werewolf project are added (12 opening sliders, 75 bulge sliders; 89 sliders on the male projects, 101 on the female). The default built werebear meshes are refreshed from the same nifs. Credit: **Riotguards** (werebear anus work and the Anatomica sliders fitted to the werebear). His own notes are in `docs\Riotguards_Werebear_Anatomica_update_CHANGES.md`.
2. **Beast Form Patch fix (Growl setups).** OStim Beast Form 1.1.3 lets a Growl player werebear (the Werewolf race wearing the werebear skin) use the aroused werebear body, by adding the Werewolf race to Beast Form's `OBL_WerebearArousedAA` record. `BeastFormWerebearBFAHeads - Beast Form Patch.esp` overrides that same record, loads later, and would have replaced the race list again. It now lists Werewolf (`Skyrim.esm` 000CDD84) too. **This needs OStim Beast Form 1.1.3 or newer** on the Beast Form side (older Beast Form builds do not add the race; the patch is harmless there, but a Growl player werebear gets no aroused body). The two optional Werebear Cock SMP plugins override the same record and got the same fix.

**Werebear head caveat (important).** The **"With Head"** werebear bodies already contain the head. With OStim Beast Form 1.1.3, go to its MCM, **Werebears (Growl)**, and switch the **head swap OFF** when you use a With Head body, otherwise the head is doubled. With the **headless** bodies (Male - Base, Female - SMP and Male - Aroused (Headless), which is also the mesh the Beast Form Patch points at) keep the head swap **ON**. "With Head" projects: Male - Base (With Head), Female - SMP (With Head) and the headed Male - Aroused.

## Requirements
- **OStim Beast Form 1.1.1** (any of its four setups; **1.1.3 or newer for the Growl setups**, for the Werewolf race the Beast Form Patch relies on) and the things it needs: OStim, OCum, SKSE, PapyrusUtil. **This pack installs after Beast Form**: put it below Beast Form in the MO2 left pane so its files win.
- **Textures** from their usual mods (none are shipped): TWO werewolf textures (`textures\actors\character\werewolf`), Anatomica anus textures (`textures\actors\character\male\anatomica`) for the visible anus on the werewolf male and every werebear body, werebear body, head, mouth and eye textures come from vanilla Skyrim (Dragonborn; in SE they are inside the Skyrim - Textures BSAs, which Growl relies on too). The aroused werebear's cock and balls textures are included in OStim Beast Form 1.1.3 (original textures under `textures\BeastForm\werebear`).
- By setup: **Growl and Growl + TWO** need *Growl - Werebeasts of Skyrim*; **TWO and Growl + TWO** need *TWO - Total Werewolf Overhaul* (`Werewolves.esp`; this pack ships a byte-identical copy of its 4.1 skeleton, but you still need TWO for the werewolf race, textures and other assets).
- **Better Facial Animations 5.0.6** for the BFA heads (the werewolf `.tri` morph files come with Beast Form).
- Soft: **Procedural Penis Animations 0.0.41** (beta) for the PPA configs (only override tomls are shipped, no DLL); an SMP/HDT-SMP setup for the XMLs.

## Install
1. Install OStim Beast Form 1.1.1 first.
2. Install this zip in MO2 and answer two questions:
   - **Beast Form setup:** Growl (default, Nolvus), Growl + TWO, TWO, or Vanilla. This decides which plugins are installed. MO2 pre-selects TWO or Growl + TWO when it sees the matching plugins active.
   - **Softbody, yes or no:** *No* installs the regular SMP XMLs; *Yes* installs the softbody XMLs plus **exactly one** softbody-paths plugin for your setup.
3. Put the mod below Beast Form, then enable the plugins from the list for your setup (below). Leave a plugin off if a master is missing.
4. Optional: open BodySlide, filter `Werebeasts`, tweak and Build. Default builds are already in place.

## Plugins per setup (enable in this order, all after the Beast Form plugins)
All plugins are ESL-flagged. Only the plugins listed for your setup are installed.

| Setup | Enable list |
| --- | --- |
| **Vanilla** (Beast Form core 10_Vanilla; its plugin is also named `OStim_Beast_Form_TWO.esp`) | 1. `BeastFormWerebearBFAHeads.esp` 2. `BeastAnatomy_OCumUrethra.esp` (after `OCum.esp`) 3. Softbody = Yes: `OStim_Beast_Form_Vanilla - Softbody Paths.esp` (after `OStim_Beast_Form_TWO.esp`) |
| **TWO** (core 20_TWO, needs `Werewolves.esp`) | 1. `BeastFormWerebearBFAHeads.esp` 2. `BeastAnatomy_OCumUrethra.esp` 3. Softbody = Yes: `OStim_Beast_Form_TWO - Softbody Paths.esp` (after `OStim_Beast_Form_TWO.esp`) |
| **Growl** (core 30_Growl, `OStim_Beast_Form_Merged.esp`) | 1. `BeastFormWerebearBFAHeads.esp` 2. `BeastFormWerebearBFAHeads - Growl Patch.esp` (mandatory with Growl) 3. `BeastFormWerebearBFAHeads - Beast Form Patch.esp` (after `OStim_Beast_Form_Merged.esp`) 4. `BeastAnatomy_OCumUrethra.esp` 5. Softbody = Yes: `OStim_Beast_Form_Merged - Softbody Paths.esp` (after `OStim_Beast_Form_Merged.esp`). Optional: one Werebear Cock SMP plugin |
| **Growl + TWO** (cores 30_Growl and 31_Growl_TWO_addon) | Same as Growl, but step 5 is `OStim_Beast_Form_Merged_TWO_Patch - Softbody Paths.esp` (after `OStim_Beast_Form_Merged_TWO_Patch.esp`) |

What each plugin does:
- `BeastFormWerebearBFAHeads.esp`: BFA werebear heads (Bethesda masters only), every setup.
- `BeastFormWerebearBFAHeads - Growl Patch.esp`: puts the heads on the Growl werebear race. Growl setups only.
- `BeastFormWerebearBFAHeads - Beast Form Patch.esp`: points Beast Form's `OBL_WerebearArousedAA` at the headless aroused werebear (`BeastForm\werebear\werebearHard_headless_smp.nif`, shipped here) so scenes do not double the head. Since 0.2.6 it also lists the Werewolf race (`Skyrim.esm` 000CDD84) as an additional race, the same as Beast Form 1.1.3 does, so a Growl player werebear still gets the aroused body (needs Beast Form 1.1.3 or newer). Growl setups only (the record exists only in the Growl core). Masters: Skyrim, Dawnguard, Dragonborn, `OStim_Beast_Form_Merged.esp` (0.2.5 dropped the JS Emissive Eyes, Growl, OStim and OCum masters it never used).
- `BeastAnatomy_OCumUrethra.esp`: urethra node for OCum (`meshes\OCum\UrethraNodeBeastAIO.nif`). Needs `OCum.esp`.
- Softbody paths plugins (Softbody = Yes only, one per setup): override two Beast Form ARMA records (`NakedTorsoWerewolfBeast`, `OBL_WerewolfAddonAA`) so the female body and aroused cock use the `coronerra\twosoftbody` meshes. Do not use one on another setup's core.
- `Optional - Werebear Cock SMP plugins (use at most one)\` (Growl setups only): `BeastAnatomy_WerebearCockSMP.esp` (headed `werebearHard_smp.nif`) or `... - BFA Heads.esp` (headless). Copy **at most one** to the mod root. They keep the JS Emissive Eyes master of the original Cock SMP pack, which Beast Form's Growl core needs anyway. With the Beast Form Patch above the BFA Heads one is redundant.

In BFA's race filters tick `DLC2WerebearBeastRace` (Dragonborn.esm 01E17B). No Nemesis/Pandora run is needed.

## What is in it
- BodySlide group **Werebeasts** (13 projects), self-contained werewolf ShapeData under our own names, werebear ShapeData, and **default built meshes** at the game output paths so it works without running BodySlide.
- The werewolf **skeleton** (byte-identical to TWO 4.1).
- BFA werewolf head nifs (male, female, teeth, eyes) and BFA werebear heads.
- Every SMP XML the meshes point at, every PPA override toml, and optional extras.
- 16 placeholder texture guides (text files naming the files that go in each texture folder; **no textures**).
- Not duplicated (Beast Form ships them): scripts, scenes, animations, icons, the werewolf BFA plugins and `.tri` files, `werewolfsheath.nif`, `UrethraNodeWerewolf.nif`, everything vampire lord.

## BodySlide projects (group `Werebeasts`, 13 projects)
| SliderSet name | Output file | SMP XML the nif points at |
| --- | --- | --- |
| Werewolf Male - Base | `meshes\actors\werewolfbeast\character assets\MaleBodyWerewolf` (_0/_1) | `HDTWerewolfMale.xml` |
| Werewolf Male - Aroused | `...\character assets\CreatureFramework\CanineRedHard` | `HDTWerewolfGenitals.xml` |
| Werewolf Male - Aroused Softbody | `...\character assets\coronerra\twosoftbody\CanineRedHard` | `coronerra\OBF_TWOSoftbodyGenitals.xml` |
| Werewolf Female - 4 Breasts SMP | `...\character assets\FemaleBodyWerewolf` (_0/_1) | `HDTWerewolfFemale.xml` |
| Werewolf Female - 2 Breasts SMP | `...\character assets\FemaleBodyWerewolf` (_0/_1) | `HDTWerewolfFemale.xml` |
| Werewolf Female - 4 Breasts Softbody | `...\character assets\coronerra\twosoftbody\FemaleBodyWerewolf` (_0/_1) | `coronerra\OBF_TWOSoftbodyFemale.xml` |
| Werewolf Female - 2 Breasts Softbody | `...\character assets\coronerra\twosoftbody\FemaleBodyWerewolf` (_0/_1) | `coronerra\OBF_TWOSoftbodyFemale.xml` |
| Werebear Male - Base | `meshes\actors\dlc02\werebear\body\werebear` | `OBF_WerebearMale.xml` |
| Werebear Male - Base (With Head) | `meshes\BeastForm\werebear\werebear_withhead` | `OBF_WerebearMale.xml` |
| Werebear Male - Aroused | `meshes\BeastForm\werebear\werebearHard_smp` | `OBF_WerebearArousedMale.xml` |
| Werebear Male - Aroused (Headless) | `meshes\BeastForm\werebear\werebearHard_headless_smp` | `OBF_WerebearArousedMale.xml` |
| Werebear Female - SMP | `meshes\actors\dlc02\werebear\body\werebear_female` | `OBF_WerebearFemale.xml` |
| Werebear Female - SMP (With Head) | `meshes\BeastForm\werebear\werebear_female_withhead` | `OBF_WerebearFemale.xml` |

The werebear nifs load only the one `OBF_Werebear*.xml` named above (their HDT extra data). The older werebear nifs also carried the path `BeastAnatomy\BeastAnatomy_WerebearCock.xml` as an unused string-table entry; Riotguards' 0.2.6 nifs no longer list it, which changes nothing in game. The file is still shipped. XMLs live in `SKSE\Plugins\hdtSkinnedMeshConfigs\` (werebear ones under `BeastForm\werebear\`).

Notes:
- ShapeData lives in `CalienteTools\BodySlide\ShapeData\<DataFolder>\`, osp files in `...\SliderSets\`, the group in `...\SliderGroups\Werebeasts.xml`.
- **Werewolf Male - Base** is Riotguard's Anatomica werewolf body with the visible anus.
- **Werewolf female, four projects.** 4 Breasts keeps TWO's upper and middle pairs (the lower pair is removed); 2 Breasts keeps only the upper pair (the middle mound is flattened numerically, no in-game look). All four keep TWO's `AnusGaping`, `AnusPuffy` and `Innieoutie` sliders under the SliderCategories group **Vagina and Anal** (`TWO Categories.xml` is shipped). The female does not have the male Anatomica `3BA_Anus` shapes.
- **Shared output paths:** build only one SMP female variant and only one Softbody female variant. The installed female defaults are the 4 Breasts builds.
- **The two werewolf Aroused projects** are plain projects with no sliders (no morph data exists for TWO's CF cock): Build writes the nif unchanged.
- **Werebear projects (Riotguards' Anatomica update, 0.2.6):** male projects have 89 sliders, female 101 (existing sliders kept; added: Anatomica Gape, Swell, Ring, Wink, Rosebud, Pucker, Lips, Donut, Pout, Canal, AnalLoose_v2, AnalPosition_v2 and 75 Anatomica Bulge sliders, plus body and fur lines on AnusGaping). **Tick "Build Morphs" when you build**, as he notes. The projects need nothing from other mods: every file they reference (`.nif`, `.osd`) is shipped in `ShapeData`, there are no zap or reference-shape entries. His new sliders have no entry in `TWO Categories.xml`, so BodySlide lists them without a category. The default built meshes in `meshes\` are his nifs at slider zero, so you do not need to build anything.
- **Werebear softbody:** regular and softbody werebear meshes are the same file; the Softbody answer swaps the XML.

## PPA overrides (written for Procedural Penis Animations 0.0.41)
Only `ppa-override-configs` tomls are shipped (no DLL, no core config): install PPA from its own page.
- `beast_anatomy_werewolf.toml` (default, TWO CF cock) or `Optional - PPA SOS cock variant (use instead of the default file)\...\beast_anatomy_werewolf_sos.toml`. **Install only ONE of the two.** `beast_anatomy_werebear.toml` covers the werebear.
- **`docs\PPA_audit_0.2.5.md` lists every value with its old value, new value, source and status** (measured / already-measured-kept / estimate-replaced / default-copied / unknown). Short version: cock Girth and TipExtension, the female werewolf vagina and anus entries and directions, the werebear female vulva, the werebear and werewolf Mouth entries and the male anus entries are measured on the shipped meshes. **Unknown, kept at the old number and labelled so:** Hands (both bodies), the Mouth Neck and Spine2 waypoints, penis `BaseOffset`, and the copied PPA defaults (Scale, Grip*, RubIntensity, OpeningOffset*, CollisionCylinder*, Priority). PPA's reference does not say whether Girth is a radius or a diameter (we use the radius, 2.35 werewolf and 2.32 werebear).
- **01E17B:** the werewolf files list only WerewolfBeastRace (`Skyrim.esm|0CDD84`); the werebear file lists only DLC2WerebearBeastRace (`Dragonborn.esm|01E17B`). A Growl werebear therefore gets only the werebear file, which carries its own Mouth and Hands.
- **Growl werebears and PPA (note added in Beast Form 1.1.4):** with Growl, werebears are the werewolf race (`Skyrim.esm` 000CDD84) wearing the werebear skin, so Accurate Penetration uses the werewolf measurements (`beast_anatomy_werewolf.toml`) for them. The werebear measurements (`beast_anatomy_werebear.toml`) apply only to the vanilla Dragonborn werebear race (`Dragonborn.esm` 01E17B). This is expected and not a bug.
- `ToggleAnusSMP` / `ToggleVaginaSMP` stay `false` (PPA owns the openings). `DeepNode` lines are not verified in game: delete them if PPA complains. Reload with F5 in game; PPA's debug bones help tuning.
- Which override covers which mesh: werewolf male and aroused meshes use `werewolf.toml` block 1 (block 2 = male vagina-on-anus); the four female werewolf meshes use block 3 (priority 210); werebear male meshes use `werebear.toml` blocks 1 and 2, the werebear female meshes block 3 (priority 220). The Softbody answer changes XML files only, not which override matches.

## Tweak guide
- **Which XML is active:** the one at the path in the nif; alternatives are plain folders: `Optional - XML sets\<Body>\` (regular or softbody, collision on or off) and `Optional - Dynamic SMP openings\<Body>\`. Copy a file over the default name to switch.
- **Skeleton:** `meshes\actors\werewolfbeast\character assets\skeleton.nif`, byte-identical to TWO 4.1 (SHA-256 starts `3f3c73a1`); werebears use it too (DLC2WerebearBeastRace on Growl).

## Credits and permissions
Body pack credit: **Riotguards, Coronerra and Frosferes**.
- **Frosferes** (TWO - Total Werewolf Overhaul) has granted permission to redistribute **anything we edited** of TWO-origin werewolf body geometry. We edited the werewolf body ShapeData this pack ships. The unedited TWO-origin parts still inside those files are listed in CHANGES.md.
- **The skeleton** is a straight copy of TWO 4.1's, not an edit; the relayed permission covers what we edited, so coverage of this file is **unverified** and is flagged for the owner's decision.
- **The four `CanineRedHard.nif` files** (two ShapeData sources, two default builds) are the TWO Creature Framework cock; they were not verified as edited by us, so the permission may not cover them. Flagged for the owner's decision.
- **Riotguard** has permission for the male anuses (the Anatomica werewolf canal and rim).
- **Riotguards, 0.2.6 werebear update:** the six werebear BodySlide projects (anus attached to the body, Anatomica sliders fitted to the werebear) are his work, shipped unchanged from his "Werebear Anatomica update" files. The Anatomica sliders originate in the Anatomica werewolf project (credit as above). The pack is packaged by That Guy (Coronerra).
- **Werewolf BFA heads:** come from TWO (Frosferes), used with his permission (per That Guy (Coronerra)), with our BFA brow morphs.
- **Werebear BFA heads:** built from Monster Lipsync SE meshes plus our BFA morphs. **No Monster Lipsync permission is recorded.**
- **Werebear bodies and heads:** our own modifications of the original werebear, made BFA-compatible (per That Guy (Coronerra)).
- No Beast Form, OCum, PPA, Growl or BFA files are redistributed.

## Remaining gaps
- PPA: Hands, Mouth Neck / Spine2, `BaseOffset` and the copied defaults are unknown (see `docs\PPA_audit_0.2.5.md`); the meaning of PPA's mouth `Offset` (lips or deeper) is undocumented; Girth radius-vs-diameter is unverified; `DeepNode` is unverified in game.
- The female werewolf uses TWO's own displayed anus and sliders; the male Anatomica anus canal was not added to her. The 2 Breasts flatten is numeric only.
- The mesh sweep (`docs\mesh_sweep_0.2.5.txt`) found no further defect, but 42 TWO-derived shapes store a few non-unit normals inherited from TWO; they were left alone.
- No textures are shipped.
- 0.2.6: the PPA measurements were taken on the 0.2.5 werebear meshes. Riotguards' nifs change only `werebear_body` (91 new vertices around the anus) and leave `3BA_Anus`, `3BA_AnusRim`, `Collision Anus`, `OBF_Labia`, `OBF_VaginaCanal`, the cock, the head and every bone untouched, so the tomls were not re-measured. The anus and vagina SMP XMLs and PPA values are unproven with the attached anus rim.
- Nothing has been run in game, in MO2's installer, in BodySlide, in SMP, in PPA or in a nif viewer.
