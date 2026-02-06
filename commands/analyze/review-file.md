---
description: Tek dosyayi senior developer gozuyle detayli review et
allowed-tools: Read, Grep, Glob
model: opus
argument-hint: [dosya-yolu]
---

@$1 dosyasini senior developer gozuyle detayli review et.

Dosya hakkinda baglamsal bilgi topla:
!`git log --oneline -5 -- $1 2>/dev/null`

## Review Kontrol Listesi

### 1. Mimari
- Single Responsibility prensibi uygulanmis mi
- Dogru katmanda mi (component/hook/action/lib)
- Bagimliliklar mantikli mi

### 2. TypeScript
- Tip guvenligi saglanmis mi
- Generic kullanimi uygun mu
- any/unknown kullanimi
- Type inference mi yoksa explicit type mi (hangisi uygun)

### 3. React (component dosyasiysa)
- Hook kurallari (rules of hooks)
- Re-render optimizasyonu (memo, useCallback, useMemo)
- key prop kullanimi
- Server vs Client component karari dogru mu
- Effect cleanup yapilmis mi

### 4. Performans
- Gereksiz render var mi
- Lazy loading uygulanmis mi (gerekliyse)
- Memoization dogru kullanilmis mi
- N+1 query problemi var mi (DB islemlerinde)

### 5. Guvenlik
- XSS riski (dangerouslySetInnerHTML, user input render)
- Injection riski (SQL, command)
- Data sanitization
- Auth/authorization kontrolleri

### 6. Erisebilirlik (component dosyasiysa)
- Semantic HTML kullanilmis mi
- ARIA attribute'lari
- Keyboard navigation
- Focus management

### 7. Test Edilebilirlik
- Pure function'lar ayrilmis mi
- Dependency injection mumkun mu
- Mock'lanabilir mi

## Rapor Formati

Her bulgu icin:
```
[KRITIK/UYARI/ONERI] Satir X-Y
Mevcut: <mevcut kod>
Sorun: <aciklama>
Onerilen: <duzeltilmis kod>
```

Genel Puan: X/10
Ozet: Dosyanin guclu yanlari ve iyilestirme alanlari (3-5 cumle)
