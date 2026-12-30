# Kitsu · Tiger Forgery for Windows

This experimental Windows x64 port uses the same gameplay, maps, characters, quests, equipment, and save format as Kitsu 12.1. It runs locally in a borderless DirectX 12 window at the resolution of the primary monitor. The ZIP contains source and game data. The Windows build creates `Kitsu.exe`.

## First launch

1. Extract the whole ZIP to a writable folder on a Windows 11 x64 PC. Use a DirectX 12 GPU with feature level 12_0 and a recent driver. On a laptop, select the high-performance GPU for Kitsu in Windows Graphics settings.
2. Follow [Swift's Windows installation guide](https://www.swift.org/install/windows/) for Visual Studio with x64 C++ tools, Windows 11 SDK 22621 or later, and the x64 Swift 6.4 toolchain. Restart Windows if requested.
3. Open **Build and play.cmd**. The first build needs internet access. It retrieves the [NVIDIA DLSS SDK v310.9.16](https://github.com/NVIDIA/DLSS/tree/v310.9.16) files listed in `ngx.sha256`, checks their hashes, compiles the shaders and builds Kitsu. Review the [NVIDIA SDK license](https://github.com/NVIDIA/DLSS/blob/v310.9.16/LICENSE.txt) before building or distributing the game.
4. Use **Play.cmd** on later launches. Keep `Data`, `nvngx_dlss.dll` and the Swift runtime available. Use **Alt + F4** to quit.

## On an RTX 3070 Ti

Open **F8** from the save picker or during gameplay. Press **1** once for **DLSS Quality** and **2** for **ray-traced shadows**. Press **F8** again to return. The graphics panel pauses gameplay and shows the active GPU and internal and display resolutions.

| Key | What it changes |
| --- | --- |
| **1** | Cycles through native, DLSS Quality, Balanced and Performance. |
| **2** | Toggles hardware ray tracing for sunlight blocked by terrain, buildings and other static world geometry. Moving characters cast shadow maps. |
| **P** then **G** | Toggles detailed character, weapon and environment meshes for this save. |
| **P** then **9** | Changes the frame limit. The display refresh rate also limits presentation. |

Both GPU features start off. If the driver or device lacks support, the corresponding option is unavailable. If performance is low, try Balanced or disable ray-traced shadows. The game uses NVIDIA NGX Super Resolution with motion vectors, depth, temporal jitter and camera-cut resets. The HUD is drawn at the display resolution. Frame Generation, Ray Reconstruction, ray-traced reflections and full path tracing are outside this build. [NVIDIA explains the supported DLSS features here.](https://www.nvidia.com/en-us/geforce/news/dlss4-multi-frame-generation-ai-innovations/)

## Playing and transferring progress

Use **1–3** to choose a save, **WASD** to move, right mouse drag to turn, **Tab** for shift lock, left click to attack, **M** for the map, and **I** to return to spawn. Press **T** at the save picker to toggle English and Romanian.

**Space** jumps, **Ctrl** slides and **Shift** dashes. Jump during a slide or dash to carry momentum. Press **P**, then **Space** to swap the jump and attack actions on Space and the backtick key. **P → G** toggles detailed meshes, which are now enabled by default. Characters with a saved graphics preference keep it.

At Dragon mastery 450, press **F** to take off or land. Hold **W** and look up or down using right drag or **Tab** mouse lock to climb or dive. The jump key levels off. The bracket keys lower or raise altitude manually. Both Dragon forms and the winged fox can fly this way.

Open **M → 9** to view the side quests and secret areas. Highlight **1 · Ren** in Kitsu, then press **Enter** to track him. Press **Enter** near the guide and again to accept or turn in a quest. Return to a discovered guide with **M → 9 → 1–4 → F**. Finish three quests for each of the last three guides to unlock their sanctuaries. Each continent tracks its own progress. Dragon flight now reaches 400 m above terrain. Swimming starts at the shoreline. Reaching 1,000 m offshore brings you back to the beach.

Progress lives in `%LOCALAPPDATA%\Kitsu`. To bring progress from the Mac, close Kitsu on both computers, back up your existing saves, then copy the desired `slot-1.json`, `slot-2.json` and `slot-3.json` from `~/Library/Application Support/Kitsu/` into that Windows folder. Keep any Windows saves you want to preserve. The ZIP includes no personal save data. Deleting only `graphics.json` resets the PC graphics and language preferences.

## Checking the GPU

After building, run **Check GPU.cmd** for a short automated pass through the village. It uses temporary progress, tests native rendering, each available DLSS mode, DXR alone, and both together when supported. It waits for GPU completion and records frame counts, resolutions and the adapter in `gpu-check.txt`. A skipped feature has not been tested. Look for nonzero DLSS and DXR frame counts in the combined mode. **Esc** cancels the run.

The source has been tested on macOS with the shared gameplay suite, an x64 headless run, a Windows x64 C++ cross-compile and DirectX shader compilation. The Windows executable still needs an end-to-end build and an RTX hardware test.
