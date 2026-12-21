Sushi Calendar v2.5.122 - Windows 11 Refined Tray (TEST)

Based on the v2.5.121 source package.
- Windows build 19045 and other builds below 22000: Classic profile. Identical
  tray image parameters, font fallback selection and alpha curve to v2.5.121.
- Windows 11 (client builds >=22000): Refined profile. Keep the existing size,
  geometry, Persian digit shaping and Nastaliq font; use a 1.25 gamma curve
  instead of 0.82 on partial-coverage pixels to reduce perceived stroke weight.
  Solid pixels and fully transparent pixels remain unchanged.
- If Nastaliq is not available, Refined prefers regular Tahoma/Segoe UI rather
  than bold, with the old fallback chain available if regular files are absent.
- Build detection reads CurrentBuildNumber once; unknown/missing builds use
  Classic. Windows Server is not a supported target for this build heuristic.
- Light/dark switching, icon refresh and tooltips are unchanged.
- TRAY_WEIGHT and TRAY_RENDER in SushiCalendar_Tray_Debug.log identify the
  chosen profile and rendering font. --font-check checks 31 days per theme.
- No changes to the widget, popup, notes, calendar logic or settings.
- IranNastaliq is not bundled. Continue to use the legally obtained font.
- Portable and Setup builds completed. Windows 11 visual improvement confirmed. Windows 10 regression testing remains pending.
  The v121 source package has no Cargo.lock. Copy the working v121 Cargo.lock
  from the previous source/repository if available before running build.bat.

