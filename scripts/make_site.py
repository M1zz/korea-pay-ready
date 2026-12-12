import os, html
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "docs")
ISSUES = "https://github.com/M1zz/korea-pay-ready/issues"
LANGS = [("en", "English", ""), ("ko", "한국어", "ko/"), ("ja", "日本語", "ja/"), ("zh-Hans", "简体中文", "zh-Hans/")]
UPDATED = "2026-12-12"

T = {
"en": dict(
 tagline="Know before you pay in Korea.",
 lead="Pay Ready helps visitors to Korea check, before they pay, whether their card or wallet will work and what a fair taxi fare is.",
 features=[
  ("A checklist made for you", "Tell it your country and cards. It shows what to do on arrival day, on the subway, for KTX, delivery, taxis, tax refunds and cash, with prices and steps. Swipe right to check items off."),
  ("Card OK map", "See which payment methods stores accept, and leave a one-tap report after you pay."),
  ("Fair taxi fare", "Pick a destination on the map to see a fair fare range, including the night surcharge. During the ride, a meter estimate follows your actual distance and time."),
  ("Offline and private", "No account, no Korean phone number. Guides work without signal."),
 ],
 nav_home="Home", nav_privacy="Privacy", nav_support="Support",
 privacy_title="Privacy Policy",
 privacy=[
  ("Summary", "Pay Ready has no accounts and does not collect personal information. Your checklist, profile and ride history stay on your device. Payment reports you choose to send are shared anonymously with other visitors."),
  ("What stays on your device", "Your country and card brands, checked items and taxi ride history are saved only on your iPhone. Deleting the app deletes them."),
  ("Payment reports", "When you tap Worked or Didn't at a store, the report is stored in the app's public iCloud database (Apple CloudKit) so other visitors can see it. A report holds the store, the payment method, the result, your first card brand, the time and a random install ID. It holds no name, email or location. Sending needs an iCloud sign-in, but your Apple Account is not shared with us or other users. The map shows reports from the last 30 days."),
  ("Location", "Location is used only while you use the map, plan a taxi route or during a ride you started, to show where you are and estimate the meter. It is not stored or sent to us, and the app does not track you in the background outside an active ride."),
  ("Services the app talks to", "Place search and driving routes use Apple Maps, under Apple's privacy policy. To show fares in your currency, the app asks frankfurter.dev for exchange rates; only the currency code is sent."),
  ("Anonymous ID", "The app creates a random install ID so one device cannot report the same store more than once a day. It is sent with your reports and is not linked to you."),
  ("Children", "The app is not directed at children and collects no personal information from anyone."),
  ("Changes and contact", "If this policy changes, this page will be updated with a new date. Questions: open an issue on GitHub."),
 ],
 support_title="Support",
 support_lead="Found a mistake in a guide or fare, or need help? Tell us on GitHub. No account details are needed in the app.",
 faq=[
  ("Is the information official?", "Each guide item shows its source and the date it was last checked. Prices and rules change, so check the source before you rely on it."),
  ("How is the taxi fare calculated?", "From Seoul's official standard taxi fare table: base fare, distance and time units, night surcharges and the out-of-city surcharge. Real fares vary with traffic, so the app shows a range."),
  ("Why does the app want my location?", "Only for the map and the taxi meter estimate. It is never stored or shared."),
  ("How do I reset my checklist?", "Swipe right on a checked item to undo it. To change your country or cards, tap Change at the top of Prepare."),
 ],
 contact="Contact us on GitHub", updated="Last updated",
),
"ko": dict(
 tagline="한국에서 결제하기 전에 미리 알아 두세요.",
 lead="Pay Ready 는 한국을 찾는 여행자가 결제하기 전에 내 카드나 간편결제가 되는지, 택시 요금은 얼마가 적당한지 알려 줍니다.",
 features=[
  ("나에게 맞춘 체크리스트", "나라와 카드를 고르면 도착하는 날, 지하철, KTX, 배달, 택시, 택스리펀, 현금까지 해야 할 일을 가격과 단계로 보여 줍니다. 오른쪽으로 밀면 완료됩니다."),
  ("카드 OK 지도", "매장마다 어떤 결제 수단을 받는지 보고, 결제한 뒤 한 번 눌러 제보합니다."),
  ("적정 택시 요금", "지도에서 목적지를 고르면 심야 할증까지 넣은 적정 요금 범위를 보여 줍니다. 타는 동안에는 실제 거리와 시간으로 미터 예상 금액을 따라갑니다."),
  ("오프라인, 개인정보 없이", "계정도 한국 전화번호도 필요 없습니다. 가이드는 신호가 없어도 열립니다."),
 ],
 nav_home="홈", nav_privacy="개인정보", nav_support="지원",
 privacy_title="개인정보처리방침",
 privacy=[
  ("요약", "Pay Ready 에는 계정이 없고 개인정보를 모으지 않습니다. 체크리스트, 프로필, 운행 기록은 기기 안에만 있습니다. 직접 보낸 결제 제보만 익명으로 다른 여행자와 나눕니다."),
  ("기기 안에만 두는 것", "나라와 카드 종류, 완료한 항목, 택시 운행 기록은 아이폰에만 저장됩니다. 앱을 지우면 함께 지워집니다."),
  ("결제 제보", "매장에서 '됐어요' 나 '안 됐어요' 를 누르면, 다른 여행자도 볼 수 있도록 앱의 공개 iCloud 데이터베이스(Apple CloudKit)에 저장됩니다. 제보에는 매장, 결제 수단, 결과, 첫 번째 카드 종류, 시각, 무작위 설치 ID 만 들어갑니다. 이름, 이메일, 위치는 들어가지 않습니다. 보내려면 iCloud 로그인이 필요하지만 Apple 계정은 저희나 다른 사용자에게 공유되지 않습니다. 지도에는 최근 30일 제보만 보입니다."),
  ("위치", "위치는 지도를 볼 때, 택시 경로를 찾을 때, 직접 시작한 운행 중에만 내 위치 표시와 미터 계산에 씁니다. 저장하거나 저희에게 보내지 않고, 운행 중이 아닐 때 백그라운드에서 추적하지 않습니다."),
  ("앱이 연결하는 서비스", "장소 검색과 경로는 Apple 지도를 쓰며 Apple 의 개인정보처리방침을 따릅니다. 요금을 자국 통화로 보여 주려고 frankfurter.dev 에 환율을 묻는데, 통화 코드만 보냅니다."),
  ("익명 ID", "한 기기가 같은 매장을 하루에 여러 번 제보하지 않도록 무작위 설치 ID 를 만듭니다. 제보와 함께 보내지만 사용자와 연결되지 않습니다."),
  ("어린이", "이 앱은 어린이를 대상으로 하지 않으며 누구의 개인정보도 모으지 않습니다."),
  ("변경과 문의", "방침이 바뀌면 이 페이지를 새 날짜로 고칩니다. 문의는 GitHub 이슈로 남겨 주세요."),
 ],
 support_title="지원",
 support_lead="가이드나 요금에서 틀린 곳을 찾았거나 도움이 필요하면 GitHub 에 알려 주세요. 앱에는 계정 정보가 필요 없습니다.",
 faq=[
  ("정보는 공식인가요?", "가이드 항목마다 출처와 마지막 확인 날짜를 보여 줍니다. 가격과 규칙은 바뀌니 믿고 쓰기 전에 출처를 확인하세요."),
  ("택시 요금은 어떻게 계산하나요?", "서울시 공식 중형택시 요금표의 기본요금, 거리·시간 요금, 심야 할증, 시외 할증으로 계산합니다. 실제 요금은 교통에 따라 달라서 범위로 보여 줍니다."),
  ("왜 위치를 쓰나요?", "지도와 택시 미터 계산에만 씁니다. 저장하거나 공유하지 않습니다."),
  ("체크리스트를 되돌리려면?", "완료한 항목을 오른쪽으로 밀면 되돌립니다. 나라나 카드를 바꾸려면 준비 탭 위의 변경을 누르세요."),
 ],
 contact="GitHub 로 문의하기", updated="마지막 수정",
),
"ja": dict(
 tagline="韓国で払う前に、わかる。",
 lead="Pay Ready は、韓国を訪れる旅行者が支払いの前に、自分のカードや決済アプリが使えるか、タクシー料金はいくらが適正かを確認できるアプリです。",
 features=[
  ("あなた向けのチェックリスト", "国とカードを選ぶと、到着日、地下鉄、KTX、デリバリー、タクシー、免税、現金まで、やることを金額と手順で表示します。右にスワイプで完了。"),
  ("カードOKマップ", "お店ごとに使える支払い方法を確認し、支払い後にワンタップで報告できます。"),
  ("適正なタクシー料金", "地図で目的地を選ぶと、深夜割増も含めた適正料金の幅を表示。乗車中は実際の距離と時間からメーターの目安を出します。"),
  ("オフラインでも、個人情報なしで", "アカウントも韓国の電話番号も不要。ガイドは電波がなくても見られます。"),
 ],
 nav_home="ホーム", nav_privacy="プライバシー", nav_support="サポート",
 privacy_title="プライバシーポリシー",
 privacy=[
  ("概要", "Pay Ready にはアカウントがなく、個人情報を収集しません。チェックリスト、プロフィール、乗車履歴は端末内にのみ保存されます。自分で送った支払いの報告だけが、匿名でほかの旅行者と共有されます。"),
  ("端末内にのみ保存するもの", "国とカードの種類、完了した項目、タクシーの乗車履歴は iPhone にのみ保存され、アプリを削除すると消えます。"),
  ("支払いの報告", "お店で「使えた」「だめだった」をタップすると、ほかの旅行者も見られるよう、アプリの公開 iCloud データベース（Apple CloudKit）に保存されます。報告に含まれるのは、お店、支払い方法、結果、1枚目のカードの種類、時刻、ランダムなインストール ID だけです。名前、メールアドレス、位置情報は含みません。送信には iCloud へのサインインが必要ですが、Apple アカウントが私たちやほかの利用者に共有されることはありません。地図には直近30日の報告だけを表示します。"),
  ("位置情報", "位置情報は、地図の利用中、タクシーのルート検索中、自分で開始した乗車中にのみ、現在地の表示とメーターの計算に使います。保存や送信はせず、乗車中以外にバックグラウンドで追跡することはありません。"),
  ("アプリが利用するサービス", "場所の検索とルートは Apple マップを使い、Apple のプライバシーポリシーに従います。料金を自国通貨で表示するため frankfurter.dev に為替レートを問い合わせますが、送るのは通貨コードだけです。"),
  ("匿名 ID", "同じ端末が同じお店を1日に何度も報告しないよう、ランダムなインストール ID を作ります。報告と一緒に送られますが、利用者とは結びつきません。"),
  ("お子さま", "本アプリはお子さま向けではなく、誰の個人情報も収集しません。"),
  ("変更とお問い合わせ", "ポリシーを変更した場合は、このページを新しい日付で更新します。お問い合わせは GitHub の Issue へ。"),
 ],
 support_title="サポート",
 support_lead="ガイドや料金の誤りを見つけたとき、困ったときは GitHub でお知らせください。アプリにアカウント情報は必要ありません。",
 faq=[
  ("情報は公式のものですか?", "各ガイド項目に出典と最終確認日を表示しています。料金やルールは変わるので、頼る前に出典を確認してください。"),
  ("タクシー料金はどう計算していますか?", "ソウル市の公式な一般タクシー料金表(基本料金、距離・時間料金、深夜割増、市外割増)で計算します。実際の料金は道路状況で変わるため、幅で表示します。"),
  ("なぜ位置情報を使うのですか?", "地図とタクシーのメーター計算のためだけです。保存も共有もしません。"),
  ("チェックリストを元に戻すには?", "完了した項目を右にスワイプすると戻せます。国やカードを変えるときは「準備」タブ上部の「変更」をタップ。"),
 ],
 contact="GitHub でお問い合わせ", updated="最終更新",
),
"zh-Hans": dict(
 tagline="在韩国付款前，先心里有数。",
 lead="Pay Ready 帮助来韩国的游客在付款前确认：自己的卡或支付 App 能不能用，出租车多少钱才算合理。",
 features=[
  ("为你定制的清单", "选好国家和卡，就能看到抵达当天、地铁、KTX、外卖、出租车、退税和现金要做的事，附价格和步骤。向右滑动即可完成。"),
  ("刷卡地图", "查看每家店支持哪些支付方式，付款后一键反馈。"),
  ("合理车费", "在地图上选目的地，即可看到包含夜间加价的合理车费范围。乘车时按实际距离和时间估算计价器金额。"),
  ("离线可用，不收集个人信息", "无需账号，也不需要韩国手机号。没有信号也能看指南。"),
 ],
 nav_home="首页", nav_privacy="隐私", nav_support="支持",
 privacy_title="隐私政策",
 privacy=[
  ("概要", "Pay Ready 没有账号，不收集个人信息。清单、个人设置和乘车记录只保存在你的设备上。只有你主动提交的支付反馈会匿名分享给其他游客。"),
  ("只保存在设备上的内容", "国家和卡的种类、已完成的项目和出租车乘车记录只保存在你的 iPhone 上，删除 App 即一并删除。"),
  ("支付反馈", "在店里点“可以用”或“不行”后，反馈会存到 App 的公共 iCloud 数据库（Apple CloudKit），让其他游客也能看到。反馈只包含店铺、支付方式、结果、你的第一张卡的种类、时间和一个随机安装 ID，不含姓名、邮箱或位置。提交需要登录 iCloud，但你的 Apple 账户不会分享给我们或其他用户。地图只显示最近 30 天的反馈。"),
  ("位置", "只有在使用地图、查询出租车路线或你主动开始乘车时，才用位置显示你在哪里并估算计价器金额。位置不会被保存或发送给我们，乘车以外也不会在后台追踪。"),
  ("App 使用的服务", "地点搜索和路线使用 Apple 地图，遵循 Apple 的隐私政策。为了用你的货币显示车费，App 会向 frankfurter.dev 查询汇率，只发送货币代码。"),
  ("匿名 ID", "为防止同一台设备一天内多次反馈同一家店，App 会生成一个随机安装 ID。它会随反馈一起发送，但与你本人无关。"),
  ("儿童", "本 App 不面向儿童，也不收集任何人的个人信息。"),
  ("变更与联系", "政策如有变更，会在本页更新日期。如有问题，请在 GitHub 提交 Issue。"),
 ],
 support_title="支持",
 support_lead="发现指南或车费有误，或需要帮助？请在 GitHub 告诉我们。App 不需要任何账号信息。",
 faq=[
  ("信息是官方的吗？", "每个指南项目都会显示来源和最后核实日期。价格和规定会变，使用前请查看来源。"),
  ("出租车车费怎么算？", "按首尔市官方普通出租车收费标准计算：起步价、距离和时间计费、夜间加价和出城加价。实际车费随路况变化，所以显示为一个范围。"),
  ("为什么要用我的位置？", "只用于地图和出租车计价估算，不会保存或分享。"),
  ("怎样撤销已完成的项目？", "在已完成的项目上向右滑动即可撤销。要更改国家或卡，请点“准备”页顶部的“更改”。"),
 ],
 contact="在 GitHub 联系我们", updated="最后更新",
),
}

