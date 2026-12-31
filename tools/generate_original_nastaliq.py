"""Development-only reproducible artwork generator. Pillow + RAQM required.
Use original authorized IranNastaliq 3.09 without editing the font or glyph aspect ratios.
"""
from pathlib import Path
import struct
import hashlib
from PIL import Image, ImageDraw, ImageFont, ImageChops, features

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/fonts"
FONT = OUT / "IranNastaliq-v309-Regular.ttf"
assert hashlib.sha256(FONT.read_bytes()).hexdigest() == "c5598490214e5f0f0660b27e7e9cb647401c2fab04aaf549fbd6a359276f5dbc"
assert features.check("raqm")
FONT_SIZE = 256
font = ImageFont.truetype(str(FONT), FONT_SIZE)
DIGITS = "۰۱۲۳۴۵۶۷۸۹"
WEEK = ["شنبه","یکشنبه","دوشنبه","سه‌شنبه","چهارشنبه","پنجشنبه","جمعه"]
MONTHS = ["فروردین","اردیبهشت","خرداد","تیر","مرداد","شهریور","مهر","آبان","آذر","دی","بهمن","اسفند"]
SIZES = (16,20,24,32,40,48)
def pd(n):
    return str(n).translate(str.maketrans("0123456789", DIGITS))

def glyph(s, direction="rtl"):
    box = font.getbbox(s, anchor="ls", direction=direction, language="fa")
    ox, oy = 8-box[0], 8-box[1]
    im = Image.new("L", (box[2]-box[0]+16, box[3]-box[1]+16))
    ImageDraw.Draw(im).text((ox,oy), s, anchor="ls", font=font, fill=255, direction=direction, language="fa")
    b = im.getbbox()
    assert b and b[0]>0 and b[1]>0 and b[2]<im.width and b[3]<im.height, s
    return im.crop(b), b[0]-ox, b[1]-oy

# The 31 days and all names are shaped as full strings. No manual digit stretching.
entries = [glyph(pd(d),"ltr") for d in range(1,32)] + [glyph(s) for s in WEEK+MONTHS] + [glyph(s,"ltr") for s in DIGITS]
assert len(entries)==60
header=b"".join(struct.pack("<HHhh", im.width, im.height,x,y) for im,x,y in entries)
(OUT/"IranNastaliq-WidgetGlyphs.bin").write_bytes(header+b"".join(im.tobytes() for im,x,y in entries))
length=lambda s: font.getlength(s,direction="ltr",language="fa")
# Advances in 1/64 px units: retain kerning and fractional placement.
metric=[round((length(a+b)-length(b))*64) for a in DIGITS for b in DIGITS]
single=[round(length(a)*64) for a in DIGITS]
space=round(length(" ")*64)
(OUT/"IranNastaliq-YearMetrics.bin").write_bytes(struct.pack("<111i",*(metric+single+[space])))

def footer(year,month):
    codes=[int(n) for n in str(year)]
    parts=[]; advance=0
    for i,n in enumerate(codes):
        im,x,y=entries[50+n]
        parts.append((im,round(advance/64)+x,y))
        advance+=metric[n*10+codes[i+1]] if i+1<len(codes) else single[n]
    im,x,y=entries[38+month-1]
    parts.append((im,round((advance+space)/64)+x,y))
    left=min(x for im,x,y in parts); top=min(y for im,x,y in parts)
    right=max(x+im.width for im,x,y in parts); bottom=max(y+im.height for im,x,y in parts)
    canvas=Image.new("L",(right-left,bottom-top))
    for im,x,y in parts:
        patch=Image.new("L",canvas.size); patch.paste(im,(x-left,y-top))
        canvas=ImageChops.lighter(canvas,patch)
    return canvas

def fit(im,w,h):
    scale=min(w/im.width,h/im.height)
    return im.resize((max(1,round(im.width*scale)), max(1,round(im.height*scale))),Image.Resampling.LANCZOS)

def tray_mask(day,side):
    # Native icon size, clean grayscale edges, preserve natural spacing.
    ink=fit(entries[day-1][0], side-2, side-2)
    canvas=Image.new("L",(side,side))
    canvas.paste(ink,((side-ink.width)//2,(side-ink.height)//2))
    return canvas

(OUT/"IranNastaliq-TrayAlpha.bin").write_bytes(b"".join(tray_mask(d,n).tobytes() for n in SIZES for d in range(1,32)))
for year in (1,999,1405,1406,1499,1500,2000,9999,2147483647):
    for month in range(1,13):
        im=footer(year,month)
        assert im.getbbox() and im.width<=4096 and im.height<=1024

def preview(path):
    # A diagnostic gallery of the actual alpha masks, not a Windows runtime screenshot.
    canvas=Image.new("RGB",(1050,1080),"#202329"); draw=ImageDraw.Draw(canvas)
    regular=ImageFont.truetype("DejaVuSans.ttf",15)
    heading=ImageFont.truetype("DejaVuSans.ttf",25)
    draw.text((25,15),"Sushi Calendar 2.5.125 • Original IranNastaliq 3.09",font=heading,fill="white")
    draw.text((25,58),"Desktop widget • actual size • 200 × 210",font=regular,fill="#c5cbd4")
    def place(im,box,h,color="white"):
        x,y,w,bh=box; ink=fit(im,w,h)
        canvas.paste(color,(x+(w-ink.width)//2,y+(bh-ink.height)//2,x+(w-ink.width)//2+ink.width,y+(bh-ink.height)//2+ink.height),ink)
    for i,(day,weekday,month,year) in enumerate([(8,3,10,1405),(10,5,10,1405),(25,4,10,1405),(30,6,12,1406),(5,2,1,1407)]):
        x=15+i*208; y=87
        draw.rounded_rectangle((x,y,x+199,y+209),radius=16,fill="#141414")
        place(entries[31+weekday][0],(x+8,y+6,184,55),40)
        place(entries[day-1][0],(x+8,y+51,184,110),48)
        place(footer(year,month),(x+8,y+155,184,50),25)
    draw.text((25,315),"All dates • natural whole-date shapes (widget)",font=regular,fill="#c5cbd4")
    for day in range(1,32):
        x=20+((day-1)%8)*129;y=340+((day-1)//8)*89
        draw.rounded_rectangle((x,y,x+116,y+76),radius=10,fill="#141414")
        place(entries[day-1][0],(x+4,y+4,108,66),48)
    draw.text((25,708),"Tray • Windows 10 (16 px) and Windows 11 (20 px), dark / light",font=regular,fill="#c5cbd4")
    for row,(side,gamma,bg,ink) in enumerate([(16,.82,"#202329","white"),(20,.95,"#202329","white"),(16,.82,"#eee9e4","black"),(20,.95,"#eee9e4","black")]):
        y=742+row*76
        draw.rectangle((20,y,1030,y+65),fill=bg)
        draw.text((28,y+23),str(side)+" px",font=regular,fill=ink)
        for d in range(1,32):
            x=89+(d-1)*30
            a=tray_mask(d,side).point([round(255*(n/255)**gamma) for n in range(256)])
            canvas.paste(ink,(x,y+5,x+side,y+5+side),a)
            a=a.resize((side*2,side*2),Image.Resampling.NEAREST)
            # Enlarged samples for first 15 dates only, so no overlap.
            if d<=15:
                xx=89+(d-1)*61
                canvas.paste(ink,(xx,y+25,xx+a.width,y+25+a.height),a)
    canvas.save(path)
if __name__=="__main__":
    import sys
    if len(sys.argv)>1: preview(sys.argv[1])
    print("Generated 60 glyph masks and 186 tray masks; checked 108 month/year combinations.")
