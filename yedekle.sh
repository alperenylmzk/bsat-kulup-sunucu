#!/bin/bash
# yedekle.sh — /srv/kulup klasörünü günlük yedekler, 7 günden eski arşivleri siler

HEDEF="$HOME/yedek"
mkdir -p "$HEDEF"
tar -czf "$HEDEF/kulup-$(date +%F).tar.gz" /srv/kulup
find "$HEDEF" -name "kulup-*.tar.gz" -mtime +7 -delete
