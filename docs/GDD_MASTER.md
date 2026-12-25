# KARATE ARENA 3D — MASTER GAME DESIGN DOCUMENT (LOCKED v1.0)

**Status:** Pending User Approval (Specification Lock — no production changes until approved)  
**Tagline:** *Train. Fight. Master. Become a Karate Champion.*  
**Engine:** Godot Engine 4.8 (GDScript)  
**Platforms:** Windows 10/11 (PC) & Android (Standalone APK + Wireless PC Controller Mode)  
**Fixed Simulation Rate:** `60 Hz` (`physics_ticks_per_second = 60`, frame duration `dt = 16.667 ms`)  

> **Lock Rule:** All numerical constants, frame timings, proportions, bone names, and architecture contracts in this document are locked. Changes require explicit approval.

---

## 1. Game Concept & Visual Identity

- **Genre:** 3D anime-inspired Shotokan karate fighting game (1v1, 2v2, 4-player Free-For-All, 8-player knockout tournament).
- **Art Style:** Stylized 3D anime cel-assisted PBR — sharp silhouette readability, crisp facial features, dramatic warm-vs-cool dojo lighting, subtle rim highlights, and dynamic impact freeze-frames (*hitstop*).
- **Palette (Locked):**
  - Primary Dark: Deep Black `#0D0D12` · Charcoal `#1A1A21`
  - Primary Light: Karategi Off-White `#F2EFE8` · Crisp White `#FAF9F5`
  - Accents: Traditional Crimson `#D12424` · Championship Gold `#E6B83D` · Midnight Blue `#26478F`
- **Original IP Rule:** 100% original characters, arenas, names, logos, and assets. Zero copyrighted anime/game likenesses.

---

## 2. Companion Character Specification

Full head-to-toe anatomy, proportions, 68-bone skeleton hierarchy, IK/FK, joint limits, weight painting, karategi cloth spec, and 8-belt materials are locked in:
- [`docs/CHARACTER_ANATOMY_AND_RIG_SPEC.md`](CHARACTER_ANATOMY_AND_RIG_SPEC.md)

Baseline height: **175 cm** (`7.5` head units), Godot scale `1 unit = 1.0 meter`.

---

## 3. Shotokan Stance System (Locked)

All stances define exact foot placement (relative to hip center `+X` right, `-Z` forward), knee bend, weight split (Front/Rear %), hip orientation, and guard position:

| Stance | Foot Offset (cm) | Foot Angle | Knee Flex | Weight (F/R) | Hip/Torso Yaw | Use Case |
|---|---|---|---|---|---|---|
| **Heisoku-dachi** | L/R together (`±0, 0`) | `0° / 0°` | `0°` (straight) | `50 / 50` | `0°` (square) | Attention bow / Kata start |
| **Musubi-dachi** | Heels touch, toes out | `±45°` | `0°` (straight) | `50 / 50` | `0°` (square) | Formal bow (*Rei*) |
| **Heiko-dachi** | Shoulder width (`±18, 0`) | `0° / 0°` | `5°` (soft) | `50 / 50` | `0°` (square) | Neutral ready (*Yoi*) |
| **Zenkutsu-dachi** | Front `(+18, -58)`, Rear `(-18, +42)` | F `0°`, R `45°` | F `45°`, R `4°` | `60 / 40` | `0°–15°` (attack) | Forward drive / punches |
| **Kokutsu-dachi** | Front `(0, -48)`, Rear `(0, +38)` | F `0°`, R `90°` | F `18°`, R `52°` | `30 / 70` | `45°` (bladed) | Defensive / back stance |
| **Kiba-dachi** | Wide lateral (`±48, 0`) | `0° / 0°` | `58°` (deep) | `50 / 50` | `0°` (square) | Horse stance / side strikes |
| **Kosa-dachi** | Rear crossed behind front | F `0°`, R `35°` | F `48°`, R `55°` | `75 / 25` | `30°` | Cross-stance pivots / Kata |
| **Fudo-dachi** | Front `(+20, -46)`, Rear `(-20, +46)` | F `15°`, R `45°` | F `36°`, R `32°` | `50 / 50` | `20°` (bladed) | **Default combat *Kamae*** |

