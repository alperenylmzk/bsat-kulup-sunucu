#!/bin/bash
# duyuru.sh — duyurular.txt dosyasından sakin kar/Christmas temalı kulüp sayfasını üretir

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
      background: radial-gradient(circle at 50% 0%, #132338 0%, #090e17 55%, #070b12 100%);
      color: #e2e8f0;
      min-height: 100vh;
      display: flex;
      justify-content: center;
      padding: 48px 16px;
      position: relative;
      overflow-x: hidden;
    }
    #kar {
      position: fixed;
      inset: 0;
      width: 100%;
      height: 100%;
      pointer-events: none;
      z-index: 0;
    }
    .kapsayici {
      width: 100%;
      max-width: 720px;
      position: relative;
      z-index: 1;
    }
    header {
      background: rgba(15, 23, 42, 0.65);
      backdrop-filter: blur(12px);
      -webkit-backdrop-filter: blur(12px);
      border: 1px solid rgba(251, 191, 36, 0.25);
      border-radius: 20px;
      padding: 30px 28px;
      margin-bottom: 22px;
      box-shadow: 0 20px 50px rgba(0, 0, 0, 0.45);
    }
    .ust-etiket {
      display: inline-block;
      font-size: 0.78rem;
      letter-spacing: 0.08em;
      text-transform: uppercase;
      color: #fbbf24;
      margin-bottom: 10px;
      font-weight: 600;
    }
    h1 {
      font-size: 1.85rem;
      font-weight: 650;
      color: #f8fafc;
      letter-spacing: -0.02em;
      margin-bottom: 12px;
    }
    .meta {
      display: flex;
      flex-wrap: wrap;
      align-items: center;
      gap: 12px;
      font-size: 0.88rem;
      color: #94a3b8;
    }
    .rozet {
      background: rgba(22, 101, 52, 0.35);
      border: 1px solid rgba(74, 222, 128, 0.35);
      color: #86efac;
      padding: 4px 12px;
      border-radius: 999px;
      font-weight: 600;
    }
    .liste {
      display: flex;
      flex-direction: column;
      gap: 12px;
    }
    .kart {
      background: rgba(15, 23, 42, 0.6);
      backdrop-filter: blur(10px);
      -webkit-backdrop-filter: blur(10px);
      border: 1px solid rgba(148, 163, 184, 0.16);
      border-left: 3px solid #fbbf24;
      border-radius: 14px;
      padding: 16px 20px;
      display: flex;
      align-items: center;
      gap: 16px;
      transition: transform 0.25s ease, border-color 0.25s ease;
    }
    .kart:hover {
      transform: translateY(-2px);
      border-color: rgba(251, 191, 36, 0.45);
    }
    .tarih {
      background: rgba(251, 191, 36, 0.12);
      border: 1px solid rgba(251, 191, 36, 0.25);
      color: #fde68a;
      padding: 6px 12px;
      border-radius: 10px;
      font-weight: 600;
      font-size: 0.88rem;
      white-space: nowrap;
    }
    .baslik {
      font-size: 1.03rem;
      color: #f1f5f9;
      line-height: 1.4;
    }
    footer {
      margin-top: 24px;
      padding: 14px 18px;
      background: rgba(15, 23, 42, 0.55);
      backdrop-filter: blur(10px);
      border: 1px solid rgba(148, 163, 184, 0.14);
      border-radius: 14px;
      font-size: 0.83rem;
      color: #94a3b8;
      display: flex;
      flex-wrap: wrap;
      justify-content: space-between;
      gap: 8px;
    }
  </style>
</head>
<body>
  <canvas id="kar"></canvas>
  <div class="kapsayici">
    <header>
      <div class="ust-etiket">❄ Kış Dönemi · Bilişim Kulübü</div>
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
  <script>
    (function () {
      var canvas = document.getElementById('kar');
      var ctx = canvas.getContext('2d');
      var w, h;
      var taneler = [];
      var adet = 42;

      function boyutla() {
        w = canvas.width = window.innerWidth;
        h = canvas.height = window.innerHeight;
      }
      boyutla();
      window.addEventListener('resize', boyutla);

      for (var i = 0; i < adet; i++) {
        taneler.push({
          x: Math.random() * w,
          y: Math.random() * h,
          r: Math.random() * 2.2 + 0.8,
          vy: Math.random() * 0.55 + 0.25,
          vx: (Math.random() - 0.5) * 0.3,
          a: Math.random() * 0.45 + 0.2
        });
      }

      function ciz() {
        ctx.clearRect(0, 0, w, h);
        for (var i = 0; i < adet; i++) {
          var t = taneler[i];
          ctx.beginPath();
          ctx.arc(t.x, t.y, t.r, 0, Math.PI * 2);
          ctx.fillStyle = 'rgba(226, 232, 240, ' + t.a + ')';
          ctx.fill();
          t.y += t.vy;
          t.x += t.vx + Math.sin(t.y * 0.01) * 0.15;
          if (t.y > h + 5) { t.y = -5; t.x = Math.random() * w; }
          if (t.x > w + 5) t.x = -5;
          if (t.x < -5) t.x = w + 5;
        }
        requestAnimationFrame(ciz);
      }
      ciz();
    })();
  </script>
</body>
</html>
HTML
