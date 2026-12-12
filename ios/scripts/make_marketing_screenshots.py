#!/usr/bin/env python3
"""App Store marketing screenshots: HTML per slide, rendered by headless Chrome.

Usage (from ios/): python3 scripts/make_marketing_screenshots.py [lang ...]
Reads docs/screenshots/raw/<lang>/ (scripts/capture_screenshots.sh) and writes
docs/screenshots/marketing/<lang>/ at 1242x2688, the size this account submits.
Layouts differ per slide: hero-bleed, left-text, text-bottom, flat-rotate, dark.
"""
import pathlib, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
RAW = ROOT / "docs" / "screenshots" / "raw"
OUT = ROOT / "docs" / "screenshots" / "marketing"
WORK = pathlib.Path("/tmp/kpr-marketing")
CHROME = "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
W, H = 1242, 2688

# (raw file, layout) in store order; copy per language below, written for that language's readers.
SLIDES = [
    ("01-checklist.png", "hero-bleed"),
    ("02-detail.png", "left-text"),
    ("03-fair-fare.png", "text-bottom"),
    ("04-meter.png", "dark"),
]
COPY = {
    "ko": [
        ("결제 전에<br>미리 확인하세요", "나라와 카드에 맞춘 체크리스트"),
        ("가격과 단계까지<br>구체적으로", "출처와 확인 날짜를 함께 보여 줘요"),
        ("택시 요금,<br>얼마가 적당할까", "서울시 공식 요금표로 계산해요"),
        ("타는 동안<br>미터와 비교하세요", "실제 거리와 시간으로 계산해요"),
    ],
    "en": [
        ("Know before<br>you pay", "A checklist for your country and cards"),
        ("Real prices,<br>step by step", "Every tip shows its source and date"),
        ("What should<br>the taxi cost?", "Worked out from Seoul's official fares"),
        ("Check the meter<br>as you ride", "Worked out from your real distance and time"),
    ],
    "ja": [
        ("払う前に、<br>わかる", "国とカードに合わせたチェックリスト"),
        ("料金も手順も<br>具体的に", "出典と確認日つきで安心"),
        ("タクシー、<br>いくらが適正?", "ソウル市の公式料金表で計算"),
        ("乗車中も<br>メーターと比べて", "実際の距離と時間から計算します"),
    ],
    "zh-Hans": [
        ("付款前，<br>先心里有数", "按你的国家和卡定制的清单"),
        ("价格和步骤<br>都写清楚", "每条都附来源和核实日期"),
        ("打车多少钱<br>才合理？", "按首尔市官方收费标准计算"),
        ("乘车时<br>对照计价器", "按实际距离和时间估算"),
    ],
}
FONTS = {
    "ko": '"Apple SD Gothic Neo"',
    "en": '"SF Pro Display"',
    "ja": '"Hiragino Sans"',
    "zh-Hans": '"PingFang SC"',
}

def base_css(lang):
    return f"""
* {{ margin:0; padding:0; box-sizing:border-box; }}
html,body {{ width:{W}px; height:{H}px; overflow:hidden; }}
body {{ background:#f2f5f3; font-family:-apple-system, {FONTS[lang]}, sans-serif; position:relative; }}
.headline {{ font-size:104px; font-weight:800; color:#121614; letter-spacing:-2px; line-height:1.2; }}
.sub {{ font-size:50px; font-weight:500; color:#6f7a74; letter-spacing:-0.5px; line-height:1.3; padding:0 80px; }}
.phone {{ background:#17171a; border-radius:116px; border:3px solid #3a3a3e; padding:25px;
  box-shadow: 60px 90px 120px rgba(0,0,0,.24), 20px 30px 50px rgba(0,0,0,.16); }}
.phone img {{ width:100%; display:block; border-radius:92px; }}
"""

LAYOUTS = {
    # 1) 정면 대형, 하단 블리드
    "hero-bleed": """
.headline { text-align:center; margin-top:290px; padding:0 70px; }
.sub { text-align:center; margin-top:52px; }
.wrap { display:flex; justify-content:center; margin-top:150px; }
.phone { width:1000px; }
""",
    # 2) 좌측 정렬 텍스트 + 오른쪽 기울기, 오른쪽 블리드
    "left-text": """
.headline { text-align:left; margin:300px 0 0 110px; }
.sub { text-align:left; margin:48px 0 0 114px; }
.wrap { perspective:2600px; perspective-origin:30% 30%; position:absolute; left:300px; top:990px; }
.phone { width:840px; transform:rotateY(16deg) rotateX(2deg); }
""",
    # 3) 폰 상단, 텍스트 하단
    "text-bottom": """
.wrap { perspective:2800px; perspective-origin:50% 40%; display:flex; justify-content:center; margin-top:170px; }
.phone { width:880px; transform:rotateY(-10deg) rotateX(2deg); }
.headline { text-align:center; margin-top:120px; padding:0 70px; }
.sub { text-align:center; margin-top:48px; }
""",
    # 4) 평면 회전, 좌측 치우침 + 하단 블리드
    "flat-rotate": """
.headline { text-align:center; margin-top:270px; padding:0 70px; }
.sub { text-align:center; margin-top:52px; }
.wrap { position:absolute; left:120px; top:1010px; }
.phone { width:1010px; transform:rotate(-6deg); }
""",
    # 5) 다크 배경 반전 + 정면
    "dark": """
body { background:#131316; }
.headline { color:#f5f5f7; text-align:center; margin-top:290px; padding:0 70px; }
.sub { color:#77777d; text-align:center; margin-top:52px; }
.wrap { display:flex; justify-content:center; margin-top:150px; }
.phone { width:930px; border-color:#48484e;
  box-shadow: 0 0 160px rgba(80,140,255,.22), 40px 70px 110px rgba(0,0,0,.55); }
""",
}

BODY_TEXT_FIRST = '<div class="headline">{headline}</div><div class="sub">{sub}</div><div class="wrap"><div class="phone"><img src="{img}"></div></div>'
BODY_PHONE_FIRST = '<div class="wrap"><div class="phone"><img src="{img}"></div></div><div class="headline">{headline}</div><div class="sub">{sub}</div>'
HTML = """<!doctype html><html lang="{lang}"><head><meta charset="utf-8"><style>
{base}{layout}
</style></head><body>{body}</body></html>"""

def main(langs):
    WORK.mkdir(exist_ok=True)
    missing = []
    for lang in langs:
        (OUT / lang).mkdir(parents=True, exist_ok=True)
        for (fname, layout), (headline, sub) in zip(SLIDES, COPY[lang]):
            raw = RAW / lang / fname
            if not raw.exists():
                missing.append(f"{lang}/{fname}")
                continue
            tpl = BODY_PHONE_FIRST if layout == "text-bottom" else BODY_TEXT_FIRST
            body = tpl.format(headline=headline, sub=sub, img=raw.as_uri())
            html_path = WORK / f"{lang}-{fname}.html"
            html_path.write_text(HTML.format(lang=lang, base=base_css(lang), layout=LAYOUTS[layout], body=body), encoding="utf-8")
            out_png = OUT / lang / fname
            subprocess.run([CHROME, "--headless=new", f"--screenshot={out_png}", f"--window-size={W},{H}",
                            "--force-device-scale-factor=1", "--hide-scrollbars", "--disable-gpu", html_path.as_uri()],
                           check=True, capture_output=True)
            print(f"rendered {out_png}")
    if missing:
        print("missing raw captures: " + ", ".join(missing))
        sys.exit(1)

if __name__ == "__main__":
    main(sys.argv[1:] or list(COPY))