*Transition blend time:* `0.12 s`–`0.18 s` (7–11 frames) with foot-lock IK during ground contact to prevent sliding.

---

## 4. Shotokan Technique & Combat Specification (60 FPS Frame Data)

**Rule:** Damage and stamina are deterministic (zero random variance). Every technique is separated into: `Startup` → `Active` (hitbox ON) → `Recovery`.

### Punches & Hand Strikes
| Technique | Input | Range (m) | Startup | Active | Recovery | Dmg | Stamina | Chip (Block) | Knockback (m/s) | Cancel Window |
|---|---|---|---|---|---|---|---|---|---|---|
| **Kizami-zuki** (Jab) | `J` (neutral) | `1.15` | `6f` (100ms) | `4f` | `10f` | `8` | `6` | `1` | `1.4` | → Gyaku / Kick |
| **Oi-zuki** (Lunge Punch) | `W+J` | `1.55` | `10f` (167ms) | `5f` | `14f` | `14` | `11` | `2` | `2.8` | → Mawashi |
| **Gyaku-zuki** (Reverse Punch) | `J→J` | `1.35` | `8f` (133ms) | `5f` | `13f` | `16` | `12` | `2` | `3.2` | → Mae / Yoko |
| **Uraken-uchi** (Backfist) | `A/D+J` | `1.20` | `7f` (117ms) | `4f` | `12f` | `11` | `8` | `1` | `1.8` | → Gyaku |
| **Shuto-uchi** (Knife-hand) | `S+J` | `1.25` | `9f` (150ms) | `5f` | `14f` | `13` | `10` | `2` | `2.2` | → Kicks |

### Kicks
| Technique | Input | Range (m) | Startup | Active | Recovery | Dmg | Stamina | Chip (Block) | Knockback (m/s) | Hit Level |
|---|---|---|---|---|---|---|---|---|---|---|
| **Mae-geri** (Front Snap Kick) | `K` (neutral) | `1.60` | `10f` (167ms) | `5f` | `16f` | `17` | `14` | `2` | `4.2` | Mid |
| **Mawashi-geri** (Roundhouse) | `A/D+K` | `1.75` | `12f` (200ms) | `5f` | `18f` | `21` | `18` | `3` | `4.8` | High/Mid |
| **Yoko-geri** (Side Thrust Kick) | `W+K` | `1.85` | `13f` (217ms) | `6f` | `20f` | `23` | `20` | `3` | `5.8` | Mid (Push) |
| **Ushiro-geri** (Back Thrust Kick) | `S+K` | `1.80` | `14f` (233ms) | `6f` | `22f` | `25` | `22` | `4` | `6.4` | Mid (Knockdown) |

### Blocks (Active while holding `L` + direction)
| Technique | Input | Blocks Level | Stamina Drain/Hit | Blockstun | Damage Reduction |
|---|---|---|---|---|---|
| **Age-uke** (Rising Block) | `W+L` | High | `6` | `8f` | `90%` (10% chip) |
| **Soto-uke** (Outside Block) | `A+L` | Mid | `5` | `7f` | `88%` |
| **Uchi-uke** (Inside Block) | `D+L` / `L` | Mid | `5` | `7f` | `88%` |
| **Gedan-barai** (Low Sweep Block) | `S+L` | Low | `5` | `7f` | `88%` |

### Special Technique
- **Input:** `U` (requires `≥ 35` Stamina + `100%` Spirit/Kiai bar OR training free-use)
- **Effect:** Cinematic *Zenkutsu* rushing **Gyaku-zuki** / **Mawashi** finisher (`32` damage, `45` stamina cost, `8f` hitstop, camera zoom punch, heavy knockdown).
- **Anti-spam rule:** Universal `10f` minimum cooldown between repeated identical attacks + stamina depletion slows recovery by `1.6x` when exhausted (`stamina < 10`).

---

## 5. Combat Physics & Core Constants (Locked)

