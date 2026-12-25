# KARATE ARENA 3D — Asset Requirements

All assets must be **original** or **properly licensed** (CC0 / MIT / custom created). No copyrighted anime or game characters.

## Phase 1 Assets (Built Procedurally in Godot 4)
To guarantee Phase 1 is immediately runnable and playable without external asset blockers:
- **Protagonist Fighter ("Kenji Kuroda" — Original):** Articulated procedural 3D humanoid rig with Shotokan karategi jacket, gi pants, customizable belt with knot & tails, headband, stylized anime hair silhouette, eyes, and bare feet.
- **Traditional Japanese Dojo Arena:** Tatami floor mat grid with dark borders, polished perimeter hardwood, rear *kamiza* alcove with calligraphic scroll frame, wood pillars, warm glowing *shoji* paper walls, hanging paper lanterns, training wooden rack (makiwara/bo staff silhouette), and perimeter collision boundaries.

## Target Production Assets (GLB/GLTF via Blender)
- **Characters (8 original fighters planned):**
  - Target polygon budget: 8k–15k triangles (PC), 4k–8k triangles (Android LOD1).
  - Standard humanoid skeleton (`Skeleton3D`) compatible with shared `AnimationLibrary`.
  - PBR / anime cel-shaded materials (karategi fabric normal, belt color mask, skin subsurface tint).
- **Animations (shared library):**
  - Locomotion: `idle`, `stance_ready`, `walk_fwd`, `walk_back`, `strafe_left`, `strafe_right`, `run`, `jump_start`, `jump_air`, `jump_land`, `dodge_roll` / `dodge_step`.
  - Punches: `oi_zuki`, `gyaku_zuki`, `kizami_zuki`, `uraken`, `shuto_uchi`.
  - Kicks: `mae_geri`, `mawashi_geri`, `yoko_geri`, `ushiro_geri`.
  - Blocks: `gedan_barai`, `age_uke`, `soto_uke`, `uchi_uke`.
  - Reactions: `hit_high`, `hit_mid`, `hit_low`, `block_impact`, `knockdown`, `getup`, `victory`, `defeat`.
  - Kata Sequences (Phase 10): Heian Shodan/Nidan/Sandan/Yondan/Godan, Tekki Shodan, Bassai Dai.
- **Arenas (6 planned):**
  1. Traditional Japanese Dojo *(Phase 1)*
  2. Mountain Training Ground
  3. Japanese Temple
  4. International Karate Championship Arena
  5. Night Training Ground
  6. Grand Tournament Stadium
- **Audio:**
  - Punch/kick whoosh & impact SFX, block thud, tatami footsteps, *kiai* voice reactions, dojo ambience, taiko/koto menu music, victory/defeat stingers.
