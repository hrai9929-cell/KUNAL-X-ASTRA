# KUNAL X ASTRA — UP Open World Prototype

An original Godot 4.3 prototype aimed at low-memory Android devices. This is an early playable prototype, not a finished GTA-scale game.

## Current prototype features
- Third-person on-foot movement.
- Enter and exit the starter car.
- Mobile on-screen driving and walking controls.
- Small UP-inspired test neighbourhood with a mission house and a simple interior.
- First objective: drive to the village stop, exit the car, and enter the home.
- Godot Compatibility renderer and simple primitive meshes for low-end devices.

## Android build
A GitHub Actions workflow builds a **debug APK** on pushes to `main` and can also be started manually from the Actions tab. The APK is uploaded as a workflow artifact named `KUNAL-X-ASTRA-Android-APK`.

The first CI run must finish successfully before an APK can be downloaded. This is a debug build, not a Play Store release.

## Controls
- Driving: W/S or arrow keys; A/D steer.
- Walking: W/S/A/D or arrow keys.
- E: interact, enter/exit car or house.
- Android: on-screen buttons.

## Performance target
The project uses the Compatibility renderer and simple meshes to reduce load on low-memory Android devices. Actual frame rate depends on the phone's GPU and CPU. The current project has not yet been performance-tested on a 2 GB phone.

## Limitations
- Small fictional UP-inspired test neighbourhood, not the full Uttar Pradesh map or a detailed Varanasi recreation.
- No production-quality character animation, realistic vehicle physics, traffic, pedestrians, police, save/load, or finished art/audio.
- House entry is a simple position transition to a separate interior.
