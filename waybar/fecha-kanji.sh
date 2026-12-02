#!/usr/bin/env bash
# Fecha al estilo japonés para la barra: 12月2日（水）
dias=(日 月 火 水 木 金 土)
printf '%s（%s）\n' "$(date +%-m月%-d日)" "${dias[$(date +%w)]}"