| Constant | Value | Notes |
|---|---|---|
| Gravity | `18.5 m/s²` | Crisp fighting-game jump arc |
| Max Health | `100 HP` | Identical across PC & Android |
| Max Stamina | `100 ST` | Regenerates `18 ST/s` idle, `8 ST/s` walking, `0 ST/s` while attacking |
| Walk Speed | `4.2 m/s` forward, `3.4 m/s` back/strafe | Responsive footwork |
| Run Speed | `6.4 m/s` | Sustained forward dash |
| Acceleration / Decel | `28 m/s²` / `34 m/s²` | Tight ground control |
| Turn Speed | `12 rad/s` | Auto-faces opponent in 1v1 |
| Jump Velocity | `6.8 m/s` | Apex `~1.25 m`, airtime `~0.73 s` |
| Dodge Step | `10.5 m/s` for `0.24 s` | `12 ST` cost, `8f` invulnerability frames (`i-frames`) |
| Hitstop | Light `3f` · Heavy `5f` · Special `8f` | Freezes attacker/defender briefly on impact |
| Match Round Timer | `99 s` (Best of 3 rounds for 1v1) | Configurable in Training / Custom rooms |
| Hurtbox Capsules | Head `r=0.15`, Torso `r=0.22`, Legs `r=0.14` | Completely decoupled from visual mesh |

---

## 6. Complete Animation List (Shared `AnimationLibrary`)

Locomotion: `idle`, `stance_fudo`, `stance_zenkutsu`, `stance_kokutsu`, `stance_kiba`, `stance_heiko`, `stance_heisoku`, `stance_musubi`, `stance_kosa`, `walk_fwd`, `walk_back`, `strafe_left`, `strafe_right`, `run_fwd`, `turn_left_90`, `turn_right_90`, `jump_start`, `jump_apex`, `jump_land`, `dodge_left`, `dodge_right`, `dodge_back`.  
Combat: All 5 punches/strikes, 4 kicks, 4 blocks, 1 special (`kiai_special`), `counter_flash`.  
Reactions & Outcomes: `hit_high`, `hit_mid`, `hit_low`, `block_hit`, `knockback_slide`, `knockdown_fall`, `getup_roll`, `victory_bow`, `defeat_kneel`, `rei_bow`.

Blending: Godot `AnimationTree` (`StateMachine` + `BlendSpace2D` for locomotion + `OneShot` upper-body/full-body attack nodes).

---

## 7. Camera & Arena System

- **1v1 Camera:** Dynamic side-3D fighting camera (`FOV 42°`, distance `4.8 m – 8.6 m` scaling with fighter separation, height `1.65 m – 2.20 m`, midpoint tracking).
- **2v2 / 4P Free-For-All Camera:** Smooth bounding-box zoom (`FOV 46°`, distance `6.5 m – 12.5 m`) keeping **all active fighters** inside frame with minimum `12%` viewport margin.
- **Arena Bounds:** Playable tatami/ring area `13.6 m × 13.6 m` (half-extent `6.8 m`). Invisible perimeter wall colliders keep fighters inside; camera clamps inside room walls to prevent clipping.
- **Planned Arenas (6):**
  1. Traditional Japanese Dojo *(Built in Phase 1)*
  2. Mountain Training Ground
  3. Japanese Temple
  4. International Karate Championship Arena
  5. Night Training Ground
  6. Grand Tournament Stadium

---

## 8. Game Modes & Kata Academy

1. **Story Mode:** Original protagonist Kenji Kuroda, chapters, rivals, dojo challenges, boss fights, unlocks, persistent save/continue.
2. **Quick Fight:** Fighter, opponent, arena, difficulty, Best-of-3 match, results screen.
3. **Training Mode:** Infinite health/stamina toggle, sparring dummy (Idle / Block / Counter), move frame/damage readout, combo tracker.
4. **Single Player vs AI:** 6 AI behavior profiles — *Beginner, Intermediate, Advanced, Defensive, Aggressive, Counterattack*. All AI use the exact same physics, stamina, cooldowns, and frame data as humans.
5. **Local Multiplayer:** 2–4 active players on 1 shared PC screen (1v1, 2v2, Free-For-All). Keyboard + Gamepad + Mobile Wi-Fi/BLE controllers.
6. **Online Multiplayer:** Public matchmaking, private room codes, server-authoritative Node.js/WebSocket validation, cross-platform PC vs Android.
7. **Tournament Mode:** 8-player bracket (Quarter-finals → Semi-finals → Finals), round-by-round 1v1 execution.
8. **Kata Academy:** Authentic researched Shotokan sequences — *Heian Shodan, Heian Nidan, Heian Sandan, Heian Yondan, Heian Godan, Tekki Shodan, Bassai Dai*. Must follow verified *emusen* (floor pattern) step sequences and authentic stances; **never** substituted with random fighting moves.

