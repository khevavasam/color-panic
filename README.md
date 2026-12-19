# Color Panic

A multiplayer survival game built with Roblox Studio and Luau.

Players compete on a floating arena made of colorful tiles. Each round,
a random color is announced, and players must reach a matching tile
before the remaining tiles disappear. As the game progresses, the time
available to react decreases. The last player standing wins.

> **Status:** Early development

## Tech Stack

- **Roblox Studio** — game engine and environment design
- **Luau** — gameplay programming
- **Rojo 7.8.1** — filesystem synchronization
- **Cursor** — code editor
- **Git & GitHub** — version control

## Project Structure

```text
color-panic/
├── src/
│   ├── client/              # Client-side logic, UI and effects
│   ├── server/              # Game rules and server-side logic
│   └── shared/              # Shared modules and configuration
├── default.project.json     # Rojo project configuration
├── .gitignore
└── README.md
```

## Architecture

The project separates client-side, server-side and shared logic.

| Directory | Roblox Studio location |
| --- | --- |
| `src/client` | `StarterPlayer/StarterPlayerScripts/Client` |
| `src/server` | `ServerScriptService/Server` |
| `src/shared` | `ReplicatedStorage/Shared` |

### Script conventions

| Extension | Roblox instance | Purpose |
| --- | --- | --- |
| `.client.luau` | LocalScript | Client-side execution |
| `.server.luau` | Script | Server-side execution |
| `.luau` | ModuleScript | Reusable modules |

The map, lighting and environment are managed directly in Roblox Studio.
Rojo synchronizes the source code defined in `default.project.json`.

## Getting Started

### Prerequisites

- [Roblox Studio](https://create.roblox.com/)
- [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1)
- [Git](https://git-scm.com/)
- Cursor or VS Code

### 1. Install Rojo

Download the appropriate Windows archive from the official Rojo release
and extract `rojo.exe` into the following directory:

```text
.tools/rojo/rojo.exe
```

Verify the installation:

```powershell
.\.tools\rojo\rojo.exe --version
```

If Rojo is available in your system PATH, you can use `rojo` directly.

### 2. Install the Roblox Studio plugin

```powershell
.\.tools\rojo\rojo.exe plugin install
```

Restart Roblox Studio after installation.

### 3. Start development

Run the following command from the project root:

```powershell
.\.tools\rojo\rojo.exe serve
```

Keep the terminal running.

1. Open the existing place in Roblox Studio.
2. Open **Plugins → Rojo**.
3. Connect to `localhost:34872` or the address shown in the terminal.
4. Review and accept the proposed changes.
5. Verify the synchronized folders in Explorer.

Changes saved in the local source files will automatically synchronize
with Roblox Studio while connected.

To stop synchronization, disconnect the plugin and press `Ctrl+C`
in the terminal.

## Build

Generate a Roblox place file from the Rojo project configuration:

```powershell
New-Item -ItemType Directory -Force build | Out-Null
.\.tools\rojo\rojo.exe build -o "build/Color Panic.rbxl"
```

The generated file will be available at:

```text
build/Color Panic.rbxl
```

The build only contains objects defined in the Rojo configuration.
The map and other Studio-managed assets must be saved separately.

## Development Roadmap

### Phase 1 — Project Setup

- [x] Initialize Git repository
- [x] Configure Rojo
- [x] Set up project structure
- [x] Generate initial build
- [ ] Verify live synchronization

### Phase 2 — Core Gameplay

- [ ] Procedural arena generation
- [ ] Random tile color distribution
- [ ] Tile disappearance mechanics
- [ ] Round management
- [ ] Player elimination
- [ ] Win conditions

### Phase 3 — User Interface

- [ ] Round countdown
- [ ] Target color indicator
- [ ] Remaining players counter
- [ ] Victory and elimination screens

### Phase 4 — Environment

- [ ] Floating arena design
- [ ] Lobby
- [ ] Lighting and atmosphere
- [ ] Sound effects
- [ ] Visual effects

### Phase 5 — Multiplayer & Progression

- [ ] Multiplayer testing
- [ ] Spectator mode
- [ ] Player statistics
- [ ] Persistent data
- [ ] Leaderboards
