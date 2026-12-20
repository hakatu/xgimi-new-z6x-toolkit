# launcher/ — CleanYourTV source, as used on the Z6X

This directory is the `launcher/` part of [CleanYourTV](https://github.com/Gathin23/cleanyourtv)
(MIT, Copyright (c) 2026 Gathin), copied here so the included APK is reproducible and the config is
easy to see.

It is **not** a code fork: the reference `res/values/config.xml` already targets XGIMI projectors
(`input_action = com.xgimi.action.hdmiPlayer`, reduced motion on, the same four dock apps). What this
kit adds for the Z6X is runtime configuration, not Java changes:

- `../config/xgimi.json` — the theme overlay pushed to the device (wallpaper, 4 columns, reduced
  motion, XGIMI input action);
- `../docs/04-launcher.md` — install, set-home and theme workflow for this firmware;
- `../apk/cleanyourtv-xgimi.apk` — `assembleRelease` output from this source.

If you change `config.xml` here, rebuild:

```powershell
$env:JAVA_HOME = "C:\Program Files\Android\Android Studio\jbr"
.\gradlew.bat assembleRelease
```

Output: `app/build/outputs/apk/release/app-release.apk`.

The `build-and-install.ps1` / `.sh` scripts at this level are upstream's and expect the repository's
Python `tools/venv` (`tools/tv.py`, `tools/b64push.py`), which is not part of this kit. Use the plain
`adb` commands in `../docs/04-launcher.md` instead, or clone upstream if you want those helpers.

Everything here is MIT. See `../LICENSE` and `../NOTICE.md`.
