
# Color Panic

A multiplayer survival game prototype built with Roblox Studio and Luau.

Players compete on a floating arena made of colorful tiles. Each round,
a random color is announced, and players must reach a matching tile
before the remaining tiles disappear. As the game progresses, the time
available to react decreases. The last player standing wins.

**Status:** Completed prototype — no further development planned.

## Features

- Procedurally generated 12×12 arena
- Random tile color distribution
- Round management and progressive difficulty
- Tile disappearance and player elimination
- Player respawning
- Target color indicator and animated countdown
- Neon space environment

## Tech Stack

- Roblox Studio — game engine
- Luau — gameplay programming
- Rojo 7.8.1 — filesystem synchronization
- Cursor — code editor
- Git & GitHub — version control

## Project Structure

```text
color-panic/
├── src/
│   ├── client/
│   ├── server/
│   └── shared/
├── default.project.json
├── .gitignore
└── README.md
```

## Getting Started

Install Roblox Studio and Rojo.

From the project root, start the Rojo server:

```powershell
.\.tools\rojo\rojo.exe serve
```

Open Roblox Studio and connect using the Rojo plugin.

## Build

```powershell
New-Item -ItemType Directory -Force build | Out-Null
.\.tools\rojo\rojo.exe build -o "build/Color Panic.rbxl"
```

## Project Status

This project was created to explore Roblox game development,
Luau scripting, client-server architecture, and Rojo integration.

The core gameplay prototype is complete.
No further development is currently planned.
