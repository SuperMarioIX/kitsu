# Kitsu on four platforms

The ports share the 12.1 gameplay, three save slots, quest data, mining system, characters and item rules. Each installation starts with local saves. The packages contain no personal progress. There is no account service or cloud sync.

| Platform | Package in the Kitsu folder | Launch |
| --- | --- | --- |
| macOS 13 or later | `Kitsu-macOS.zip` | Extract and open Kitsu.app. The universal build includes Apple silicon and Intel, requires Metal, and is signed locally. The existing Mac app in New_Game works as before. |
| Windows 11 x64 | `Kitsu-Windows.zip` | Extract on a DirectX 12 PC. Install the [Windows Swift prerequisites](https://www.swift.org/install/windows/manual/) and run **Build and play.cmd**. Later use **Play.cmd**. See [PC instructions](../PC/README.md). |
| Android 8 or later | `Kitsu-Android.apk` | Copy the APK to an ARM64 phone or tablet with OpenGL ES 3.0, open it and choose Install. The APK is signed for local testing. Install future builds with the same key over the old version to retain progress. Uninstalling removes local data. |
| iPhone or iPad, iOS 16 or later | `Kitsu-iOS.zip` | Extract on a Mac and open **Kitsu.xcodeproj**. In the Kitsu target under **Signing & Capabilities**, choose your development team. If needed, change the bundle identifier to a unique one. Select the connected device and press Run. Keep the same bundle identifier for updates. For a simulator, select a simulated phone or tablet and press Run. |

The iOS package is a complete Xcode project. Signing for a physical device happens in Xcode. The Windows ZIP contains a build kit. The initial build downloads the pinned NVIDIA SDK and compiles Kitsu.exe. These are local builds for testing with friends, with no uploads to app stores.

## Touch controls

Play in landscape. Tap a save card, then roll your first power with **Gacha** in the village.

- Move with the left stick. Drag across the scenery to turn. In Dragon flight, drag up or down to climb or dive.
- Hold **Hit** to attack. Tap **Jump**, **Slide** and **Dash** to move. Outside town the ability row appears along the bottom. Tap **T** twice quickly for a hybrid Dragon, or **F** for flight once unlocked.
- Tap your portrait to manage stats and stored abilities. Tap the minimap to open the map. **Menu** pauses the world and gives access to equipment, quests, powers, worlds, potions, settings and saves. Tap **Spawn** there to go home.
- In town, **Arms** opens the weapon shop. Outside town, tap **Pick**, stand near a vein and hold **Mine**. **Fight** puts the pick away. **Bag** shows minerals, tools, trials and imbuing.
- Interact near NPCs, the forge and chests. Tap rows and buttons directly in game panels. Some panels still display their keyboard shortcut labels. Use the left chevron on panels without a labeled exit.
- Backgrounding pauses combat and saves the selected profile. Resume with the center button. English and Romanian are available at the save picker.

For smoother play, phones start with simplified meshes. You can enable detail from Settings. Android uses a lighter shader for the same models and terrain. Apple devices use Metal. The Windows renderer retains its PC-only graphics options.

## Copying a Mac save to Android

Kitsu 12.1.1 for Android can import one profile at launch. Start the updated game once to create its import folder. Leave the game on the save picker and close it before transferring. With the phone connected and authorized for ADB, run these commands from the Mac to copy the first profile.

```sh
inbox=/sdcard/Android/data/ro.kitsu.arena.mobile/files/Import
adb push "$HOME/Library/Application Support/Kitsu/slot-1.json" "$inbox/slot-1.part"
adb shell "mv '$inbox/slot-1.part' '$inbox/slot-1.json'"
adb shell am start -S -W -n ro.kitsu.arena.mobile/.Game
```

To copy another Mac profile, change only the source filename. Kitsu validates the file, chooses the first unused phone slot, then highlights it on the save picker. An identical file selects the existing copy. A successful import removes the staged file. If all slots are occupied or the file cannot be read, the staged file stays in place and the existing slots are preserved. This is a one-time copy. Later progress stays on each device.

## Rebuilding from this source tree

Run these scripts from the Kitsu folder on an Apple silicon Mac with Xcode, Python 3 and the original game resources.

| Command | Result |
| --- | --- |
| `Mobile/mac.sh` | Universal application and Mac ZIP. Leaves the live Mac app untouched. |
| `python3 PC/export.py --assets --zip` | Windows build kit including maps and effects. |
| `Mobile/ios.sh` | Simulator build and Xcode ZIP. |
| `Mobile/ios.sh iphoneos` | Unsigned iOS hardware build and Xcode ZIP. |
| `Mobile/setup-android.sh` | Fetch pinned local tools. Allow about 14 GB free during setup. |
| `Mobile/android.sh` | Compile the ARM64 game, package the runtime and assets and verify APK signatures. |
| `./test.sh`, `Mobile/test.sh`, `bash PC/test.sh` | Gameplay, touch interaction and Windows host checks. |

The [Swift SDK for Android](https://www.swift.org/documentation/articles/swift-sdk-for-android-getting-started.html) and Swift compiler both use 6.4.4 with Android NDK r30. The setup script unpacks the compiler under `.build/mobile/tools` and does not install it into Xcode. For a clean rebuild after removing that cache, also remove the generated `.build/mobile/android/.build` directory. Keep the local signing key `.build/mobile/kitsu-debug.jks` private and backed up for future APK updates. Use a dedicated release key for publication.

The two hosts use the same input, simulation clock, in-game keyboard and HUD code in `Mobile/Touch.swift`. iOS uses UIKit and the existing Metal renderer. Android uses the portable Swift export, JNI, a Java activity, OpenGL ES and the Android Canvas API. The Android shader generator also reads the terrain and camera clipping functions directly from the Metal source. Make game changes in Sources and Resources, then regenerate the packages.
