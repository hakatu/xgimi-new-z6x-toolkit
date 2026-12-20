# apk/

`cleanyourtv-xgimi.apk` — 313,061 bytes, `assembleRelease` build of the launcher in `../launcher/`.

- package `com.gathin.tvhome`
- activity `com.gathin.tvhome/.MainActivity`
- minSdk 26, targetSdk 34, versionName 2.3 (versionCode 4)
- signed with the debug key, because that is what the upstream release build produces for side-loading

Install:

```bash
adb install -r cleanyourtv-xgimi.apk
```

It is the same binary you would get by running `gradlew assembleRelease` in `../launcher/`. The MIT
licence and attribution are in `../LICENSE` and `../NOTICE.md`; the source is in `../launcher/`.
