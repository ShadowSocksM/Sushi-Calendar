Sushi Calendar v2.5.125 - Original IranNastaliq 3.09 (TEST)

Based on v2.5.124, preserving its installer/uninstaller shutdown mechanism.
Original purchased IranNastaliq 3.09 font supplied by the developer is
included unchanged, based on the developer's confirmation of permission
from the font creator. Original copyright and EULA are preserved. No
independent verification of redistribution permission was performed.

- Uses original Persian glyphs (U+06F0..U+06F9) and full-string shaping.
- Larger weekday (40 px target ink height), 48 px day ink, 25 px footer
  at the standard 200x210 widget size. True font proportions are retained.
- The year is composed dynamically, using original digit advances and
  baseline plus the appropriate Persian month. No hard-coded year.
- Separate tray masks at six sizes; native-size antialiasing, light/dark
  contrast and separate classic/refined opacity profiles. No Noto fallback.
- Font and artwork are embedded in the application. The private in-memory
  font registration does not install a machine-wide font. The atlas
  rendering is independent of the registration result.
- Saved widget geometry, resize, popup, dates, reminders and theme retained.
- Installer closes a v124/v125 process via its shutdown event; for a legacy
  process without this event, exit manually first. User data is preserved.
- Build.bat produces Portable and Setup. The license text is also supplied.
- Cargo.lock was absent from the v124 source base; the offline-first build
  will fall back to online dependency resolution. A prior working compatible
  lockfile may be reused if available.

Development tests: original font hash, asset structure, all day/weekday/month
  masks, 108 footer year/month combinations, six tray sizes; preview review.
Not compiled or executed on Windows in this environment. Run the test plan
before releasing. Do not interpret a generated preview as a Windows screenshot.
