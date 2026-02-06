---
description: Custom React hook olustur
allowed-tools: Read, Write, Edit, Glob
model: sonnet
argument-hint: [hook-adi]
---

"$ARGUMENTS" adinda custom React hook olustur.

Mevcut hook'lara bak:
!`ls src/hooks/ 2>/dev/null`

Kurallar:

1. DOSYA KONUMU: src/hooks/$ARGUMENTS.ts (veya .tsx JSX donuyorsa)

2. ISIMLENDIRME: use ile baslamali (useDebounce, useLocalStorage, vb.)

3. YAPI:
   ```typescript
   import { useState, useEffect, useCallback } from "react"

   type UseHookNameOptions = {
     // hook parametreleri
   }

   type UseHookNameReturn = {
     // donus tipi
   }

   export const useHookName = (options: UseHookNameOptions): UseHookNameReturn => {
     // implementasyon
   }
   ```

4. KURALLAR:
   - TypeScript strict tipler kullan
   - Return tipini acikca tanimla
   - Cleanup fonksiyonu unutma (useEffect icinde)
   - useCallback/useMemo gereksiz re-render onlemek icin
   - SSR uyumlulugu: typeof window !== "undefined" kontrolu gerekiyorsa
   - Generic tip destegi (mumkunse)

5. CIKTI:
   - Hook dosyasi
   - JSDoc ile kullanim ornegi