CSS = """*{box-sizing:border-box}body{margin:0;font:18px/1.6 -apple-system,BlinkMacSystemFont,"Helvetica Neue","Hiragino Sans","PingFang SC","Apple SD Gothic Neo",sans-serif;color:#111;background:#fff}
@media(prefers-color-scheme:dark){body{color:#f2f2f2;background:#000}.card{background:#1c1c1e!important}a{color:#4da3ff}}
main,header,footer{max-width:720px;margin:0 auto;padding:0 20px}header{display:flex;flex-wrap:wrap;gap:12px;align-items:center;justify-content:space-between;padding-top:24px}
.brand{display:flex;gap:10px;align-items:center;font-weight:700;font-size:20px;text-decoration:none;color:inherit}.brand img{width:36px;height:36px;border-radius:9px}
nav a{margin-left:14px;text-decoration:none}h1{font-size:40px;line-height:1.2;margin:48px 0 12px}h2{font-size:22px;margin:32px 0 8px}
.lead{font-size:20px;opacity:.8}.card{background:#f2f2f7;border-radius:18px;padding:20px 22px;margin:14px 0}.card h2{margin:0 0 6px}
a{color:#0a66d8}.langs{font-size:15px;opacity:.85}.langs a{margin-right:12px}footer{padding:40px 20px;font-size:15px;opacity:.7}"""

