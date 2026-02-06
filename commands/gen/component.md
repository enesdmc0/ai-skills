---
description: Next.js component olustur (shadcn/ui + Tailwind)
allowed-tools: Read, Write, Edit, Glob, Grep
model: sonnet
argument-hint: [component-adi]
---

"$ARGUMENTS" adinda yeni bir React component olustur.

Mevcut component yapisini kontrol et:
!`ls src/components/ 2>/dev/null | head -10`
!`ls src/components/ui/ 2>/dev/null | head -10`

Proje yapilandirmasi:
!`cat tsconfig.json 2>/dev/null | head -20`

Kurallar:

1. DOSYA KONUMU:
   - Paylasilan component: src/components/shared/$ARGUMENTS.tsx
   - Sayfa ozeli: ilgili route altinda components/ dizinine
   - Eger component birden fazla dosya gerektiriyorsa: src/components/$ARGUMENTS/index.tsx

2. COMPONENT YAPISI:
   - Fonksiyonel component, arrow function
   - Props type ayri tanimla ve export et
   - Default export KULLANMA, named export kullan
   - "use client" sadece interaktivite gerekiyorsa ekle (onClick, useState vb.)
   - Server Component varsayilan tercih

3. PROPS PATTERN:
   ```
   type ComponentNameProps = {
     children?: React.ReactNode
     className?: string
     // diger prop'lar
   }
   ```

4. STIL:
   - Tailwind CSS kullan, inline style YASAK
   - cn() helper ile className birlestir: import { cn } from "@/lib/utils"
   - Mobile-first responsive: base -> sm: -> md: -> lg:
   - shadcn/ui component'lerini mumkunse kullan
   - CSS degiskenleri renk paleti icin (globals.css)

5. CIKTI:
   - Component dosyasini yaz
   - Kullanim ornegi yorum olarak dosya sonuna ekle
   - Gerekirse barrel export (index.ts) olustur
