---
description: Next.js App Router API route olustur
allowed-tools: Read, Write, Edit, Glob, Grep
model: sonnet
argument-hint: [route-yolu] [method]
---

Next.js App Router API route olustur.

Route: src/app/api/$1/route.ts
Method: $2 (belirtilmezse GET ve POST)

Mevcut route pattern'ine bak:
!`find src/app/api -name "route.ts" 2>/dev/null | head -5`
!`cat src/db/schema/*.ts 2>/dev/null | head -30`

Kurallar:

1. YAPI:
   - NextRequest/NextResponse kullan (next/server)
   - Zod ile input validation yap
   - try-catch ile error handling
   - Uygun HTTP status code'lari (200, 201, 400, 401, 404, 500)

2. PATTERN:
   ```typescript
   import { NextRequest, NextResponse } from "next/server"
   import { z } from "zod"
   import { db } from "@/db"

   const schema = z.object({ ... })

   export async function POST(request: NextRequest) {
     try {
       const body = await request.json()
       const validated = schema.parse(body)
       // Drizzle ORM islemleri
       return NextResponse.json(result, { status: 201 })
     } catch (error) {
       if (error instanceof z.ZodError) {
         return NextResponse.json({ error: "Validation failed", details: error.errors }, { status: 400 })
       }
       return NextResponse.json({ error: "Internal server error" }, { status: 500 })
     }
   }
   ```

3. DINAMIK ROUTE:
   - [id] parametresi: `{ params }: { params: Promise<{ id: string }> }`
   - Next.js 15'te params async'tir, await et

4. VERITABANI:
   - Drizzle ORM kullan, raw SQL YASAK
   - db import: `import { db } from "@/db"`
   - Schema import: `import { tableName } from "@/db/schema/tableName"`

5. AUTH:
   - Korunmasi gereken route'larda auth kontrolu yap
   - Supabase auth: `createClient` from "@/lib/supabase/server"
