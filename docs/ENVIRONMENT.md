# KARATE ARENA 3D — Development Environment

Status audited on **2026-12-25** (Windows 11 Home Single Language).

## Installed Tools
| Tool | Status | Path / Version |
|---|---|---|
| Node.js | Installed | `v26.15.1` (`C:\Program Files\nodejs\node.exe`) |
| npm | Installed | `C:\Program Files\nodejs\npm.ps1` |
| Git | Installed | `2.56.1.windows.2` |
| winget | Installed | `C:\Users\Admin\AppData\Local\Microsoft\WindowsApps\winget.exe` |
| Godot Engine 4.x | Installing (Phase 1) | `winget install GodotEngine.GodotEngine` (v4.8) |
| Blender | Not yet installed | Needed for final high-poly GLB character/arena authoring |
| Android SDK / JDK 17 / adb | Not yet installed | Required before Phase 5 (Android APK export) |
| PostgreSQL | Not yet installed | Required before Phase 9 (Online backend) |

## Disk Space
- `C:\`: ~137 GB free
- `D:\`: ~221 GB free (project workspace: `d:\game`)

## Future Environment Setup Commands
When reaching Phase 5 (Android APK):
- Install OpenJDK 17 (`winget install EclipseAdoptium.Temurin.17.JDK`).
- Install Android Studio or Android command-line tools + platform-tools (`adb`), NDK, and build-tools.
- Install Godot 4 Export Templates matching the installed Godot 4 version.

When reaching Blender asset polish:
- Install Blender (`winget install BlenderFoundation.Blender`).

When reaching Phase 9 (Online Backend):
- Install PostgreSQL or run a local Docker PostgreSQL instance.
