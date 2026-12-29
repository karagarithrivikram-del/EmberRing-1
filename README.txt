EMBER RING - STARTER PROJECT (Godot 4.3)

WHAT'S IN IT
- Third-person player with move, dodge roll (invincibility frames), light and heavy attacks, hitstop, and camera shake.
- Three enemies that chase you and attack. Combat lands when you hit within reach.
- A lit arena with pillars and a mobile-friendly renderer.
Not yet included: the chapter 1 puzzles (frozen gate and brazier), the Sigrun echo, the stone guardian boss, touch controls, and the cinematic intro.

RUN IT ON PC
1. Install Godot 4.3 (free, godotengine.org).
2. Open Godot, choose Import, and select project.godot in this folder.
3. Press F5. Controls: WASD move, SPACE dodge, J light attack, K heavy attack.

BUILD AN ANDROID APK
1. In Godot: Editor > Manage Export Templates > download the 4.3 templates.
2. Editor > Editor Settings > Export > Android: set the Android SDK path (install Android Studio, then SDK + Build Tools + Platform 34).
3. Project > Export > Add > Android. Set Package > Unique Name (e.g. com.yourname.emberring) and turn off "Use Gradle Build" unless you need it.
4. Under Keystore, create a debug keystore (Editor can generate one) or set a release keystore for Play Store.
5. Export Project > save as EmberRing.apk. Copy to phone and install (allow unknown sources).

NOTES
- Keyboard controls only. Touch buttons are the next step before phone testing feels good.
- For Play Store, export an AAB instead of APK (Export > Android > Export AAB).