---

## 9. UI/UX Screen Flow (14 Screens)

Splash → Main Menu (12 required buttons) → Profile / Character Selection / Character Customization / Game Mode Select / Arena Select / Matchmaking / Tournament Brackets / Training HUD / Settings / Pause Menu / Results Screen / Leaderboards.  
**Android Dual Mode Entry:** App launches with clear access to **PLAY GAME (Standalone)** and **PC CONTROLLER (QR/Room Code Wireless Pad)**.

---

## 10. Audio Specification

- Buses: `Master` → `Music` (taiko/koto themes, victory/defeat stingers), `SFX` (punch/kick whoosh, flesh/gi impact, block thud, tatami footstep), `Voice` (*kiai* shouts, hit grunts, announcer).
- Hit audio scales with attack tier (light / heavy / blocked / special).

---

## 11. Multiplayer & Security Architecture

- **Unified Input Struct (`FighterInputState`):** `{ seq_id, move_x, move_y, punch, kick, block, jump, dodge, special, timestamp }`. Identical contract for Keyboard, Gamepad, Touch, Wi-Fi WebSocket, and optional BLE.
- **QR Pairing Payload (Ephemeral Only):** `{ host, port, session_id, token, proto }`. Zero permanent credentials. Manual room-code fallback always available.
- **Controller Isolation:** Strict 1:1 binding `session_id → player_id (1..4)`. Impossible for P1 controller to steer P2.
- **Online Authority:** Node.js + Express + PostgreSQL + WebSocket + JWT. Server validates inputs, hit checks, damage, and match results; client-reported outcomes are rejected.
- **BLE Transport (Phase 8):** Optional adapter behind the same interface; never marked operational until tested on physical Windows + Android BLE hardware.

---

## 12. Graphics Presets & Performance Targets

| Preset | Target Hardware | 3D Scale | Shadows | Particles | Target FPS |
|---|---|---|---|---|---|
| **Low** | Entry-level Android | `0.75×` | Off / Blob | Minimal (16) | `30 FPS` |
| **Medium** | Mid-range Android / iGPU PC | `0.90×`–`1.0×` | Medium (1024) | Moderate (40) | `60 FPS` |
| **High** | Gaming PC / Flagship Android | `1.0×` | High (2048) | Full (80+) | `60+ FPS` |

---

## 13. Acceptance Criteria (Non-Negotiable)

- [ ] Standalone Windows PC playable (keyboard + gamepad + save).
- [ ] Standalone Android APK playable offline without PC (touch + haptics + save).
- [ ] 1, 2, and 4 Android phones connect simultaneously via QR code over Wi-Fi with zero input crossover.
- [ ] 1v1, 2v2, Free-For-All, and 8-player Tournament brackets complete without errors.
- [ ] Online PC vs Android match validated server-side.
- [ ] Optional BLE verified on real hardware before claiming support.
- [ ] Kata Academy sequences verified against authentic Shotokan *emusen* patterns.

---

## 14. Missing Decisions & Proposed Defaults (For Approval)

1. **In-Game Currency / Unlocks:** *Default:* Pure XP + Belt Exam + Story progression (no real-money microtransactions).
2. **Tournament Match Length:** *Default:* 1 round of `99 s` for Quarters/Semis, Best-of-3 for Finals.
3. **Cross-Platform Input Fairness:** *Default:* Exact same frame data, buffering (`6f` input buffer), and movement caps across PC keyboard, gamepad, and Android touch.
4. **Online Tick Rate:** *Default:* `60 Hz` local physics; `30 Hz` WebSocket state snapshots with client-side interpolation + input prediction.
5. **Visual Asset Pipeline:** *Default:* Proceed with upgraded procedural Godot rigs during Combat/AI Phases 2–3, then swap cleanly into Blender `.glb` rigged meshes sharing the exact 68-bone spec in [`CHARACTER_ANATOMY_AND_RIG_SPEC.md`](CHARACTER_ANATOMY_AND_RIG_SPEC.md).
