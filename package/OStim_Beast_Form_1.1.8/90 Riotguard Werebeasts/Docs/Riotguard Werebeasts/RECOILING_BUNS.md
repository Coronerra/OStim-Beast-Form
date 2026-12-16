# Recoiling Buns compatibility (werebear bodies)

Read from Recoiling Buns' published source. Nothing of Recoiling Buns is shipped here.

## What the plugin needs from a body mesh
A shape is rippled when all of these hold (main.cpp `BuildShape`):
1. It is a skinned `BSTriShape` with skin instance, skin data and skin partition, not hidden, and its name does not contain `[Ovl` / `[SOvl`.
2. At least 300 vertices (`kMinShapeVertices`).
3. Its skin bone list contains **`NPC L Butt`**, **`NPC R Butt`** and **`NPC Pelvis [Pelv]`**. Any weight is enough; the plugin only looks at the bone list and the bones' skin-space origins.
4. The two butt bones are at least 1.0 apart, and the butt is not in front of the pelvis (`mid.y <= pelvis.y`, skin space).
5. At least 40 vertices fall inside the butt area (radius = `RegionScale` x butt-bone distance) and a few of them face backward (`n.y < -0.45`, away from the midline). The plugin reads positions and triangles from the shape, not weights.

## What the werebear bodies do
| Requirement | Werebear implementation |
|---|---|
| Butt bones in skin | `werebear_body` and `body_fur` are weighted to `NPC L Butt` / `NPC R Butt` (up to 0.9 share, smooth falloff 3 to 17 units around the bone origins (-7, -11.89, 76.33) and (7, -11.89, 76.33), skeleton rest pose). Weights are taken from the existing pelvis/thigh weights, so the sum stays 1. |
| Pelvis in skin | already present on both shapes |
| Skin transforms | every bone's skin-to-bone matrix is the exact inverse of the TWO 4.1 skeleton world transform (error below 0.01), so the plugin reads true bone origins |
| Vertex count | `werebear_body` 11,130 to 11,172, `body_fur` 5,142 (one-level split of the original 3,096 / 1,599) |
| Butt vertices | thousands of rear-facing vertices around the cheeks; the split made the surface dense enough for a smooth wave |
| Not hidden | both shapes keep their shaders and visible flags |
| SMP | `NPC L Butt` / `NPC R Butt` are dynamic bones in every `OBF_Werebear*.xml` (mass 5, constraint to `NPC L/R PreButt`), copied from our `OBF_TWOSoftbodyFemale.xml`. The ripple runs on top of the SMP jiggle. |

The fur shell is weighted to the butt bones too, so it follows the body and also ripples (the plugin treats every qualifying skinned shape separately).

## Things to know
- **Female actors only.** `Refresh()` skips any actor that is not female (`IsFemale`, main.cpp ~2125). The male and aroused-male bodies carry the same butt bones and SMP, and will jiggle through SMP, but Recoiling Buns will not ripple them unless the plugin changes.
- **Shared meshes.** `MarkShared()` turns the ripple off for a shape whose skin partition another scanned woman also draws from (no per-actor body morphs). Several female werebears loaded at once may share the one `werebear_female.nif`, so only expect ripples when this does not apply. Not testable here.
- **Optional regions** (default off or silently skipped when bones are missing): thighs need `NPC L/R RearThigh`, belly needs `NPC Belly`, breasts look for `L Breast03`, `L Breast02`, `L Breast01`, `NPC L Breast01`, `NPC L Breast`. These bodies are not skinned to any of them (the breast chain is `L Breast0x P1`), so those regions stay off. Decision for Russ: add an `NPC L/R Breast01` or `NPC Belly` influence if he wants them.
- **Shading bands** need a colour layer; on tangent-space shapes the plugin falls back to tilted normals. This is harmless for these meshes.
- Not tested in game.
