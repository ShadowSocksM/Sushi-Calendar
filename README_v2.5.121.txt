Sushi Calendar v2.5.121 - Adaptive Tray Theme (TEST)

Based on v2.5.120 source. Only tray icon color and refresh logic changed.
Windows SystemUsesLightTheme: Light=black digits, Dark=white digits.
The tray owner checks the system theme every second, even when the main window is hidden.
Both Nastaliq and fallback retain their original alpha masks, sizes and alignment.
An unreadable theme setting retains the last known theme (white at first launch).
The app theme and Windows accent/transparency settings are not changed.
Custom Windows mode follows the Windows/system mode, not the app mode.
IranNastaliq font is not distributed. Use the same legally obtained font as v2.5.120.
The base source archive has no Cargo.lock. If available, copy Cargo.lock from the
previous working v2.5.120 source/repository before running build.bat;
Cargo will update the root package version while preserving compatible dependencies.
Windows Portable and Setup builds completed. Light and Dark tray theme switching confirmed. Full compatibility testing remains pending.