def page(lang, kind, title, body):
    _, _, prefix = next(l for l in LANGS if l[0]==lang)
    up = "../" if prefix else ""
    t = T[lang]
    def href(l, k):
        p = next(x for x in LANGS if x[0]==l)[2]
        return f"{up}{p}{k}.html"
    alts = "\n".join(f'<link rel="alternate" hreflang="{l}" href="https://m1zz.github.io/korea-pay-ready/{p}{kind}.html">' for l,_,p in LANGS)
    langs = " ".join(f'<a href="{href(l,kind)}" lang="{l}">{name}</a>' for l,name,_ in LANGS if l!=lang)
    return f"""<!DOCTYPE html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)} · Pay Ready</title>
{alts}
<link rel="stylesheet" href="{up}style.css">
</head>
<body>
<header>
<a class="brand" href="{href(lang,'index')}"><img src="{up}icon.png" alt="">Pay Ready</a>
<nav><a href="{href(lang,'index')}">{t['nav_home']}</a><a href="{href(lang,'privacy')}">{t['nav_privacy']}</a><a href="{href(lang,'support')}">{t['nav_support']}</a></nav>
</header>
<main>
{body}
</main>
<footer><p class="langs">{langs}</p><p>© 2026 Pay Ready</p></footer>
</body>
</html>
"""

