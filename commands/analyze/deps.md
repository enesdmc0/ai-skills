---
description: Bagimlilik analizi ve guvenlik kontrolu
allowed-tools: Read, Bash(pnpm:*), Bash(npm:*), Bash(npx:*)
model: sonnet
---

Projedeki bagimliliklari analiz et.

@package.json

Bilgi topla:
!`pnpm audit --json 2>/dev/null | head -100`
!`pnpm outdated 2>/dev/null`
!`du -sh node_modules/ 2>/dev/null`

## Analiz Kategorileri

### 1. Guvenlik Aciklari
- Kritik (immediate action)
- Yuksek (plan update)
- Orta/Dusuk (bilgi amacli)

### 2. Guncellik Durumu
- Major update gereken paketler (breaking change riski)
- Minor/Patch update gereken paketler (guvenle guncellenebilir)

### 3. Bundle Size Etkisi
- En buyuk paketler
- Alternatif onerileri (ornek: moment.js -> date-fns, lodash -> lodash-es)

### 4. Kullanilmayan Paketler
- package.json'da olup kodda import edilmeyen paketler

## Rapor Formati

Her paket icin:
| Paket | Mevcut | Son | Tur | Risk | Aksiyon |
|-------|--------|-----|-----|------|---------|

Sonuc:
- Hemen guncelle (guvenlik)
- Planli guncelle (major)
- Guvenle guncelle (minor/patch)
- Kaldir (kullanilmiyor)
