Original IranNastaliq 3.09 Regular (21 July 2024), supplied by the developer.
The TTF is byte-for-byte identical to the supplied original. Copyright and
the original embedded EULA are reproduced in IranNastaliq-License.txt.
Inclusion is based on the developer's confirmation of authorization from
the font creator. This is not an open-source font and no new license is granted.

IranNastaliq-WidgetGlyphs.bin: 60 entries, each header <HHhh> (width,
height, left and top relative to baseline), followed by grayscale pixels.
Entries: 31 full day strings, 7 weekdays, 12 months, 10 Persian digits.
IranNastaliq-YearMetrics.bin: 100 pair advances, 10 single advances and one
space advance, all signed little-endian i32 in 1/64-pixel units.
IranNastaliq-TrayAlpha.bin: 31 whole-date masks at each of 16, 20, 24, 32,
40 and 48 px. Fonts are shaped using Pillow RAQM during development;
no Python, system font installation or companion TTF is needed at runtime.
Reproducible generator: tools/generate_original_nastaliq.py.
