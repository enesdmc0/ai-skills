---
description: Next.js Server Action olustur
allowed-tools: Read, Write, Edit, Glob, Grep
model: sonnet
argument-hint: [action-adi]
---

"$ARGUMENTS" adinda Next.js Server Action olustur.

Mevcut action'lara bak:
!`ls src/actions/ 2>/dev/null`
!`ls src/db/schema/ 2>/dev/null`

Kurallar:

1. DOSYA KONUMU: src/actions/$ARGUMENTS.ts

2. YAPI:
   ```typescript
   "use server"

   import { z } from "zod"
   import { revalidatePath } from "next/cache"
   import { db } from "@/db"

   const schema = z.object({ ... })

   export async function actionName(formData: FormData) {
     const validated = schema.parse({
       field: formData.get("field"),
     })

     // DB islemi
     await db.insert(table).values(validated)

     revalidatePath("/relevant-path")
     return { success: true }
   }
   ```

3. KURALLAR:
   - Dosyanin en ustunde "use server" direktifi ZORUNLU
   - Zod ile input validation ZORUNLU
   - revalidatePath veya revalidateTag ile cache invalidation
   - Hata durumunda anlamli error objesi don
   - Auth gerektiren action'larda kullanici kontrolu yap
   - FormData veya plain object kabul edebilir

4. RETURN PATTERN:
   ```typescript
   type ActionResult = {
     success: boolean
     error?: string
     data?: unknown
   }
   ```