for lang, _, prefix in LANGS:
    t = T[lang]; d = os.path.join(ROOT, prefix); os.makedirs(d, exist_ok=True)
    feats = "\n".join(f'<section class="card"><h2>{html.escape(a)}</h2><p>{html.escape(b)}</p></section>' for a,b in t["features"])
    index = f'<h1>{html.escape(t["tagline"])}</h1>\n<p class="lead">{html.escape(t["lead"])}</p>\n{feats}'
    priv = f'<h1>{t["privacy_title"]}</h1>\n<p>{t["updated"]}: {UPDATED}</p>\n' + "\n".join(f'<h2>{html.escape(a)}</h2><p>{html.escape(b)}</p>' for a,b in t["privacy"]) + f'\n<p><a href="{ISSUES}">{t["contact"]}</a></p>'
    sup = f'<h1>{t["support_title"]}</h1>\n<p class="lead">{html.escape(t["support_lead"])}</p>\n<p><a href="{ISSUES}">{t["contact"]}</a></p>\n' + "\n".join(f'<section class="card"><h2>{html.escape(a)}</h2><p>{html.escape(b)}</p></section>' for a,b in t["faq"])
    for kind, title, body in (("index", "Pay Ready", index), ("privacy", t["privacy_title"], priv), ("support", t["support_title"], sup)):
        open(os.path.join(d, f"{kind}.html"), "w").write(page(lang, kind, title, body))
open(os.path.join(ROOT, "style.css"), "w").write(CSS + "\n")
open(os.path.join(ROOT, ".nojekyll"), "w").write("")
print("ok")
