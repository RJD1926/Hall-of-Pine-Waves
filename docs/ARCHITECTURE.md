# KARATE ARENA 3D — Technical Architecture

**Tagline:** *Train. Fight. Master. Become a Karate Champion.*  
**Engine:** Godot Engine 4.x (GDScript)  
**Target Platforms:** Windows 10/11 (PC) & Android (Standalone APK + Wireless PC Controller mode)

---

## 1. High-Level Architecture

A **single primary Godot 4 codebase** compiles to both Windows and Android. Platform-specific behavior is isolated inside `PlatformManager` and feature tags (`OS.has_feature("windows")`, `OS.has_feature("android")`).

```text
+-------------------------------------------------------------------+
|                        KARATE ARENA 3D                            |
|                    (Godot 4.x / GDScript)                         |
+-------------------------------------------------------------------+
|  Presentation Layer:                                              |
|  - 3D Main Menu (animated dojo + fighter stance)                  |
|  - Arenas (Traditional Dojo, Temple, Mountain, Stadium, etc.)     |
|  - HUD / UI Theme (Deep Black, Charcoal, White, Red, Gold)        |
|  - Android Touch Controls / Controller Mode UI                    |
+-------------------------------------------------------------------+
|  Gameplay Layer:                                                  |
|  - CharacterBody3D Fighter Controller (movement, jump, dodge)     |
|  - Shotokan Combat System (Phase 2: punches, kicks, blocks)       |
|  - AI Opponent FSM (Phase 3: Easy / Normal / Hard / Expert)       |
|  - Game Modes (Quick Fight, Training, Story, Tournament, Kata)    |
|  - Belt Progression (White -> Black fictional in-game ranks)      |
+-------------------------------------------------------------------+
|  Core Services (Autoload Singletons):                             |
|  - GameState        : Active mode, fighters, arena, match state   |
|  - SceneManager     : Async scene loading & fade transitions      |
|  - SaveManager      : Local JSON save/load (profile, progression) |
|  - SettingsManager  : Graphics, audio, controls, platform presets |
|  - AudioManager     : Pooled SFX & BGM bus routing                |
|  - PlatformManager  : PC vs Android detection, graphics defaults  |
+-------------------------------------------------------------------+
|  Input & Connectivity Abstraction (Phases 6-9):                   |
|  - Unified FighterInputState struct (move, actions, seq_id)       |
|  - Sources: Keyboard/Mouse | Gamepad | Touch | Wi-Fi WS | BLE     |
|  - Slot isolation: Each device binds strictly to 1 player_id      |
|  - QR Pairing: host_ip, port, session_id, ephemeral_token         |
+-------------------------------------------------------------------+
|  Online Backend (Phase 9):                                        |
|  - Node.js + Express.js + PostgreSQL + WebSocket server           |
|  - JWT auth, matchmaking, private rooms, server-authoritative     |
|    match validation, rankings, match history                      |
+-------------------------------------------------------------------+
```

## 2. Rendering Strategy (PC + Android Parity)

- **Renderer:** `gl_compatibility` (default safe baseline for broad Windows GPU + Android OpenGL ES 3.0 compatibility). Can be upgraded to `mobile` (Vulkan) or `forward_plus` on capable hardware in later optimization phases.
- **Scalable Presets (`SettingsManager`):**
  - **Low:** Entry-level Android (0.75x scale, minimal shadows, reduced particles, 30 FPS cap).
  - **Medium:** Mid-range Android / integrated PC GPU (1.0x scale, standard shadows, 60 FPS target).
  - **High:** Gaming PC / flagship Android (1.0x scale, crisp directional shadows, full lighting/particles, 60+ FPS).

## 3. Dual-Mode Android Architecture

The Android APK ships two independent entry flows:
1. **PLAY GAME (Standalone):** Full offline/online game — Story, Quick Fight vs AI, Training, Kata Academy, Tournament, Online Multiplayer. No PC required.
2. **PC CONTROLLER:** Lightweight wireless gamepad UI that scans a PC host QR code (or accepts a manual room code), sends normalized `FighterInputState` packets over WebSocket (Wi-Fi default) or optional BLE, and displays player slot, character name, connection quality, and battery status.

## 4. Network & Security Model

- **Local Multiplayer (Phases 6–7):** PC acts as WebSocket host (LAN/hotspot). Each mobile phone receives a unique `session_id` and `player_id` (1–4). Input channel validation strictly prevents cross-player control.
- **QR Pairing:** Contains only `{ host, port, session_id, token, proto }`. Tokens are short-lived and invalidated after expiry/disconnect. Zero permanent credentials in QR payloads.
- **Online Multiplayer (Phase 9):** Server-authoritative simulation/validation on Node.js WebSocket server. Client-reported damage, scores, or match outcomes are never trusted.
- **Bluetooth (Phase 8):** Optional transport implementing the same `InputSource` interface as Wi-Fi WebSocket. Clearly flagged as hardware-dependent and never marked operational without physical Windows + Android BLE testing.

## 5. Folder Structure

```text
d:\game\
├── project.godot
├── scenes/
│   ├── ui/                  # Main menu, HUD, mode screens, settings, profile
│   ├── arenas/              # 3D fighting arenas (Traditional Dojo first)
│   ├── characters/          # Fighter rigs & visual scenes
│   ├── modes/               # Quick Fight, Training, Story, Tournament, Kata
│   ├── multiplayer/         # Lobby, QR pairing host/client screens
│   └── controller/          # Mobile-as-PC-controller UI
├── scripts/
│   ├── core/                # Autoloads: GameState, SceneManager, SaveManager, etc.
│   ├── player/              # Fighter controller, visual rig, input adapter
│   ├── ai/                  # AI state machine & difficulty profiles (Phase 3)
│   ├── combat/              # Shotokan moves, hitboxes, stamina, combos (Phase 2)
│   ├── modes/               # Mode controllers & rules
│   ├── kata/                # Kata sequences, stance validation (Phase 10)
│   ├── ui/                  # Menu & HUD scripts
│   ├── controller/          # Unified input interface & virtual controls
│   ├── networking/          # QR pairing, Wi-Fi WebSocket, LAN discovery
│   ├── bluetooth/           # Optional BLE transport interface (Phase 8)
│   └── multiplayer/         # Room manager, player slot isolation, sync
├── assets/
│   ├── models/              # Blender GLB/GLTF characters, props, arenas
│   ├── textures/            # PBR textures & UI graphics
│   ├── animations/          # Shared animation libraries
│   ├── audio/               # SFX, ambience, music
│   ├── fonts/               # Custom typography
│   └── shaders/             # Anime toon / rim-light shaders
├── backend/                 # Node.js + Express + PostgreSQL + WS (Phase 9)
│   ├── src/
│   └── db/
├── exports/
│   ├── windows/             # Windows build presets & output
│   └── android/             # Android APK export config & output
├── tests/                   # Automated GDScript & integration test notes
└── docs/                    # Architecture, environment, assets, roadmap
```
