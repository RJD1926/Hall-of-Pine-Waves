# Hall of Pine Waves — KARATE ARENA 3D

**Tagline:** *Train. Fight. Master. Become a Karate Champion.*

A cross-platform 3D anime-style **Shotokan Karate** fighting game built with **Godot Engine 4.8 (GDScript)** for **Windows PC** and **Android**, inspired by the original 1936 **Shotokan (松濤館)** training hall in Zoshigaya, Mejiro, Tokyo.

## Key Features
- **Playable Shotokan Combat System (60 FPS):** `Kizami-zuki`, `Oi-zuki`, `Gyaku-zuki`, `Uraken-uchi`, `Shuto-uchi`, `Mae-geri`, `Mawashi-geri`, `Ura Mawashi-geri`, `Yoko-geri`, `Ushiro-geri`, blocking, dodge step with i-frames, hitstop, knockback & `Kiai` special finisher.
- **Quick Fight vs Computer AI:** Best-of-3 matches with 4 selectable AI difficulties (`EASY`, `NORMAL`, `HARD`, `EXPERT`) and difficulty-matched rival belts.
- **4-Chapter Story Mode:** Traces Shotokan's history from Okinawa (1922) to the 1936 Shotokan Hall in Tokyo, featuring the historic 1936 dojo courtyard photo, framed founder tribute portrait, and wooden **松濤館 SHOTOKAN 1936** plaque.
- **Dynamic Belt Progression:** Earn XP and level up from **White Belt → Yellow → Orange → Green → Blue → Purple → Brown → Black Belt** — reflected live on your fighter's 3D waist belt (*obi*).
- **2-Player Phone-Controlled PC Matches:** Real Wi-Fi WebSocket host (`ControllerHost`) lets two friends connect Android phones, pick their own fighters (`P1` & `P2`), and battle on the PC/laptop screen with strict slot isolation.
- **Procedural Audio Engine:** Synthesized *Hajime* taiko gong, punch/kick impacts, block thuds, KO boom, victory/defeat stingers, and looping pentatonic *koto* + *taiko* dojo background music.
- **Standalone Android APK:** Landscape multi-touch controls with haptic feedback.

## Controls (PC)
| Key | Action |
|---|---|
| `WASD` / Arrows | Move |
| `J` | Jab (`Kizami-zuki`) → `J` (`Gyaku-zuki` combo) |
| `W+J` / `A/D+J` / `S+J` | `Oi-zuki` / `Uraken-uchi` / `Shuto-uchi` |
| `K` | `Mae-geri` → `Mawashi-geri` → `Ura Mawashi-geri` chain |
| `Q` / `W+K` / `S+K` | `Ura Mawashi-geri` / `Yoko-geri` / `Ushiro-geri` |
| `L` (Hold) | Block |
| `Shift` / `Space` | Dodge / Jump |
| `U` | Kiai Special Finisher |
| `ESC` | Menu / Back |

*(2P Keyboard fallback: **P2** uses Arrow Keys + `I`/`O`/`P`.)*

## Run Locally (Windows)
1. Install **Godot Engine 4.8**.
2. Double-click `Play_Karate_Arena_3D.bat` (or run `godot --path .`).

## Android APK
The signed APK (`karate-arena-3d.apk`) is excluded from Git via `.gitignore` — upload it under **GitHub Releases** for direct download.

## Documentation
- [`docs/GDD_MASTER.md`](docs/GDD_MASTER.md)
- [`docs/CHARACTER_ANATOMY_AND_RIG_SPEC.md`](docs/CHARACTER_ANATOMY_AND_RIG_SPEC.md)
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md)
- [`docs/ROADMAP.md`](docs/ROADMAP.md)
