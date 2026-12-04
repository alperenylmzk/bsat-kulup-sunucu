# Bilişim Kulübü Duyuru Sunucusu

- **Ad Soyad:** Alperen Yılmaz
- **Port:** 8006

## Yapılan Adımlar

- **Adım 0 — Depo Kurulumu:** GitHub üzerinde `bsat-kulup-sunucu` adında herkese açık depo oluşturuldu, SSH anahtarı eklendi ve depo WSL Ubuntu ortamına klonlandı.
- **Adım 1 — Makineyi Tanıma:** `free`, `df`, `nproc` ve `ip` komutlarıyla sistemin RAM, disk, çekirdek sayısı ve ağ arayüzü bilgileri incelenip `kanitlar/1-makine.txt` dosyasına kaydedildi.
- **Adım 2 — Kulüp Klasörü:** `kulup` grubu oluşturulup kullanıcı gruba eklendi, `/srv/kulup` dizini oluşturulup sahiplik ve `775` (`drwxrwxr-x`) izinleri ayarlandı.
- **Adım 3 — Web Sunucusu:** Nginx kuruldu, varsayılan site ayarında port `8006` ve kök dizin `/srv/kulup` olarak güncellenip `nginx -t` ile doğrulandı, servis başlatılıp açılışa eklendi.
- **Adım 4 — Duyuru Betiği ve Cron:** `duyurular.txt` dosyasından HTML sayfası üreten `duyuru.sh` betiği tamamlanıp çalıştırma izni verildi ve `crontab` ile 5 dakikada bir otomatik çalışacak şekilde ayarlandı.
- **Adım 5 — Ağdan Kontrol:** `ss` ve `grep` ile `8006` portunun dinlendiği görüldü, `curl -I` ile `HTTP/1.1 200 OK` yanıtı doğrulandı ve tarayıcıdan sayfa açıldı.
- **Adım 6 — Günlükler:** `journalctl` ile Nginx servis günlüğünün ve `tail` ile `/var/log/nginx/access.log` erişim günlüğünün son 5 satırı alınıp incelendi.
- **Adım 7 — Yedekleme:** `~/yedek` klasörü oluşturularak `/srv/kulup` dizini tarihli `.tar.gz` arşivi olarak yedeklendi ve içeriği listelendi.

## Yapay Zekâ Kullanımı

Adımların uygulanması sırasında komutların kullanım mantığını öğrenmek, WSL kurulum adımlarını takip etmek ve komut çıktılarını doğrulamak için yapay zekâdan rehberlik alındı.
