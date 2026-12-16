# OStim Beast Form 1.1.8 (Skyrim SE / AE)

![OStim Beast Form](docs/OStim_Beast_Form_cover.jpg)

Download 1.1.8 from the [Releases](https://github.com/Coronerra/OStim-Beast-Form/releases/tag/v1.1.8) page: `OStim_Beast_Form_1.1.8.zip` (the mod, FOMOD installer) and `OStim_Beast_Form_1.1.8_Source.zip` (Papyrus source, installer and build tools). The full readme is below and in `docs/README_OStim_Beast_Form.txt`.

```text
OStim Beast Form 1.1.8 (Skyrim SE / AE)
by That Guy (Coronerra)
Technical readme and source: https://github.com/Coronerra/OStim-Beast-Form
For adults only (18+).

OStim scenes for werewolves, werebears and Vampire Lords. Standalone: it
needs no creature framework and adds no other creatures, so your
animation limits are spent on beast form only.

New in 1.1.8 (details in CHANGELOG.txt):
- The werewolf's tongue now moves: the tongue in the werewolf teeth mesh
  follows the tongue bones that Billyy's animations (and other packs)
  animate, so it can stick out, hang and curl. Part of the Riotguard body
  pack option; lip sync and Monster Lipsync faces are unchanged.
- Growl: Beast Form no longer overrides Growl's werewolf race settings
  (female voice, equip and body slots, turning speed, lip sync phonemes,
  attacks, no item pickup or dual wield); only the changes Beast Form
  needs are kept (werewolf head parts, JS Emissive Eyes' eye spell, the
  T.W.O sheath skin, Her Werewolf's female skeleton).

New in 1.1.7 (details in CHANGELOG.txt):
- Her Werewolf: women who turn now get her body (the patch's female weight
  slider was on, so no body was built and only a head showed).
- NPCs who change take off their clothes first and put them back on after;
  if the werewolf body is not on them, it is put on.
- Beast Blood: new option "Essential NPCs can catch it" (followers and
  spouses are usually essential). "Forget all" now lets those NPCs catch it
  again.
- SkyrimNet: catching it adds a memory of what it feels like.

New in 1.1.6 (details in CHANGELOG.txt):
- Rewrote all in-game SkyrimNet scene descriptions to be more explicit and
  accurate; group scenes now make clear the beasts only focus on the human
  partner.
- Bitch in Heat now announces that the sounds and scent draw nearby beasts.
- Removed stale hub descriptions; every Billyy hub and start pose has one.

New in 1.1.5 (details under WHAT YOU GET, and in CHANGELOG.txt):
- Endless beast form: no timer; hold the shout key to change back.
- Beast Blood (MCM page): partners can catch lycanthropy or vampirism;
  the Call the Blood power changes the NPCs you infected into their beast
  form and back; with SkyrimNet they can also change when you ask them.
- Bitch in Heat: during a beast scene in the wilds, other friendly
  beasts hear it, come and join in one group scene.
- An optional Billyy animation page (werewolf and Vampire Lord scenes with
  hub icons), a load order for every setup, and installer and
  text clean-up. The aroused Vampire Lord and werebear bodies now use
  Beast Form's own folder.

PERMISSIONS: keep the existing credits (Billyy, Frosferes / TWO,
Riotguards and the other credited authors) in place.

=====================================================================
WHAT THIS IS
=====================================================================
OStim Beast Form is an enabling framework for werewolves, werebears and
Vampire Lords in OStim. It ships no bodies, and anyone can make bodies for
it. It starts OStim scenes while you are in beast form, keeps your beast
form from running out mid-scene, and works with vanilla, Growl and Total
Werewolf Overhaul (TWO).

It points every body, aroused swap and add-on at the stock vanilla file
paths, so any body set drops straight in. Documented hooks (ModEvents,
JSON files, path contracts) are for other authors; see
Docs\OStim Beast Form\Extension_Guide.txt. Beast Form is standalone: it
needs no other creature framework.

=====================================================================
THE SHORT VERSION
=====================================================================
1. Install with MO2 and read every installer page.
2. Page 1, pick the ONE setup you use:
   - Vanilla / FSMP (no TWO, no Growl)
   - TWO 4.1, no Growl
   - Growl (the Nolvus default)
   - Growl + TWO 4.1
3. Next pages: the optional Riotguard Werebeasts body pack (with its
   softbody question), the female werewolf body
   (Riotguard / your own, or Her Werewolf by Saruzoru), the werewolf cock
   (Beast Form's, or BakaFactory's ABC cocks), then Optional extras:
   Billyy animations (werewolf and Vampire Lord scenes; tick it unless
   you make or use your own scenes).
4. The OCum page appears only if OCum is active: pick your OCum script
   variant.
5. Last page: read and tick the acknowledgement.
6. Copy the files listed in the PUT_..._FILES_HERE.txt notes (see below).
7. Put the plugins in the order under LOAD ORDER below.
8. Run Pandora (or your behavior engine) again, then start the game.
Enable your plugins (OCum, TWO, Growl) BEFORE installing: the installer
decides some pages from the plugins that are active at that moment.
Reinstall if you add one later.

=====================================================================
BODY SETS: THIS MOD SHIPS NO BODY MESHES
=====================================================================
Beast Form is a framework. It uses the stock vanilla paths:
  meshes\actors\werewolfbeast\character assets\   (werewolves)
  meshes\actors\dlc02\werebear\                    (werebears)
  meshes\actors\vampirelord\character assets\body\ (vampire lords)
Whatever body mod sits at those paths is the body you get. Without a body
set, the same paths use TWO's, Growl's or vanilla bodies, so nothing goes
missing.

The Riotguard Werebeasts body pack by Riotguards is the first body set
built on this framework: Riotguards' male werewolf body (T.W.O's, converted
to have an anus) and werebear bodies, plus the T.W.O female werewolf body
and the T.W.O werewolf cock.
This all-in-one build includes it as an optional installer page; it is
not required, and it is not the only one. Other authors are welcome to
make their own sets, patches and hubs; Docs\OStim Beast Form\
Extension_Guide.txt is the contract. If you use a separate body pack
instead, put it BELOW
Beast Form, Growl, TWO and Monster Lipsync in the MO2 left pane so its
meshes win at the stock paths.

Her Werewolf by Saruzoru (female werewolves: her own body, female
skeleton, fur and animations): https://www.nexusmods.com/skyrimspecialedition/mods/201792
Install it first, then pick "Her Werewolf" on Beast Form's "Female
werewolf body" page. That installs OStim Beast Form - Her Werewolf.esp
(Beast Form's werewolf race with her female skeleton, her body on the
vanilla path) and leaves out this mod's T.W.O female werewolf meshes. In
MO2's left pane put Her Werewolf ABOVE Beast Form. For the Vanilla,
Growl and Growl + TWO setups; with TWO 4.1 alone TWO's race is used, so
there is no patch. Don't build the T.W.O female werewolf BodySlide
sets with Her Werewolf: they write to the same mesh paths.
Her Werewolf has the better body, but for now no facial movement (her
head is part of the body, so Beast Form hides its own talking head on a
woman in werewolf form) and no BodySlide support. Pick the T.W.O female
body if you want both. Beast Form will be updated if Her Werewolf adds
them.

BakaFactory's ABC cocks (optional): pick "BakaFactory ABC cocks" on the
"Werewolf cock" page to use ABC's werewolf cock and aroused Vampire Lord
body instead of Beast Form's. Get ABC from BakaFactory and install it
first: https://subscribestar.adult/posts/1142672
That installs OStim Beast Form - ABC Cocks.esp, which only points Beast
Form's cock and aroused Vampire Lord body at ABC's meshes. Beast Form
doesn't use ABC's plugins, and ABC's creature content isn't part of this
mod. Werebears keep their own cock, and the softbody cock paths are not
installed with this option. Beast Form's animation skeleton has the same
bones as ABC's, so let Beast Form's skeleton.hkx win.

Vampire Lords: Beast Form ships no vampire lord body either. The female
vampire lord keeps the vanilla body (or the one your vampire lord body
mod provides) at the vanilla Dawnguard path. The male-only aroused
vampire lord and werebear swaps never apply to female actors: the swap
script checks the actor's sex first.

Female werewolves, werebears and vampire lords: two-breasted bodies only.
Breast physics need a body that carries them. Beast Form cannot turn
physics on by itself (the body mesh names its own physics file); the MCM
Body page reads the actor and tells you whether the breast bones exist.
Reference configuration and the contract are in Docs\OStim Beast Form\
Physics\.

=====================================================================
WHY SOME FOLDERS ONLY HAVE A PUT_..._FILES_HERE.txt
=====================================================================
This mod only ships files I made or changed myself. Files made by other
authors that I didn't change aren't included. Each spot where one of those
files goes has a PUT_..._FILES_HERE.txt that says which file goes there
and where it comes from. You can leave them alone if the mod named in the
note is already installed, because it puts its files in the same place.

  PUT_TWO_FILES_HERE.txt          TWO 4.1 male body, skeleton, head parts,
                                  textures (cores A and C without TWO)
  PUT_VAMPIRE_LORD_FILES_HERE.txt Monster Facial Animation's headless
                                  Vampire Lord bodies and heads
  PUT_WEREBEAR_FILES_HERE.txt     werebear meshes (Growl core only)

Werebear paths (Growl core): exploration form uses the vanilla Dragonborn
paths (meshes\actors\dlc02\werebear\); Growl ships no werebear meshes of
its own and uses them. In scenes a Growl werebear keeps its
werebear body and gets the T.W.O werewolf cock (it is the Werewolf race,
so the werewolf aroused body fits it). The aroused Vampire Lord body goes to
meshes\BeastForm\vampirelord\vampirelordHard.nif; a body set can supply it.

=====================================================================
TWO TEXTURES (Vanilla and Growl setups)
=====================================================================
The werewolf bodies, heads and cock use Frosferes' TWO - Total Werewolf
Overhaul 4.1 textures, which are not included here (they are his and I
didn't change them). Get TWO 4.1 from its download page:
  https://www.loverslab.com/files/file/15605-two-total-werewolf-overhaul/
From TWO's main download ("Core" folder) you need these textures (the
TWO plugin, Werewolves.esp, is NOT needed for the Vanilla and Growl
setups):
  textures\actors\character\werewolf\    body, head and mouth, with
                                         their _n and _sk maps
  textures\actors\character\eyes\        eyewerewolfbeast*.dds
  textures\morenastycritters\werewolf\    werewolfpenis_red / _n / _sk
                                         and werewolfballs / _n / _sk
                                         (the cock; purple without them)
Easiest: install TWO's main download as its own mod in MO2 and leave its
plugin unticked, or copy those folders in. Optional: TWO's Alternate
Textures (same page) for another fur colour and eyes; it only replaces
the body and head colour, the normal maps and the brown eyes, so it does
not replace the main download. The PUT_TWO_FILES_HERE.txt notes list the
same files per folder.

=====================================================================
WHAT YOU GET
=====================================================================
- Start-scene hotkey while you're a werewolf, werebear or (1.1.4) Vampire
  Lord, out of combat: aim at an adult NPC and press it. Default: Up Arrow
  (new games; an existing save keeps whatever key it had, including
  "none"). Remap or unbind it in the MCM. The beast timer pauses during
  werewolf and werebear scenes (a Vampire Lord has no such timer).
- Gesture start key (MCM > Key, OFF by default): tap to start, hold the key
  and press a direction key to start from that category, double tap to
  also bring the nearest eligible follower. Use a start key that is not one
  of the direction keys. Movement controls are never disabled.
- New in 1.1.4:
  * Vampire Lord: the start key and the gesture key work in Vampire Lord
    form too, with Beast Form's Vampire Lord start poses and hubs (and any
    Vampire Lord scenes you have installed).
  * Beast partner: aim the start key at someone in the same beast form
    (werewolf or werebear with werewolf or werebear, Vampire Lord with
    Vampire Lord) to start a beast couple scene: male + female, female +
    male, or (werewolves) two males. Needs couple scenes (start scenes
    OBFWerewolfIdleCC.. / OBFVampireLordIdleCC..) from an animation pack;
    without them you get a short message and nothing starts. Animals and
    other creatures are never accepted.
  * Beast Pairing (MCM > Settings > "Know the Beast Pairing power"): a
    lesser power. Aim at an adult person and use it, then aim at someone in
    beast form (werewolf, werebear or Vampire Lord) and use it again, in
    either order. The two start an OStim scene together while you watch.
    Use it on your current pick again to clear it. It refuses children,
    animals and other creatures, and anyone dead, disabled, hostile,
    fighting or already in a scene. The power is added from the MCM (no
    spell tome to find, nothing placed in the world).
  * Gesture order (MCM > Key): "In order" (default) steps through every
    fitting scene of a category by name and wraps around after the last;
    "Random" is the old behaviour (a random fitting scene, never the one
    you just played).
  * Direction keys (MCM > Key): arrow keys (default) or W A S D.
  * Target reach and aim cone (MCM > Settings): how far (100 to 3000
    units) and how wide (narrow / normal / wide) the start key and the
    Beast Pairing power look for someone in front of you when nothing is
    under the crosshair. Someone under the crosshair is always used.
- Climax feeds the beast timer (MCM > Feeding): a few minutes per climax,
  capped, only while the timer is paused for your scene.
- Combat pause (MCM > Combat, OFF by default): fighters who are attacking
  the people in your scene stand down, then resume when it ends.
- Anatomy size menu (MCM > Size, OFF by default): XS to XXL, global or per
  kind, optional variation. VISUAL SIZE ONLY: it scales the male beast's
  genital bones during a scene. Needs RaceMenu's NiOverride.
  PPA (Accurate Penetration / Procedural Penis Animations), checked for
  1.1.4: PPA has no Papyrus functions and no ModEvent that Beast Form could
  call to tell it a size. Its only outside interface is a C++ API for other
  SKSE plugins (Beast Form ships no DLL), and its settings are toml files
  read by PPA itself. PPA does have two experimental options,
  UseMeshLength and UseMeshGirth, that measure the penis from the mesh.
  Whether that measurement sees the scaled bones, and whether it is taken
  before or after Beast Form scales them at scene start, is not documented
  and has not been tested in game. So the size menu stays visual only.
  In-game test: turn on the size menu with XXL, play a scene with PPA, and
  compare the depth with M; then try again with UseMeshLength /
  UseMeshGirth on in PPA's settings.
- Transformations during a scene (1.1.2, MCM > Settings, ON by default):
  if a werewolf transformation starts while you are in an OStim scene
  (Growl's night / dream transformation is the known case), it is held
  back and cast again a few seconds after the scene ends. With Growl this
  is a clean block. Without Growl it cannot be blocked, so the scene is
  ended instead. Werebear: only where it uses the same transformation
  effect. Vampire Lord: not covered. See CHANGELOG.txt for the limits.
- Icons: the hub icons only (interface\OStim\icons\OBeastForm and
  OBeastLite), always installed. Icon art: That Guy (Coronerra).
  Scene icons: use OIcon Forge, which draws a pose icon for every scene
  automatically (Beast Form's, the Billyy page's and any other pack's) and
  leaves the hub icons alone:
  https://www.nexusmods.com/skyrimspecialedition/mods/201790
  Without it, scene buttons show OStim's default look.
- Beast Aware / SkyrimNet: NPCs are told when someone transforms, while
  they're transformed, and when they turn back, with the beast's size,
  arousal band and climax count when known. Vampire Lords can be sex
  partners when the NPC wants it (SkyrimNet / OStimNet).
- Werewolves and Vampire Lords are their own OStim actor types (male and
  female), so every pack with werewolf or vampire lord scenes shows up.
  Couples scenes (two werewolves, two vampire lords) come from animation
  packs that add them.
- This mod's own start poses, hubs and menus (all Beast Form scene IDs:
  OBF... and OBL...). They never replace files from any animation pack.
- Big loads and Beast Pie (OCum, MCM): werewolves and werebears get big
  loads; the creampie holds through beast form.
- Growl core: werebears. MCM "Werebears use werewolf scenes".
- Werebears with Growl (1.1.3): Growl makes you the Werewolf race and
  equips the Dragonborn werebear skin as armor. Beast Form now treats
  that as a werebear: the log, Beast Aware (SkyrimNet), the size menu
  and the scene hook say "werebear" instead of "Werewolf". OStim
  scenes still use the Werewolf actor type (as with "Werebears use
  werewolf scenes"), so every werewolf scene still plays.
  MCM > Settings > Werebears (Growl), three switches, all ON:
  * Keep your werebear skin on in scenes: marks the skin OStimNoStrip
    in memory so OStim does not undress it (a KID ini that does the
    same is fine alongside it).
  * Hide the werewolf head on a werebear: Growl makes a werebear from
    the Werewolf race, which carries Beast Form's werewolf head. While
    the bear skin is worn, the werewolf head, teeth and eyes are hidden,
    so only the werebear body's own head shows. The werebear bodies have
    their head built in (the Riotguard page installs the headed ones).
    It hides the face node (all head parts), so the bear's built-in head
    is the only one.
  * Werebear aroused body: needs a werebear aroused mesh at
    meshes\BeastForm\werebear\werebearHard_smp.nif, which this mod no
    longer ships; without one, a Growl werebear gets the T.W.O werewolf
    cock in scenes.
- Accurate Penetration (PPA) and Growl werebears (1.1.4 note): with
  Growl, werebears are the werewolf race (Skyrim.esm 000CDD84) wearing
  the werebear skin, so Accurate Penetration uses the werewolf
  measurements (beast_anatomy_werewolf.toml) for them. The werebear
  measurements (beast_anatomy_werebear.toml) apply only to the vanilla
  Dragonborn werebear race (Dragonborn.esm 01E17B). This is expected
  and not a bug.
- New in 1.1.8:
  * The tongue in werewolfteeth.nif (the visible werewolf tongue) now
    follows the WWTongue Base to WWTongue 5 bones instead of only the jaw.
    Its edges stay half on the jaw, so it bends where it meets the mouth
    floor. Only skin weights changed: the vertices, their order and the UVs
    are the same, so werewolfteeth.tri (lip sync) still fits. Installed
    with the Riotguard body pack; Beast Form must win over Monster Lipsync
    and other mods that ship werewolfteeth.nif. The tongue's physics
    collision in the bodies now matches the visible tongue, so it pushes
    softbody where you see it. Vampire Lords have no tongue bones yet.
  * Growl plugins (OStim_Beast_Form_Merged.esp, its T.W.O patch and the
    Her Werewolf patches for Growl): the werewolf race (Skyrim.esm
    0CDD84) is rebuilt from Growl's own record, so Growl's values win:
    female voice, VNAM equip slots, BOD2 body slot, head/hair slots,
    turning speed 0.25, phonemes, attacks in Growl's order, and no
    CanPickupItems / CanDualWield. Beast Form keeps only the FaceGen head
    flag and head parts, JS Emissive Eyes' eye spell, the T.W.O sheath
    skin (WNAM) and Her Werewolf's female skeleton.
- New in 1.1.7:
  * Her Werewolf fixes: the female weight slider is off in the patch (Her
    Werewolf ships only femalebodywerewolf_1.nif), and Beast Form's own
    werewolf head is hidden on her (her head is part of her body).
  * Changing NPCs: clothes and armor come off before they change and go
    back on after, and the weapons, staves and spells they had in hand go
    back in hand; the werewolf body is put on as an item if it is missing.
  * Beast Blood: "Essential NPCs can catch it" (MCM, off by default);
    "Forget all" also removes the werewolf or vampire faction Beast Form
    added, so a forgotten NPC can catch it again.
  * SkyrimNet: a second memory says what catching it feels like (heat and
    something wild from a werewolf or werebear, a chill and a new thirst
    from a Vampire Lord), for a woman or a man.
- New in 1.1.6:
  * Rewritten in-game SkyrimNet (OStimNet) scene descriptions for every
    scene, more explicit and accurate; group scenes make clear the beasts
    only focus on the human partner. Bitch in Heat announces that the
    sounds and scent draw nearby beasts.
- New in 1.1.5:
  * Endless beast form (MCM > Settings, OFF by default; werewolves and
    werebears, vanilla or Growl): your beast form never runs out. To change
    back, hold the beast-form ability key (the shout key, your howl or roar)
    for 1.5 seconds; a tap still howls. Not during a scene or the Companions'
    rampage. Turning it off while transformed leaves about 2 game hours.
    Vampire Lords have no timer and change back with their own power. If you
    used the separate Endless Beast Form test mod, disable it.
  * Beast Blood (MCM > Beast Blood; needs PapyrusUtil). Its two main
    switches, "Partners can catch it" and "Beasts may answer" (Bitch in
    Heat), are OFF by default, so nothing happens until you turn one on:
    * Catching it: after a scene with a werewolf, werebear or Vampire Lord,
      each adult partner who is not a beast may catch lycanthropy or
      vampirism (a chance for each kind, default 10%). NPCs become a
      werewolf, werebear or vampire in the game's own factions, and SkyrimNet
      is told who gave it to them. Followers and your spouse are protected
      unless you turn that off; at most 10 NPCs (setting). "You can catch it"
      (off by default): the Beast Form power from a werewolf or werebear, or
      Sanguinare Vampiris (the game's own disease; three days, a Cure Disease
      potion stops it) from a Vampire Lord. Never children, creatures or
      anyone dead. Essential NPCs (most followers, spouses and quest NPCs)
      only with "Essential NPCs can catch it" on (off by default; at your own
      risk, a quest NPC who turns may break a quest). For a follower or your
      spouse, also turn off "Protect followers and spouse".
    * Call the Blood (power, no SkyrimNet needed; on by default): while
      anyone who caught it from you or your beasts is alive, you have this
      power. Aim at one of them and cast it: they change into their beast
      form, or back. With no one aimed at, the nearest one changes. When no
      one infected is left, the power goes away. Cast it in your normal form
      (in werewolf form the game only allows howls).
    * Changing at will (needs SkyrimNet; on by default): NPCs who caught it
      can change into their beast form (werewolf, werebear or Vampire Lord)
      and back. Ask them, or they do it on their own when it truly fits.
      They stay changed until they change back. SkyrimNet pack:
      coronerra.beastform_blood. NPCs that O'Deadly Beasts turned are taken
      over once O'Deadly Beasts is no longer installed.
    * Bitch in Heat: during a two-person scene in the wilds (outdoors, not in a
      city, town or settlement) between a male werewolf, werebear or Vampire
      Lord and a human, the sounds and the scent carry. With the MCM chance
      (default 15%), 1 to 3 friendly beasts (MCM, or random) come out of the
      wilds, walk up and join: the scene becomes one group scene (the 3, 4
      and 5 person scenes of the Billyy page). On Growl, werebears can answer
      too, mixed with werewolves. Works for your own scenes and NPC scenes
      near you (MCM). "Ask me first" (off by default): in your own scenes they
      wait for the start key. They are calm, never fight, and leave when the
      group scene ends.
    * If O'Deadly Beasts is installed, both step aside and it handles them.
- A log for bug reports: Data\SKSE\Plugins\OStimBeastForm.log.

=====================================================================
CREATURES: NOT IN THIS MOD
=====================================================================
OStim Beast Form is for bipedal beings only: werewolves, werebears and
Vampire Lords, people in beast form. It has no animals or other
creatures and never will. Sexual content with animals or creatures is
not allowed on Nexus Mods, a UK company, and UK law treats sexual
images of animals as extreme pornography, so creature content stays off
Nexus.

If you want creatures, see Chrystelle's OCreatures on LoversLab:
  Chrystelle: https://www.loverslab.com/profile/241955-chrystelle/
  OCreatures: https://www.loverslab.com/files/file/49059-ocreatures/
I suggest avoiding the "Reforged" repacks: some versions ship an SKSE
.dll plugin without its source code.

Why a closed-source .dll matters: a .dll runs inside the game with the
same access to your PC as you have, and without its source nobody can
check what it does. Malware has been hidden in game mods this way, for
example:
- Schedule I (2025): a popular Nexus mod was sold to a new owner, who
  uploaded a trojan (KitGuru):
  https://www.kitguru.net/gaming/matthew-wilson/malware-discovered-in-two-popular-schedule-1-mods/
- Minecraft (2023): "Fractureiser", a password and crypto stealer pushed
  into popular mods through hacked mod-author accounts (BleepingComputer):
  https://www.bleepingcomputer.com/news/security/new-fractureiser-malware-used-curseforge-minecraft-mods-to-infect-windows-linux/
  The community investigation, with how to check your PC:
  https://github.com/trigram-mrp/fractureiser
- Minecraft: infected mods drop a DLL info-stealer, "hook.dll"
  (Bitdefender Labs):
  https://www.bitdefender.com/en-us/blog/labs/infected-minecraft-mods-lead-to-multi-stage-multi-platform-infostealer-malware
- Disney (2024): a data breach traced to an employee's malicious game
  mod download (The Drive):
  https://www.thedrive.com/news/culture/hackers-exploited-a-pc-driving-sim-to-pull-off-massive-disney-data-breach
- NullBulge: the group behind it poisoned a BeamNG mod and a ComfyUI AI
  extension (SentinelOne Labs):
  https://www.sentinelone.com/labs/nullbulge-threat-actor-masquerades-as-hacktivist-group-rebelling-against-ai/
- The Sims 4 (2024): an info-stealer spread through hijacked mod pages
  (F-Secure):
  https://www.f-secure.com/en/articles/malicious-mods-the-sims-4-infostealer-threatens-gamers-security
- Cities: Skylines II: a popular mod updated with an unauthorised,
  malicious .dll (Neowin):
  https://www.neowin.net/news/paradox-warns-a-popular-cities-skylines-ii-mod-may-have-spread-malware/
- How Nexus Mods scans every upload (Nexus Mods help):
  https://help.nexusmods.com/article/128-anti-virus-false-positives
OStim Beast Form ships no .dll: only Papyrus scripts (their source is
included in Scripts\Source), plugins, meshes, textures and text files.

=====================================================================
STANDALONE, AND OTHER MODS
=====================================================================
Beast Form is standalone: no creature framework, no other creatures.
Its start poses (OBFWerewolfIdle..., OBFVampireLordIdleFM) are always
installed; the hubs and scenes behind them come from the Billyy page or
from any pack that links to those start poses.
Other mods can claim a duty through the documented ModEvents
(Extension_Guide.txt): the start key, the beast timer, the beast cum load,
the SkyrimNet state note, the size menu and the combat pause. MCM > Interop
shows who does what and lets you override each one (Auto / Always ours /
Never ours).

Werewolf and Vampire Lord OStim 0.3.3: the optional Billyy page uses the
same file names for its Billyy animations. If you also use that pack, put
Beast Form BELOW it in MO2 (Vortex: load after it): the Billyy animations
are then in Pandora once. Icons for every scene: OIcon Forge (see WHAT
YOU GET > Icons).

=====================================================================
LOAD ORDER (MO2 right pane, top to bottom)
=====================================================================
All Beast Form plugins are ESL-flagged. Put them after OStim.esp, OCum.esp
and (by setup) Growl, TWO (Werewolves.esp), JS Emissive Eyes and Monster
Facial Animation (MonsterLipSync1.esp). Enable only the plugins your setup
installed, in this order. Lines marked (RG) come from the Riotguard
Werebeasts page; (soft) only with Softbody = Yes.

Vanilla / FSMP:
  1. OStim_Beast_Form_TWO.esp
  2. BeastAnatomy_OCumUrethra.esp                           (RG)
  3. OStim_Beast_Form_Vanilla - Softbody Paths.esp          (RG, soft)

TWO 4.1, no Growl:
  1. OStim_Beast_Form_TWO.esp
  2. OStim_Beast_Form_TWO - BFA Heads.esp
  3. BeastAnatomy_OCumUrethra.esp                           (RG)
  4. OStim_Beast_Form_TWO - Softbody Paths.esp              (RG, soft)

Growl (the Nolvus default):
  1. OStim_Beast_Form_Merged.esp
  2. BeastAnatomy_OCumUrethra.esp                           (RG)
  3. OStim_Beast_Form_Merged - Softbody Paths.esp           (RG, soft)

Growl + TWO 4.1:
  1. OStim_Beast_Form_Merged.esp
  2. OStim_Beast_Form_Merged_TWO_Patch.esp
  3. OStim_Beast_Form_Merged_TWO_Patch - BFA Heads.esp
  4. BeastAnatomy_OCumUrethra.esp                           (RG)
  5. OStim_Beast_Form_Merged_TWO_Patch - Softbody Paths.esp (RG, soft)

Her Werewolf (any setup with the patch): load HerWerewolf.esp (and its
Growl patch) before the Beast Form plugins, and put
OStim Beast Form - Her Werewolf.esp LAST, after every plugin above.

ABC cocks (any setup with that option): put OStim Beast Form - ABC
Cocks.esp LAST too (after every plugin above, and after the Her Werewolf
patch if you use both).

Why the order matters:
- BeastAnatomy_OCumUrethra.esp must load AFTER the Beast Form core: both
  change OCum's urethra node, and the Riotguard one covers werewolves and
  werebears. LOOT cannot see this (neither needs the other), so check it.
- The softbody-paths plugin must load after the core (it changes the same
  werewolf body records).
- Werewolf and Vampire Lord OStim 0.3.3 users: its plugin can go anywhere;
  in the LEFT pane put OStim Beast Form below it (see STANDALONE above).

=====================================================================
REQUIREMENTS
=====================================================================
Everyone: OStim Standalone, OCum Ascended, SKSE, Address Library, SkyUI,
PapyrusUtil, powerofthree's Papyrus Extender, XPMSSE, FSMP, Pandora, and
animations: the optional Billyy page, or any werewolf / Vampire Lord
OStim scenes. Vampire Lords: Monster Facial
Animation (its meshes).
Vanilla core: the TWO 4.1 files listed in PUT_TWO_FILES_HERE.txt and
   its textures (see TWO TEXTURES; the TWO plugin itself is NOT needed).
TWO core: TWO 4.1 Core and Monster Facial Animation (MonsterLipSync1.esp).
Growl core: Growl, JS Emissive Eyes SE, Monster Facial Animation (its
   head meshes) and TWO 4.1's textures (see TWO TEXTURES). Growl + TWO: also TWO 4.1 Core with its Growl patch.
Optional: RaceMenu (NiOverride) for the size menu; SkyrimNet and OStimNet
   for the NPC side (Beast Aware, and infected NPCs changing when asked).
Animation skeletons: Beast Form ships its own werewolf and Vampire Lord
skeleton.hkx (meshes\actors\werewolfbeast\ and \vampirelord\character
assets\), the vanilla skeleton plus the cock, knot, balls and tongue bones
that the animations move. If another mod also ships these two files, let
Beast Form's win (install Beast Form below it); otherwise the cock stays
stiff. The mesh skeleton (skeleton.nif) still comes from the body set
(Riotguard / TWO) and, for Vampire Lords, from XPMSSE.
NOT needed: HDT Werewolves (keep it off, its plugin is also called
Werewolves.esp), ABC (unless you pick the ABC cocks option), Creature
Framework, HCOS, SOS, SexLab.

OCum users: installer page 3 installs the OCum script variant for Tull
Animated Creampie / Liquid Pack (https://dwemermods.com/mods/5304) and/or
GT Softbody, or nothing (OCum's own script).

OStrands users (optional; cum strands, drool and knot strings): Riotguards
made an OStrands build that knows Beast Form's werewolves, werebears and
Vampire Lords (they count as people, with knot strings, fur cling, bigger
mouths and Vampire Lord extras). It comes with his Anatomica:
https://www.nexusmods.com/skyrimspecialedition/mods/197555
It replaces only OStrands' 0_OStrands.dll and OStrands.ini, so install the
original OStrands 0.8.0 too (its meshes and textures). Make sure that
Anatomica's two files win: in MO2 put Anatomica BELOW every other mod that
ships 0_OStrands.dll (OStrands itself and OStrands add-ons) in the left
pane (Vortex: load after them). If an older OStrands build wins, the beast
form features are silently off.

=====================================================================
BODYSLIDE AND OBODY
=====================================================================
See Docs\OStim Beast Form\BodySlide_OBody.txt.

=====================================================================
TROUBLESHOOTING / LOG FILES
=====================================================================
The mod writes its own log, so you don't need Papyrus logging:
  Data\SKSE\Plugins\OStimBeastForm.log
  (MO2: overwrite\SKSE\Plugins\OStimBeastForm.log)
Every game load adds a header and a startup block: what was found, which
duties are ours, race and scene checks, the MCM settings. Then one line
per event: beast scenes, start-key attempts, timer pause and resume,
climax feeding, combat pause, size changes, body checks, loads.
MCM > OStim Beast Form > "Write log file" (ON by default). The file
starts over after 10 game loads; at most 2000 lines per game load.
Bug reports: attach OStimBeastForm.log. If the game crashed, copy it
BEFORE you load again.

Animations do not play? Run Pandora (or Nemesis) once and reload. The
game shows a one-time reminder after installing or updating.

=====================================================================
UPDATING
=====================================================================
From 1.1.7: install 1.1.8 over it. NO CLEAN SAVE NEEDED: same plugin
names and records; the Growl plugins' werewolf race record, the werewolf
meshes (werewolfteeth.nif, the tongue collision), scripts and text files.
From 1.1.6: install 1.1.8 over it. NO CLEAN SAVE NEEDED: same plugin
names and records; only the Her Werewolf patch, scripts and text changed.
From 1.1.5: install 1.1.8 over it. NO CLEAN SAVE NEEDED: no plugin
changed; only scripts and text files (scene descriptions, SkyrimNet
prompts) were updated.
From 1.1.4: install 1.1.8 over it. NO CLEAN SAVE NEEDED: same plugin
names, every existing record and FormID unchanged, two new records (the
Call the Blood power and its effect) added at free FormIDs, and the new
settings start at their defaults on the next load. The MCM rebuilds its
pages by itself; if the Beast Blood page is missing, close and reopen
the MCM once.
After any update: load your save, open the MCM, Settings page, section
Maintenance, and press "Reset Beast Form" (outside a scene). It puts back
anything left stuck and sets keys and events up again; your settings and
infected NPCs are kept. Press it again any time something is stuck.
To remove Beast Form: press "Prepare to uninstall" there first (it puts
back everything it changed, changes infected NPCs back and removes its
powers), then save, exit, remove the mod and run Pandora.
From 1.1.3: the same; 1.1.4's Beast Pairing power records come in too.
If you used the separate Endless Beast Form test mod, disable it: the
Endless beast form toggle replaces it.
From 1.1.2, 1.1.1 or 1.1.0: install 1.1.8 over it (same plugin names and
FormIDs; saves keep working; settings are kept). The Growl core plugin
has one change: the werebear aroused armor addon also lists the Werewolf
race (see CHANGELOG.txt).
From 1.0.5: install 1.1.8 over it (your 1.0.5 settings are kept and the
new options start at their defaults). Going back to 1.0.5 is not
supported: keep a 1.0.5 save.
From 1.0.4 or older: remove the old version first, then install 1.1.8.

Installing over an older version in MO2: install 1.1.8 and pick REPLACE
(not Merge) when MO2 asks, so files of options that are gone (1.1.4's
Beast couples and O'Deadly Beasts, ODeadlyBeasts.esp too) are removed.
Enable the same Beast Form plugin as before. With the Riotguard
Werebeasts page picked, untick any separate "Riotguard Werebeasts" or
"Riotguard_Werebeasts_Sealed_Interim_" mod and enable the Riotguard
plugins the installer put in (all ESL-flagged, after the Beast Form
plugins): BeastAnatomy_OCumUrethra.esp, plus the softbody-paths
plugin if you picked one.
Then run Pandora again.

=====================================================================
CREDITS
=====================================================================
That Guy (Coronerra): this mod, its scripts, scenes, icons and installer.
Billyy: the werewolf and Vampire Lord animations (start poses and the
optional Billyy page), used with permission. Find and support Billyy:
https://subscribestar.adult/billyy
BakaFactory makes more beast and werewolf animations (not included here).
Find and support BakaFactory: https://subscribestar.adult/bakafactory
Frosferes: TWO - Total Werewolf Overhaul. The werewolf bodies and BFA heads
here are TWO's, edited with his permission. TWO's textures are not
included: get TWO 4.1 on LoversLab:
https://www.loverslab.com/files/file/15605-two-total-werewolf-overhaul/
Riotguards: the Riotguard Werebeasts body pack included in this build
(the male werewolf body, converted from TWO's to have an anus; the
werebear bodies, the werebear anus work and the Anatomica
sliders fitted to the werebear; Anatomica and its OStrands build with
beast form support: https://www.nexusmods.com/skyrimspecialedition/mods/197555), included with his permission; the bug
report and the idea behind the 1.1.2 fix, and the report on how Growl
makes a werebear (1.1.3). The body pack's own credits and permission
notes are in Docs\Riotguard Werebeasts\Riotguard_Werebeasts_README.md.
That Guy (Coronerra): packaging of the body pack, the sealed werebear
meshes, the werebear body and head edits that make them BFA-compatible,
and the original werebear cock and balls textures.
The authors of Growl - Werebeasts of Skyrim, Monster Facial Animation,
OStim, OCum, SkyrimNet and OStimNet: the mods this one builds on.

```
