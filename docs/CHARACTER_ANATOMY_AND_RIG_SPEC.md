# KARATE ARENA 3D — CHARACTER ANATOMY, RIGGING & KARATEGI SPECIFICATION (LOCKED v1.0)

**Status:** Pending User Approval  
**Standard:** Shared humanoid rig across all playable fighters & NPC rivals (`1.0 Godot unit = 1.0 m`, `-Z = forward`, `+Y = up`, `+X = character's right`)

---

## 1. Body Proportion Standard (`7.5` Head Units — Athletic Anime)

Baseline male fighter (**Kenji Kuroda**): **175.0 cm** total height (`1 head unit H = 23.3 cm`).

| Landmark | Height from Floor | Fraction of Height | Head Units |
|---|---|---|---|
| Top of skull (excl. hair spikes) | `175.0 cm` | `100.0%` | `7.50 H` |
| Eyes / Brow line | `163.5 cm` | `93.4%` | `7.00 H` |
| Chin / Jaw tip | `151.7 cm` | `86.7%` | `6.50 H` |
| Shoulder joint (*Acromion*) | `144.0 cm` | `82.3%` | `6.17 H` |
| Chest / Nipple line | `129.0 cm` | `73.7%` | `5.53 H` |
| Elbow joint (*resting*) | `110.5 cm` | `63.1%` | `4.74 H` |
| Navel / Obi belt center | `103.5 cm` | `59.1%` | `4.44 H` |
| Hip joint / Pelvis pivot | `91.0 cm` | `52.0%` | `3.90 H` |
| Wrist (*resting*) | `84.5 cm` | `48.3%` | `3.62 H` |
| Fingertips (*resting*) | `65.5 cm` | `37.4%` | `2.81 H` |
| Knee joint | `48.0 cm` | `27.4%` | `2.06 H` |
| Ankle joint | `7.5 cm` | `4.3%` | `0.32 H` |
| Sole of bare foot | `0.0 cm` | `0.0%` | `0.00 H` |

### Width & Depth Proportions (Baseline `175 cm`)
- **Head:** Width `16.2 cm`, Depth `19.5 cm` (clean tapered anime jaw, slight chin angle).
- **Neck:** Diameter `11.2 cm`, Height `8.5 cm`, subtle trapezius flare into shoulders.
- **Shoulders (bi-acromial):** `46.0 cm` (athletic V-taper).
- **Chest:** Width `38.0 cm`, Depth `24.5 cm`.
- **Waist (under obi):** Width `29.5 cm`, Depth `21.0 cm`.
- **Hips / Pelvis:** Width `34.0 cm`, Depth `23.5 cm`.
- **Arms:** Upper arm `31.0 cm`, Forearm `26.5 cm`, Hand `19.0 cm` (palm `10.2 cm` + middle finger `8.8 cm`).
- **Legs:** Thigh `43.0 cm`, Shin/calf `40.5 cm`, Foot length `26.0 cm`, Foot width `10.2 cm`.

### Weight & Height Categories (All use the SAME 68-bone rig!)
| Category | Height Range | Weight Class | Scale Factor | Example Fighter |
|---|---|---|---|---|
| **Lightweight** | `162–170 cm` | `55–66 kg` | `0.94×`–`0.97×` | Hana Sato (`166 cm`, Agile/Precision) |
| **Middleweight** | `171–180 cm` | `67–78 kg` | `0.98×`–`1.03×` | Kenji Kuroda (`175 cm`, Balanced), Ren Takahashi (`178 cm`, Speed) |
| **Heavyweight** | `181–190 cm` | `79–95 kg` | `1.04×`–`1.09×` | Future Story Boss / Rival |

---

## 2. Detailed Head-to-Toe Anatomy Spec

- **Head & Face:**
  - Cranium + subtly tapered anime jaw/chin (no boxy cube or plain sphere).
  - Layered eyes: concave/curved sclera, iris (`42%` width), pupil, specular eye-shine dot, dark upper lash line, articulated brow ridge.
  - Sculpted nose bridge (`1.8 cm` projection), clean neutral mouth seam with jaw/blink expression blend shapes (`neutral`, `kiai_shout`, `focus_frown`, `hit_wince`, `ko_closed`).
  - Ears aligned between brow line and nose base (`5.8 cm` height).
- **Upper Body:**
  - Neck → trapezius slope → visible clavicle ridge (through gi V-neck) → defined pectoral volume → tapering ribcage/abdomen → slight spinal S-curve (`~6°` forward athletic tilt).
- **Arms & Hands (5 Articulated Fingers + Correct Fist):**
  - Distinct deltoid, bicep/tricep, elbow hinge, forearm taper, wrist.
  - Palm + **Thumb (2 phalanges + metacarpal)** + **Index, Middle, Ring, Pinky (3 phalanges each)**.
  - **Closed Shotokan Fist (*Seiken*) pose:** Fingers curl `90°/90°/80°` tightly into palm; thumb wraps **across** the middle phalanges of Index & Middle (never inside!). Punch impact aligns straight along **forearm → wrist → Index & Middle knuckles**.
- **Lower Body & Feet:**
  - Rounded glutes/hip sockets for high kicks, toned quads/hamstrings, distinct knee joint, gastrocnemius calf curve, defined ankle malleoli.
  - Bare foot with heel, arch, ball of foot (*koshi* — striking surface for `Mae-geri`), and **5 toes** (Big toe articulated separately for pivoting/kick snap; toes 2–5 grouped or individually rigged for LOD0).

---

## 3. Complete 68-Bone Humanoid Skeleton Hierarchy

Compatible with Blender Rigify/custom export → Godot `Skeleton3D` + shared `AnimationLibrary`.

