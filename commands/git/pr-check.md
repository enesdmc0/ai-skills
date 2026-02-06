---
description: Commit/PR oncesi kapsamli kod kontrolu
allowed-tools: Read, Glob, Grep, Bash(git:*), Bash(pnpm:*), Bash(npm:*)
model: sonnet
---

PR/Commit oncesi kalite kontrolu yap.

Degisen dosyalari bul:
!`git diff --name-only`
!`git diff --cached --name-only`

Branch bilgisi:
!`git branch --show-current`
!`git log --oneline -3`

Her degisen dosyayi oku ve su kontrolleri yap:

## Kontrol Listesi

### 1. TypeScript Kalitesi
- [ ] `any` tipi kullanilmis mi
- [ ] `// @ts-ignore` var mi
- [ ] Eksik tip tanimi var mi
- [ ] Unused import var mi

### 2. React & Next.js
- [ ] Gereksiz "use client" var mi
- [ ] useEffect icerisinde veri cekme var mi
- [ ] key={index} kullanilmis mi
- [ ] Eksik dependency array var mi (useEffect, useCallback, useMemo)

### 3. Guvenlik
- [ ] Hardcoded secret/API key var mi
- [ ] XSS riski var mi (dangerouslySetInnerHTML)
- [ ] SQL injection riski var mi
- [ ] .env dosyasi commit'lenmis mi

### 4. Performans
- [ ] Gereksiz re-render riski var mi
- [ ] Buyuk bundle import var mi (lodash yerine lodash/specific)
- [ ] Image component kullanilmis mi (next/image)
- [ ] console.log kalmis mi

### 5. Kod Standartlari
- [ ] Naming convention uygun mu (camelCase, PascalCase)
- [ ] Dosya yerlesimi dogru mu
- [ ] Magic number var mi (const ile tanimla)
- [ ] TODO/FIXME/HACK yorumu var mi

## Rapor Formati

Her bulgu icin:
- Dosya:satir
- Onem derecesi: KRITIK / UYARI / ONERI
- Aciklama
- Onerilen duzeltme

Sonuc ozeti:
- Toplam bulgu sayisi (kategori bazli)
- Commit'e hazir mi: EVET / HAYIR (sebep)
