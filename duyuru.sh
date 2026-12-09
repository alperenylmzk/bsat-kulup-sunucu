#!/bin/bash
# duyuru.sh — duyurular.txt dosyasından modern kulüp sayfasını üretir

KAYNAK="$HOME/kulup-sunucu/duyurular.txt"
SAYFA="/srv/kulup/index.html"

SAYI=$(cat "$KAYNAK" | wc -l)
ZAMAN=$(date "+%d.%m.%Y %H:%M:%S")
UPTIME=$(uptime -p | sed 's/^up //')
DISK=$(df -h / | awk 'NR==2 {print $5 " dolu (" $3 " / " $2 ")"}')

cat << HTML > "$SAYFA"
<!DOCTYPE html>
<html lang="tr">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Bilişim Kulübü Duyuruları</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body {
      font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif;
      background: #0f172a;
      color: #e2e8f0;
      min-height: 100vh;
      display: flex;
      justify-content: center;
      padding: 40px 16px;
    }
    .kapsayici { width: 100%; max-width: 720px; }
    header {
      background: linear-gradient(135deg, #1e293b, #0f172a);
      border: 1px solid #334155;
      border-radius: 16px;
      padding: 28px;
      margin-bottom: 20px;
    }
    h1 { font-size: 1.75rem; color: #f8fafc; margin-bottom: 10px; }
    .meta { display: flex; flex-wrap: wrap; gap: 10px; font-size: 0.9rem; color: #94a3b8; }
    .rozet {
      background: #1e293b;
      border: 1px solid #38bdf8;
      color: #38bdf8;
      padding: 4px 10px;
      border-radius: 999px;
      font-weight: 600;
    }
    .liste { display: flex; flex-direction: column; gap: 12px; }
    .kart {
      background: #1e293b;
      border: 1px solid #334155;
      border-left: 4px solid #38bdf8;
      border-radius: 12px;
      padding: 16px 20px;
      display: flex;
      align-items: center;
      gap: 16px;
    }
    .tarih {
      background: #0f172a;
      color: #38bdf8;
      padding: 6px 12px;
      border-radius: 8px;
      font-weight: 600;
      font-size: 0.9rem;
      white-space: nowrap;
    }
    .baslik { font-size: 1.05rem; color: #f1f5f9; }
    footer {
      margin-top: 24px;
      padding: 14px 18px;
      background: #1e293b;
      border: 1px solid #334155;
      border-radius: 12px;
      font-size: 0.85rem;
      color: #94a3b8;
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      gap: 8px;
    }
  </style>
</head>
<body>
  <div class="kapsayici">
    <header>
      <h1>Bilişim Kulübü Duyuruları</h1>
      <div class="meta">
        <span class="rozet">$SAYI Duyuru</span>
        <span>Son güncelleme: $ZAMAN</span>
      </div>
    </header>
    <div class="liste">
HTML

while read -r SATIR; do
    [ -z "$SATIR" ] && continue
    case "$SATIR" in
        *:*)
            TARIH="${SATIR%%:*}"
            BASLIK="${SATIR#*: }"
            ;;
        *)
            TARIH="Duyuru"
            BASLIK="$SATIR"
            ;;
    esac
    echo "      <div class='kart'><span class='tarih'>$TARIH</span><span class='baslik'>$BASLIK</span></div>" >> "$SAYFA"
done < "$KAYNAK"

cat << HTML >> "$SAYFA"
    </div>
    <footer>
      <span>Sunucu: Nginx (Port 8006)</span>
      <span>Çalışma süresi: $UPTIME</span>
      <span>Disk: $DISK</span>
    </footer>
  </div>
</body>
</html>
HTML
