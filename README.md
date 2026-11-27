![Particle Simulation preview](render/render.gif)

<h1 align="center">Particle Simulation</h1>

<p align="center">
  Click anywhere. Watch color scatter, fall, and fade.
</p>

<p align="center">
  <strong>C++17 &nbsp; · &nbsp; Raylib &nbsp; · &nbsp; MSVC &nbsp; · &nbsp; Premake</strong>
</p>

---

A small, interactive particle simulation built with C++ and Raylib. Every click creates a burst of colored particles that spread in random directions, fall under gravity, and disappear as their lifetime runs out.

The application keeps its structure simple: one class for the window and game loop, one class for the particle system, and one struct for particle data.

## At a glance

| Feature | Behavior |
| --- | --- |
| Window | Fixed 800 × 800 canvas |
| Click bursts | 80 particles appear at the mouse position |
| Random variation | Each burst gets a color; each particle gets a direction, speed, and radius |
| Gravity | Particles accelerate downward |
| Fading | Opacity decreases over a two-second lifetime |
| Fixed storage | Up to 1,000 particles, with array slots reused in a circular sequence |
| On-screen information | Active particle count and FPS |

## Get started

**Extract the project, then double-click `Setup.bat`.**

On the first run, setup handles the dependency download, project generation, and build. It opens the generated solution in Visual Studio and launches the simulation.

### Requirements

- Windows on an x64-capable computer.
- Visual Studio 2022 or 2026 with **Desktop development with C++**, MSVC, and a Windows SDK.
- Internet access to GitHub for the first setup.

Setup uses an installed Premake when it supports your Visual Studio version. If it is missing or too old, setup downloads a local copy automatically. Raylib does not need to be installed beforehand.

### What setup does

1. Detects Visual Studio and its MSVC build tools.
2. Downloads the Raylib 6.2 x64 MSVC package and verifies its SHA-256 checksum.
3. Finds a compatible Premake or downloads and verifies Premake 5.0.0.
4. Generates the matching Visual Studio project.
5. Builds **Release | x64**, opens Visual Studio, and launches the executable.

Downloads stay inside the project folder and are reused on later runs. No system PATH changes or administrator access are required for project setup.

## Controls

| Input | Action |
| --- | --- |
| **Left mouse click** | Create a particle burst at the cursor |
| **C** | Clear all particles |
| **Esc** | Close the application |

## Project structure

The application code is split between `include/` and `src/`.

| File | Responsibility |
| --- | --- |
| [`include/Application.h`](include/Application.h) | Declares the application and owns its particle system |
| [`src/Application.cpp`](src/Application.cpp) | Manages the window, input, update loop, and drawing |
| [`include/Particle.h`](include/Particle.h) | Stores the state of one particle |
| [`include/ParticleSystem.h`](include/ParticleSystem.h) | Declares particle storage, settings, and operations |
| [`src/ParticleSystem.cpp`](src/ParticleSystem.cpp) | Creates, updates, draws, and clears particles |
| [`src/main.cpp`](src/main.cpp) | Creates the application and starts it |
| [`premake5.lua`](premake5.lua) | Defines the project and its build configurations |
| [`Setup.bat`](Setup.bat) | Starts the automated setup and launch |
| [`setup.ps1`](setup.ps1) | Downloads dependencies, detects tools, generates the project, and builds |
| [`render/render.gif`](render/render.gif) | Animated preview displayed at the top of this README |

Setup also creates `build/` for generated project files, `bin/` for executables, `.dependencies/` for Raylib, and `.tools/` if a local Premake download is needed.

## How it works

### Application lifecycle

`main()` creates an `Application` object. Its constructor opens the window, and `Run()` repeats three steps until the window closes:

1. **Input:** check for a mouse click or a clear command.
2. **Update:** advance the simulation using the frame's delta time.
3. **Draw:** render living particles and the on-screen information.

When the application object leaves scope, its destructor closes the window.

### Particle lifecycle

Each `Particle` stores a position, velocity, remaining lifetime, radius, and color.

A click calls `EmitBurst()`. The system assigns each new particle a random direction, speed, and radius, and gives the entire burst one randomly selected color. During each update, it reduces the remaining lifetime, applies gravity, and moves the particle.

The motion follows two simple relationships:

```cpp
velocity.y += gravity * deltaTime;
position.x += velocity.x * deltaTime;
position.y += velocity.y * deltaTime;
```

Delta time is measured in seconds. In Raylib's window coordinates, positive Y points downward, so adding gravity to vertical velocity makes particles fall.

The drawing opacity is `remainingLife / startingLife`. As the remaining life approaches zero, the particle becomes transparent. Expired particles are skipped.

### Storage and reuse

The system uses a fixed `std::array` of 1,000 particles. New particles fill successive slots, and the index wraps back to the beginning when it reaches the end. A new burst can replace existing particles when the array fills, keeping particle storage fixed throughout the simulation.

## Make it your own

Change the constants in [`include/ParticleSystem.h`](include/ParticleSystem.h), then rebuild.

| Setting | Default | Effect |
| --- | --- | --- |
| `MaxParticles` | `1000` | Maximum number of stored particles |
| `ParticlesPerBurst` | `80` | Number of particles created per click |
| `Lifetime` | `2.0f` seconds | Time before particles expire |
| `Gravity` | `350.0f` pixels/s² | Downward acceleration |

Window dimensions are defined by `WindowWidth` and `WindowHeight` in [`include/Application.h`](include/Application.h).

## Build options

Run `Setup.bat` again after changing the source to rebuild and launch. You can also open the generated solution in `build/` and use **Ctrl + F5** from Visual Studio.

<details>
<summary><strong>Build from PowerShell</strong></summary>

Run these commands from the project root.

**Build Release without opening Visual Studio or launching the simulation:**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1
```

**Build Debug:**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -Configuration Debug
```

**Build and launch:**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -Run
```

**Build, open Visual Studio, and launch:**

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\setup.ps1 -Run -OpenVisualStudio
```

Release output: `bin/Release/ParticleSimulation.exe`.

Debug output: `bin/Debug/ParticleSimulation.exe`.

Both configurations use the release MSVC runtime to match the downloaded Raylib library. Debug retains debug symbols. Raylib is linked statically, so a separate `raylib.dll` is not required.

</details>

## Scope

This project demonstrates particle emission, randomized motion, gravity, lifetime-based fading, fixed-capacity storage, and a simple application loop. Particles do not collide with each other or bounce off the window edges.

## Built with

- [Raylib](https://www.raylib.com/) for window creation, input, drawing, and timing.
- [Premake](https://premake.github.io/) for Visual Studio project generation.
- [Visual Studio](https://visualstudio.microsoft.com/) and MSVC for C++ development and compilation.
