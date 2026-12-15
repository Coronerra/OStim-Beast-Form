# Werebear Anatomica update (Riotguard Werebeasts)

Changes to the six werebear BodySlide projects only. Drop-in replacements for the files with the same paths
under `CalienteTools\BodySlide`. Nothing else in the mod was changed. Not tested in game; checked with scripts.

Projects: Werebear Male - Base, Male - Base (With Head), Male - Aroused, Male - Aroused (Headless),
Female - SMP, Female - SMP (With Head).

## 1. Anus attached to the body (ShapeData .nif)
- The body's hole around the anus (`werebear_body`, a round hole ~1 unit across, ~1 unit deeper than the anus)
  did not meet the slit-shaped `3BA_AnusRim`, leaving a see-through gap.
- The hole's 13 edge vertices were split (8 segments per edge, 91 new vertices appended at the end of
  `werebear_body`; no existing index changed) and every edge vertex was placed on the rim's outer edge.
- Edge vertices take the rim's bone weights (anus bones), the next ring in a 50/50 blend, so the edge
  follows the anus bones in game.
- Rim edge to body edge after the change: median 0.007, max 0.09 units at rest (was ~1.2).
- No other shape in the nifs was changed.

## 2. Anatomica sliders added (.osp / .osd)
Taken from `Werewolf Male - Base` and fitted to the werebear:
- Opening: Anatomica Gape, Swell, Ring, Wink, Rosebud, Pucker, Lips, Donut, Pout, AnalLoose_v2,
  AnalPosition_v2. On `3BA_Anus`, `3BA_AnusRim` and `Collision Anus` these are the werewolf's deltas x2,
  the same way the existing AnusGaping was made (same vertex order). The body and fur round the opening follow
  the rim; the body edge copies the rim edge's movement exactly.
- AnusGaping (existing): body and fur lines added, so the body now follows the rim with it too.
- Bulges: all 76 `Anatomica Bulge ...` sliders (Seg, Head, Flare, Knot, Ridge, Bead, Big, Big Head, Hook,
  Tentacle, the Deep ones, Belly) on `werebear_body`, `body_fur`, `OBF_BellyHull`, `OBF_GroinHull`
  (and `OBF_Labia` on the female), mapped from the werewolf's skin onto the bear's larger belly
  (~90% of the werewolf's peak heights on average).
- Not added: AnusPuffy (already baked into the werebear anus) and Anatomica Canal (empty on the werewolf).
- Every existing slider and morph entry is kept unchanged (existing body morphs were extended to the new
  vertices).

Male projects: 89 sliders; female: 101. Build with "Build Morphs" ticked.

Credit: Riotguards (werebear and the male anus), Anatomica sliders from the werewolf project.
