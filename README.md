# Motorola edge 30 fusion (tundra): PenguinOS device tree

Unofficial PenguinOS (AOSPA-based, Android 17) port of the
[LineageOS tundra tree](https://github.com/LineageOS/android_device_motorola_tundra) (`lineage-24.0`).

- Product makefile and dependencies live in `vendor/aospa/products/tundra/` (`aospa_tundra.mk`, `beans.xml`).
- Lunch target: `aospa_tundra-userdebug`. Build with `./rom-build.sh tundra`.

| Device | |
|---|---|
| SoC | Qualcomm SM8350-AC Snapdragon 888+ (lahaina) |
| Kernel | 5.4 (LineageOS `android_kernel_motorola_sm7325`) |
| Display | 6.55" 1080x2400 pOLED, 144 Hz |