```text
root (0, 0, 0)                         [1]
└── hips (pelvis pivot, y=0.91m)       [2]
    ├── spine_01 (lower back)          [3]
    │   └── spine_02 (mid torso)       [4]
    │       └── chest (upper ribcage)  [5]
    │           ├── neck               [6]
    │           │   └── head           [7]
    │           │       ├── jaw        [8]
    │           │       ├── eye_L      [9]
    │           │       ├── eye_R      [10]
    │           │       ├── band_tail_L [11] (dynamic secondary)
    │           │       └── band_tail_R [12] (dynamic secondary)
    │           ├── clavicle_L         [13]
    │           │   └── upper_arm_L    [14]
    │           │       └── forearm_L  [15]
    │           │           └── hand_L [16]
    │           │               ├── thumb_01_L → thumb_02_L         [17-18]
    │           │               ├── index_01_L → 02 → 03_L          [19-21]
    │           │               ├── middle_01_L → 02 → 03_L         [22-24]
    │           │               ├── ring_01_L → 02 → 03_L           [25-27]
    │           │               └── pinky_01_L → 02 → 03_L          [28-30]
    │           └── clavicle_R         [31]
    │               └── upper_arm_R    [32]
    │                   └── forearm_R  [33]
    │                       └── hand_R [34]
    │                           ├── thumb_01_R → thumb_02_R         [35-36]
    │                           ├── index_01_R → 02 → 03_R          [37-39]
    │                           ├── middle_01_R → 02 → 03_R         [40-42]
    │                           ├── ring_01_R → 02 → 03_R           [43-45]
    │                           └── pinky_01_R → 02 → 03_R          [46-48]
    ├── thigh_L                        [49]
    │   └── calf_L                     [50]
    │       └── foot_L                 [51]
    │           └── toe_L              [52]
    ├── thigh_R                        [53]
    │   └── calf_R                     [54]
    │       └── foot_R                 [55]
    │           └── toe_R              [56]
    ├── gi_skirt_FL                    [57] (cloth secondary)
    ├── gi_skirt_FR                    [58] (cloth secondary)
    ├── gi_skirt_BL                    [59] (cloth secondary)
    ├── gi_skirt_BR                    [60] (cloth secondary)
    ├── obi_tail_L_01 → 02             [61-62] (belt sway physics)
    ├── obi_tail_R_01 → 02             [63-64] (belt sway physics)
    ├── ik_foot_L / ik_foot_R          [65-66] (floor-lock IK targets)
    └── ik_hand_L / ik_hand_R          [67-68] (guard/target IK)
```

---

## 4. Rigging, IK/FK, Joint Limits & Weight Painting

- **IK/FK:**
  - Legs default to **IK during grounded stances/kata** (zero foot sliding) and blend cleanly to **FK during kicks/jumps**.
  - Arms support **FK for crisp snapping strikes** + **IK for guard/block alignment**.
- **Anatomical Rotation Limits (Prevent Broken Limbs):**
  - `elbow_L/R`: Hinge `0°` (straight) to `148°` (flexion). Zero hyperextension!
  - `knee_L/R`: Hinge `0°` (straight) to `145°` (flexion). Zero backward bending!
  - `wrist_L/R`: `±65°` pitch, `±30°` yaw.
  - `neck/head`: `±45°` pitch, `±65°` yaw, `±30°` roll.
  - `hips/thigh`: Flex `-125°` (high kick), Extend `+35°`, Abduct `±95°` (Yoko-geri/Mawashi-geri).
  - `spine_01/02/chest`: Combined max twist `±55°`, bend `-35° / +45°`.
- **Weight Painting:** Max `4` bone influences per vertex, normalized to `1.0`. Preserve volume at shoulders, elbows, knees, and hips using corrective smooth falloffs.
- **Collision/Clipping Prevention:** Gi skirt bones (`gi_skirt_*`) follow thigh angle weighted at `55%` so legs never poke through the jacket on kicks.

---

## 5. Karategi & 8-Belt Material Specification

- **Karategi Mesh (Separate from Body Skin):**
  - Heavyweight cotton jacket (crossed left-over-right lapel — *always* traditional right-hand way!), ¾ sleeves, stiff collar seam, reinforced hem, flared skirt below obi, wide-cut gi trousers with ankle cuffs.
  - Fabric shader: Subtle woven canvas normal map, matte roughness `0.78–0.88`, warm crease AO, optional faint crimson/gold/blue dojo trim accent.
- **Separate Obi Belt Mesh:**
  - Wraps twice around waist (`4.5 cm` height), crisp front square knot, two swaying hanging tails (`28–32 cm`) driven by spring/damped secondary bones (`obi_tail_*`).
- **Locked In-Game Belt Colors (Fictional Progression Only):**

| Rank | Belt Color | Hex | Roughness |
|---|---|---|---|
| 1 | White Belt | `#F2F0EB` | `0.78` |
| 2 | Yellow Belt | `#E8C53A` | `0.72` |
| 3 | Orange Belt | `#DE7A22` | `0.72` |
| 4 | Green Belt | `#2E7D47` | `0.72` |
| 5 | Blue Belt | `#2152A8` | `0.70` |
| 6 | Purple Belt | `#6B3FA0` | `0.70` |
| 7 | Brown Belt | `#5C3820` | `0.68` |
| 8 | Black Belt | `#141418` | `0.62` |

---

## 6. Target Polygon Budgets (Blender `.glb` Export)

| Asset | LOD0 (PC High) | LOD1 (Android Med/Low) | Textures |
|---|---|---|---|
| Playable Fighter (body + face + hair + gi + belt) | `12k–15k` tris | `5k–7.5k` tris | `1024–2048` atlas (PC), `512–1024` (Android) |
| Arena Environment | `18k–35k` tris | `8k–15k` tris | Shared trim sheets + baked AO |
