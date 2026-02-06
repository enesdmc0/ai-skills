---
description: Next.js App Router sayfasi olustur
allowed-tools: Read, Write, Edit, Glob, Grep
model: sonnet
argument-hint: [route-yolu]
---

"$ARGUMENTS" route'u icin Next.js App Router sayfasi olustur.

Mevcut sayfa yapisini kontrol et:
!`find src/app -name "page.tsx" 2>/dev/null | head -10`
!`find src/app -name "layout.tsx" 2>/dev/null | head -5`

Kurallar:

1. DOSYA KONUMU: src/app/$ARGUMENTS/page.tsx

2. VARSAYILAN SERVER COMPONENT:
   - Veri cekme islemlerini dogrudan component icinde yap (async component)
   - "use client" EKLEME (gerekmiyorsa)
   - Metadata export et (SEO icin)

3. METADATA:
   ```typescript
   import { Metadata } from "next"

   export const metadata: Metadata = {
     title: "Sayfa Basligi",
     description: "Sayfa aciklamasi",
   }
   ```

4. VERI CEKME:
   - Server Component icinde dogrudan async/await kullan
   - React Query KULLANMA server component'te
   - Supabase server client kullan: createClient from "@/lib/supabase/server"

5. LOADING & ERROR:
   - loading.tsx olustur (Skeleton UI)
   - error.tsx olustur ("use client" + Error boundary)
   - not-found.tsx gerekiyorsa olustur

6. LAYOUT:
   - Eger sayfa grubu gerektiriyorsa layout.tsx de olustur
   - Route group icin parantez kullan: (group-name)

7. STIL:
   - Tailwind CSS, mobile-first
   - Container max-width kullan
   - Responsive grid/flex yapilar
