#!/bin/bash
# duyuru.sh — duyurular.txt dosyasından kar ve ışıltılı parçacık ağaçlı kulüp sayfasını üretir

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
      background: radial-gradient(circle at 50% 0%, #132844 0%, #0a1424 55%, #070d18 100%);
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
    .agac-canvas {
      position: fixed;
      bottom: 8px;
      width: 280px;
      height: 390px;
      opacity: 0.48;
      pointer-events: none;
      z-index: 0;
    }
    #agac-sol { left: 10px; }
    #agac-sag { right: 10px; transform: scaleX(-1); }
    @media (max-width: 1020px) {
      .agac-canvas { display: none; }
    }
    .kapsayici {
      width: 100%;
      max-width: 720px;
      position: relative;
      z-index: 1;
    }
    header {
      background: rgba(12, 22, 38, 0.68);
      backdrop-filter: blur(12px);
      -webkit-backdrop-filter: blur(12px);
      border: 1px solid rgba(251, 191, 36, 0.28);
      border-radius: 20px;
      padding: 30px 28px;
      margin-bottom: 22px;
      box-shadow: 0 20px 50px rgba(0, 0, 0, 0.45);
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
      background: rgba(16, 185, 129, 0.18);
      border: 1px solid rgba(52, 211, 153, 0.38);
      color: #6ee7b7;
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
      background: rgba(12, 22, 38, 0.62);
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
      background: rgba(12, 22, 38, 0.58);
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
  <canvas id="agac-sol" class="agac-canvas" width="280" height="390"></canvas>
  <canvas id="agac-sag" class="agac-canvas" width="280" height="390"></canvas>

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
HTML

cat << 'HTMLJS' >> "$SAYFA"
  <script>
    (function () {
      // Sakin kar yağışı
      var karCanvas = document.getElementById('kar');
      var kctx = karCanvas.getContext('2d');
      var kw, kh;
      var taneler = [];

      function karBoyutla() {
        kw = karCanvas.width = window.innerWidth;
        kh = karCanvas.height = window.innerHeight;
      }
      karBoyutla();
      window.addEventListener('resize', karBoyutla);

      for (var i = 0; i < 48; i++) {
        taneler.push({
          x: Math.random() * kw,
          y: Math.random() * kh,
          r: Math.random() * 2.1 + 0.7,
          vy: Math.random() * 0.5 + 0.22,
          vx: (Math.random() - 0.5) * 0.25,
          a: Math.random() * 0.45 + 0.2
        });
      }

      // Parçacıklı, ışıltılı spiral yılbaşı ağacı oluşturucu
      function agacOlustur(id, faz) {
        var c = document.getElementById(id);
        var ctx = c.getContext('2d');
        var w = c.width;
        var h = c.height;
        var cx = w / 2;

        var yaprakRenkleri = ['#065f46', '#047857', '#059669', '#10b981', '#16a34a', '#22c55e', '#34d399', '#6ee7b7'];
        var yapraklar = [];

        // 5 katmanlı dolgun çam silüeti
        var katmanSayisi = 5;
        for (var k = 0; k < katmanSayisi; k++) {
          var ustY = 58 + k * 46;
          var altY = 128 + k * 54;
          var genislik = 36 + k * 25;
          var adet = 110 + k * 45;

          for (var j = 0; j < adet; j++) {
            var u = Math.pow(Math.random(), 0.72);
            var y = ustY + u * (altY - ustY);
            var dalDalga = Math.sin(u * Math.PI) * 5;
            var maxX = u * (genislik + dalDalga);
            var x = cx + (Math.random() * 2 - 1) * maxX;
            var kenar = Math.abs(x - cx) / (maxX + 1);
            var renkIndex = Math.min(
              yaprakRenkleri.length - 1,
              Math.floor((0.35 + kenar * 0.65) * Math.random() * yaprakRenkleri.length)
            );
            yapraklar.push({
              x: x,
              y: y + Math.abs(x - cx) * 0.08,
              r: Math.random() * 1.9 + 0.9,
              renk: yaprakRenkleri[renkIndex],
              faz: Math.random() * Math.PI * 2,
              hiz: 0.015 + Math.random() * 0.025,
              parlak: Math.random() < 0.06
            });
          }
        }

        // Spiral yıldız tozu şeridi
        var spiral = [];
        for (var s = 0; s < 110; s++) {
          var p = s / 110;
          spiral.push({
            p: p,
            aci: p * Math.PI * 7 + faz,
            sapma: (Math.random() - 0.5) * 10,
            r: Math.random() * 1.7 + 0.6,
            faz: Math.random() * Math.PI * 2
          });
        }

        return { c: c, ctx: ctx, w: w, h: h, cx: cx, yapraklar: yapraklar, spiral: spiral, faz: faz };
      }

      function yildizCiz(ctx, cx, cy, disR, icR, t) {
        var nabiz = 1 + Math.sin(t * 2.2) * 0.08;
        ctx.save();
        ctx.translate(cx, cy);
        ctx.scale(nabiz, nabiz);
        ctx.shadowColor = '#fbbf24';
        ctx.shadowBlur = 18;
        ctx.beginPath();
        for (var i = 0; i < 10; i++) {
          var aci = -Math.PI / 2 + i * Math.PI / 5;
          var r = i % 2 === 0 ? disR : icR;
          var px = Math.cos(aci) * r;
          var py = Math.sin(aci) * r;
          if (i === 0) ctx.moveTo(px, py);
          else ctx.lineTo(px, py);
        }
        ctx.closePath();
        ctx.fillStyle = '#fde68a';
        ctx.fill();
        ctx.restore();
      }

      function agacCiz(agac, t) {
        var ctx = agac.ctx;
        ctx.clearRect(0, 0, agac.w, agac.h);

        // Gövde
        ctx.fillStyle = '#452c1e';
        ctx.fillRect(agac.cx - 11, 336, 22, 42);

        // Yeşil parçacık yapraklar
        for (var i = 0; i < agac.yapraklar.length; i++) {
          var yk = agac.yapraklar[i];
          var isilti = 0.55 + 0.45 * Math.sin(t * (1.2 + yk.hiz * 30) + yk.faz);
          ctx.globalAlpha = yk.parlak ? 0.5 + 0.5 * isilti : 0.72 + 0.28 * isilti;
          ctx.fillStyle = yk.parlak ? '#dcfce7' : yk.renk;
          ctx.beginPath();
          ctx.arc(yk.x, yk.y, yk.parlak ? yk.r + 0.7 : yk.r, 0, Math.PI * 2);
          ctx.fill();
        }

        // Dönen altın/beyaz spiral yıldız tozu
        for (var s = 0; s < agac.spiral.length; s++) {
          var sp = agac.spiral[s];
          var y = 340 - sp.p * 278;
          var gen = (1 - sp.p) * 116 + 8;
          var aci = sp.aci + t * 0.45;
          var onArka = Math.sin(aci);
          if (onArka > -0.25) {
            var x = agac.cx + Math.cos(aci) * gen + sp.sapma * 0.4;
            var alpha = (0.35 + 0.65 * Math.max(0, onArka)) * (0.6 + 0.4 * Math.sin(t * 3 + sp.faz));
            ctx.globalAlpha = alpha;
            ctx.fillStyle = s % 3 === 0 ? '#ffffff' : '#fde68a';
            ctx.beginPath();
            ctx.arc(x, y + sp.sapma * 0.3, sp.r, 0, Math.PI * 2);
            ctx.fill();
          }
        }

        ctx.globalAlpha = 1;
        yildizCiz(ctx, agac.cx, 48, 17, 7.5, t + agac.faz);
      }

      var solAgac = agacOlustur('agac-sol', 0);
      var sagAgac = agacOlustur('agac-sag', 1.8);

      var baslangic = Date.now();
      function dongu() {
        var t = (Date.now() - baslangic) / 1000;

        kctx.clearRect(0, 0, kw, kh);
        for (var i = 0; i < taneler.length; i++) {
          var tn = taneler[i];
          kctx.beginPath();
          kctx.arc(tn.x, tn.y, tn.r, 0, Math.PI * 2);
          kctx.fillStyle = 'rgba(226, 232, 240, ' + tn.a + ')';
          kctx.fill();
          tn.y += tn.vy;
          tn.x += tn.vx + Math.sin(tn.y * 0.01) * 0.14;
          if (tn.y > kh + 5) { tn.y = -5; tn.x = Math.random() * kw; }
          if (tn.x > kw + 5) tn.x = -5;
          if (tn.x < -5) tn.x = kw + 5;
        }

        agacCiz(solAgac, t);
        agacCiz(sagAgac, t);
        requestAnimationFrame(dongu);
      }
      dongu();
    })();
  </script>
</body>
</html>
HTMLJS
