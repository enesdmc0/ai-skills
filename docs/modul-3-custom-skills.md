# Modül 3: Custom Skills & Commands Geliştirme

> Claude Code'da kendi iş akışına özel otomasyon komutları ve akıllı yardımcılar oluşturma rehberi.

---

## İki Farklı Sistem: Commands vs Skills

Claude Code'da iki farklı genişletme mekanizması var. Bunları karıştırmamak çok önemli:

| Özellik | Commands (Komutlar) | Skills (Beceriler) |
|---------|--------------------|--------------------|
| **Tetikleme** | Manuel - kullanıcı `/komut-adi` yazar | Otomatik - Claude bağlamdan tetikler |
| **Dosya konumu** | `.claude/commands/komut.md` | `skills/skill-adi/SKILL.md` |
| **Amaç** | Belirli bir görevi çalıştır | Uzmanlık bilgisi sağla |
| **Örnek** | `/review`, `/deploy`, `/test` | "Component oluştururken bu pattern'i kullan" |
| **Argüman** | Alabilir (`$ARGUMENTS`, `$1`, `$2`) | Almaz |
| **Model seçimi** | Frontmatter ile belirlenebilir | Belirlenemez |
| **Araç kısıtlama** | `allowed-tools` ile kısıtlanabilir | Kısıtlanamaz |

**Basit kural:**
- "Claude, şunu yap" → **Command** (iş emri)
- "Claude, bunu böyle bilmelisin" → **Skill** (uzmanlık bilgisi)

---

## Bölüm A: Custom Commands (Slash Komutları)

### Command Nedir?

Command, `/` ile çağırdığın önceden tanımlı talimat dosyasıdır. `/review` yazdığında Claude o `.md` dosyasındaki talimatları okur ve uygular.

### Dosya Konumları

```
~/.claude/commands/komut.md           # Kişisel (tüm projelerde)
proje/.claude/commands/komut.md       # Proje (sadece bu repo)
```

- **Kişisel komutlar:** Her projede kullanmak istediğin genel komutlar
- **Proje komutları:** Sadece bir projeye özel komutlar (repo'ya commit edilebilir)

### Command Dosya Formatı

#### En Basit Command (Frontmatter'sız)

`.claude/commands/review.md`:
```markdown
Bu koddaki değişiklikleri incele:
- Güvenlik açıkları
- Performans sorunları
- TypeScript tip hataları
- Best practice ihlalleri

Her bulgu için dosya adı, satır numarası ve önem derecesi belirt.
```

Kullanımı: `/review`

#### Frontmatter ile Command

`.claude/commands/fix-issue.md`:
```markdown
---
description: GitHub issue'ını analiz et ve çöz
allowed-tools: Read, Edit, Write, Bash(git:*), Bash(npm:*)
model: sonnet
argument-hint: [issue-numarasi]
---

GitHub issue #$ARGUMENTS'ı analiz et ve çöz.

Adımlar:
1. Issue'nun ne istediğini anla
2. İlgili dosyaları bul ve oku
3. Değişiklikleri yap
4. Çalıştığını doğrula
```

Kullanımı: `/fix-issue 42`

### Frontmatter Alanları Referansı

| Alan | Tip | Açıklama | Örnek |
|------|-----|----------|-------|
| `description` | String | `/help`'te görünen açıklama (60 karakter altı) | `description: PR oluştur ve review iste` |
| `allowed-tools` | String/Array | Kullanılabilecek araçlar | `allowed-tools: Read, Edit, Bash(git:*)` |
| `model` | String | Kullanılacak model | `model: haiku` veya `sonnet` veya `opus` |
| `argument-hint` | String | Beklenen argümanları gösterir | `argument-hint: [dosya-yolu] [hedef]` |
| `disable-model-invocation` | Boolean | Claude'un programatik olarak çağırmasını engelle | `disable-model-invocation: true` |

### Argüman Sistemi

#### Tüm Argümanları Tek String Olarak Al

```markdown
---
argument-hint: [gorev-aciklamasi]
---

Şu görevi yap: $ARGUMENTS
```

Kullanım: `/gorev navbar'a dark mode toggle ekle`

#### Pozisyonel Argümanlar

```markdown
---
argument-hint: [kaynak-dosya] [hedef-dosya]
---

@$1 dosyasını incele ve @$2 dosyasına refactor et.
```

Kullanım: `/refactor src/old-component.tsx src/new-component.tsx`

#### Dosya Referansları (@ Syntax)

```markdown
# Statik dosya referansı
@package.json ve @tsconfig.json dosyalarını incele.

# Dinamik dosya referansı (argümandan)
@$1 dosyasını review et.

# Birden fazla dosya
@$1 ile @$2 arasındaki farkları bul.
```

#### Bash Komut Çalıştırma (Inline)

Command içinde dinamik bağlam toplamak için bash çalıştırabilirsin:

```markdown
---
description: Git değişikliklerini review et
allowed-tools: Read, Bash(git:*)
---

Değişen dosyalar: !`git diff --name-only`
Son commit: !`git log -1 --oneline`
Branch: !`git branch --show-current`

Yukarıdaki değişiklikleri incele ve bir review raporu oluştur.
```

### Gerçek Dünya Command Örnekleri

#### 1. Next.js Component Oluşturucu

`.claude/commands/component.md`:
```markdown
---
description: Next.js component oluştur (shadcn/ui + Tailwind)
allowed-tools: Read, Write, Edit, Glob
model: sonnet
argument-hint: [component-adi]
---

"$ARGUMENTS" adında yeni bir React component oluştur.

Kurallar:
1. Dosya konumu: src/components/$ARGUMENTS/$ARGUMENTS.tsx
2. Fonksiyonel component, arrow function kullan
3. Props type'ı ayrı tanımla ve export et
4. "use client" sadece interaktivite gerekiyorsa ekle
5. Tailwind CSS kullan, inline style YASAK
6. shadcn/ui component'lerini mümkünse kullan
7. cn() helper ile className birleştir

Çıktı formatı:
- Ana component dosyası
- Eğer gerekliyse barrel export (index.ts)

Mevcut component'lere bak ve aynı pattern'i takip et:
!`ls src/components/ 2>/dev/null | head -5`
```

Kullanım: `/component UserAvatar`

#### 2. API Route Oluşturucu

`.claude/commands/api-route.md`:
```markdown
---
description: Next.js App Router API route oluştur
allowed-tools: Read, Write, Edit, Glob
model: sonnet
argument-hint: [route-yolu] [method]
---

Next.js App Router API route oluştur.

Route: src/app/api/$1/route.ts
Method: $2 (belirtilmezse GET ve POST)

Kurallar:
1. NextRequest/NextResponse kullan
2. Zod ile input validation yap
3. try-catch ile error handling ekle
4. Drizzle ORM ile veritabanı işlemleri
5. Uygun HTTP status code'ları kullan
6. TypeScript strict type'lar

Mevcut route pattern'ine bak:
!`find src/app/api -name "route.ts" 2>/dev/null | head -3`
```

Kullanım: `/api-route users POST`

#### 3. Hızlı PR Review

`.claude/commands/pr-check.md`:
```markdown
---
description: Commit öncesi hızlı kontrol listesi
allowed-tools: Read, Bash(git:*), Bash(npm:*)
model: sonnet
---

Commit öncesi kontrol listesi:

1. Değişen dosyaları listele: !`git diff --name-only`
2. Staged dosyaları listele: !`git diff --cached --name-only`

Her değişen dosyayı oku ve şunları kontrol et:
- [ ] TypeScript hatası var mı
- [ ] console.log kalmış mı
- [ ] any tipi kullanılmış mı
- [ ] Hardcoded string var mı (i18n)
- [ ] Unused import var mı
- [ ] Güvenlik açığı var mı

Sonucu emoji ile raporla:
- Sorun yoksa: her madde için yeşil onay
- Sorun varsa: kırmızı çarpı + dosya:satır + açıklama
```

Kullanım: `/pr-check`

#### 4. Commit Mesajı Oluşturucu

`.claude/commands/cm.md`:
```markdown
---
description: Conventional commit mesajı oluştur
allowed-tools: Bash(git:*)
model: haiku
---

Git diff'e bak: !`git diff --cached --stat`
Detaylı diff: !`git diff --cached`

Bu değişiklikler için Conventional Commits formatında bir commit mesajı oluştur.

Format: <type>(<scope>): <description>

Types: feat, fix, chore, docs, style, refactor, test, perf
Scope: değişen modül/component adı

Kurallar:
- Mesaj İngilizce olsun
- 50 karakter altı başlık
- Gerekirse body ekle (ne ve neden)
- Breaking change varsa BREAKING CHANGE: ekle

Sadece commit mesajını yaz, başka açıklama ekleme.
```

Kullanım: `/cm`

#### 5. Dependency Kontrolcü

`.claude/commands/deps.md`:
```markdown
---
description: Bağımlılıkları analiz et ve güncelle
allowed-tools: Read, Bash(npm:*), Bash(pnpm:*)
model: sonnet
---

Projedeki bağımlılıkları analiz et:

Package.json: @package.json

Kontrol et:
1. Güvenlik açığı olan paketler: !`pnpm audit --json 2>/dev/null | head -50`
2. Güncel olmayan paketler: !`pnpm outdated 2>/dev/null`

Rapor oluştur:
- Kritik güvenlik açıkları (hemen güncelle)
- Major versiyon güncellemeleri (dikkatli güncelle)
- Minor/patch güncellemeleri (güvenle güncelle)
- Kullanılmayan paketler (kaldır)

Her öneri için risk seviyesi ve etki analizi yap.
```

Kullanım: `/deps`

#### 6. Dosya Bazlı Detaylı Review

`.claude/commands/review-file.md`:
```markdown
---
description: Tek dosyayı detaylı review et
allowed-tools: Read, Grep, Glob
model: opus
argument-hint: [dosya-yolu]
---

@$1 dosyasını senior developer gözüyle detaylı review et.

Kontrol listesi:
1. **Mimari:** Single Responsibility prensibi, doğru katmanda mı
2. **TypeScript:** Tip güvenliği, generic kullanımı, any/unknown
3. **React:** Hook kuralları, re-render optimizasyonu, key prop
4. **Performans:** Gereksiz render, memo, lazy loading
5. **Güvenlik:** XSS, injection, data sanitization
6. **Erişilebilirlik:** ARIA, semantic HTML, keyboard nav
7. **Test edilebilirlik:** Pure function'lar, dependency injection

Her bulgu için:
- Satır numarası
- Önem derecesi (kritik/uyarı/öneri)
- Mevcut kod
- Önerilen düzeltme
```

Kullanım: `/review-file src/components/DataTable.tsx`

---

## Bölüm B: Skills (Beceriler)

### Skill Nedir?

Skill, Claude'un **otomatik olarak tetiklenen** uzmanlık bilgisidir. Command'dan farkı: kullanıcı çağırmaz, Claude görevin bağlamından anlar ve otomatik yükler.

**Örnek:** "Bir component oluştur" dediğinde, eğer bir "component-standards" skill'in varsa, Claude bunu otomatik yükler ve o kurallara göre oluşturur.

### SKILL.md Formatı

```yaml
---
name: skill-adi
description: "This skill should be used when the user asks to \"specific phrase 1\", \"specific phrase 2\". Be concrete."
version: 0.1.0
---

# Skill İçeriği (Markdown)

Burada Claude'a öğretmek istediğin bilgi/prosedür yer alır.
```

### Description Yazma Kuralları (Kritik!)

Description, Claude'un skill'i ne zaman yükleyeceğini belirler. Yanlış yazarsan skill hiç tetiklenmez.

```yaml
# KÖTÜ - Belirsiz, tetiklenmez
description: "Provides component guidance"

# KÖTÜ - İkinci şahıs kullanılmış
description: "You should use this when creating components"

# İYİ - Üçüncü şahıs, spesifik tetikleme ifadeleri
description: "This skill should be used when the user asks to \"create a component\", \"build a UI element\", \"add a new React component\", or needs to follow component coding standards."
```

**Kurallar:**
1. Her zaman üçüncü şahıs kullan: "This skill should be used when..."
2. Kullanıcının söyleyeceği spesifik ifadeleri tırnak içinde yaz
3. En az 3-4 tetikleme ifadesi ekle
4. Belirsiz açıklamalardan kaçın

### Skill Dizin Yapısı

#### Minimal (Sadece SKILL.md)
```
component-standards/
└── SKILL.md
```

#### Standart (Önerilen)
```
component-standards/
├── SKILL.md                    # Ana skill dosyası (1500-2000 kelime)
├── references/                 # Detaylı dokümantasyon
│   ├── patterns.md             # Yaygın pattern'ler
│   └── anti-patterns.md        # Yapılmaması gerekenler
└── examples/                   # Çalışan örnekler
    ├── basic-component.tsx
    └── advanced-component.tsx
```

#### Tam (Script'li)
```
component-standards/
├── SKILL.md
├── references/
│   ├── patterns.md
│   ├── advanced.md
│   └── api-reference.md
├── examples/
│   ├── example1.tsx
│   └── example2.tsx
└── scripts/                    # Yardımcı script'ler
    ├── validate.sh
    └── generate-template.sh
```

### Progressive Disclosure (Kademeli Yükleme)

Skill'ler 3 katmanlı yüklenir - bu performans için kritik:

```
Katman 1: Metadata (her zaman yüklü)
├── name + description (~100 kelime)
├── Claude bunu okuyarak tetikleme kararı verir
│
Katman 2: SKILL.md body (tetiklenince yüklenir)
├── Ana bilgi (1500-2000 kelime ideal)
├── Temel prosedürler
├── Referans pointer'ları
│
Katman 3: Bundled Resources (gerektiğinde yüklenir)
├── references/ → Detaylı dokümantasyon
├── examples/ → Çalışan örnekler
├── scripts/ → Yardımcı script'ler
└── assets/ → Template'ler, şablonlar
```

**Neden önemli:** 10.000 kelimelik bir SKILL.md her tetiklemede context window'u doldurur. Bunun yerine ana bilgiyi SKILL.md'de tut, detayları references/ altına koy.

### Bundled Resource Türleri

| Dizin | İçerik | Ne Zaman Kullan |
|-------|--------|-----------------|
| `references/` | Detaylı dokümantasyon, API referansları | Her zaman (en yaygın) |
| `examples/` | Çalışan, eksiksiz kod örnekleri | Karmaşık pattern'ler için |
| `scripts/` | Çalıştırılabilir script'ler | Tekrarlanan işlemler için |
| `assets/` | Template, resim, boilerplate | Çıktı kaynakları için |

### SKILL.md Yazım Stili

```markdown
# KÖTÜ - İkinci şahıs
You should create components using arrow functions.
You need to add TypeScript types.

# İYİ - Emir/mastar kipi
To create a component, use arrow function syntax.
Define TypeScript props type separately.
Always use Tailwind CSS for styling.
```

### Gerçek Dünya Skill Örnekleri

#### 1. Next.js Component Standards

`skills/nextjs-components/SKILL.md`:
```markdown
---
name: nextjs-components
description: "This skill should be used when the user asks to \"create a component\", \"build a UI element\", \"add a new page component\", \"create a form\", or is working with React components in a Next.js project."
version: 1.0.0
---

# Next.js Component Standards

## Component Oluşturma Prosedürü

Her yeni component şu yapıyı takip etmelidir:

### Dosya Konumu
- Paylaşılan UI: `src/components/shared/ComponentName.tsx`
- Sayfa özel: `src/app/(route)/components/ComponentName.tsx`
- shadcn/ui: `src/components/ui/` (değiştirme)

### Temel Yapı

Component'ler şu pattern ile oluşturulmalıdır:

type ComponentNameProps = {
  // Tüm prop'lar burada tanımlanır
  variant?: "default" | "outline"
  size?: "sm" | "md" | "lg"
  children: React.ReactNode
  className?: string
}

export const ComponentName = ({
  variant = "default",
  size = "md",
  children,
  className,
}: ComponentNameProps) => {
  return (
    <div className={cn("base-classes", className)}>
      {children}
    </div>
  )
}

### Server vs Client Component Kararı

Server Component kullan (varsayılan):
- Veri gösterimi
- Statik içerik
- SEO gereken sayfalar
- Layout component'leri

"use client" ekle (sadece gerektiğinde):
- onClick, onChange gibi event handler'lar
- useState, useEffect kullanımı
- Browser API'leri (localStorage, window)
- Üçüncü parti client kütüphaneleri

### Stil Kuralları

- Tailwind CSS kullan, inline style YASAK
- cn() helper ile className birleştir
- Mobile-first responsive: base → sm: → md: → lg:
- shadcn/ui component'lerini tercih et

### Detaylı Pattern Referansı

Daha fazla pattern ve ileri seviye kullanım için:
- **references/patterns.md** - Component pattern kataloğu
- **references/anti-patterns.md** - Kaçınılması gereken durumlar
- **examples/** - Çalışan örnekler
```

#### 2. API Development Standards

`skills/api-standards/SKILL.md`:
```markdown
---
name: api-standards
description: "This skill should be used when the user asks to \"create an API route\", \"add an endpoint\", \"build a REST API\", \"handle API errors\", or is working with Next.js API routes and server actions."
version: 1.0.0
---

# API Development Standards

## Next.js App Router API Routes

### Route Dosya Yapısı
- Route handler: `src/app/api/[resource]/route.ts`
- Dinamik route: `src/app/api/[resource]/[id]/route.ts`
- Grouped: `src/app/api/(v1)/[resource]/route.ts`

### Standart Route Handler Pattern

import { NextRequest, NextResponse } from "next/server"
import { z } from "zod"
import { db } from "@/db"
import { users } from "@/db/schema/users"

const createUserSchema = z.object({
  name: z.string().min(2),
  email: z.string().email(),
})

export async function POST(request: NextRequest) {
  try {
    const body = await request.json()
    const validated = createUserSchema.parse(body)

    const user = await db.insert(users).values(validated).returning()

    return NextResponse.json(user, { status: 201 })
  } catch (error) {
    if (error instanceof z.ZodError) {
      return NextResponse.json(
        { error: "Validation failed", details: error.errors },
        { status: 400 }
      )
    }
    return NextResponse.json(
      { error: "Internal server error" },
      { status: 500 }
    )
  }
}

### Server Actions Kuralları
- "use server" direktifi her action dosyasında olmalı
- Konum: `src/actions/[resource].ts`
- Zod ile input validation zorunlu
- revalidatePath/revalidateTag ile cache invalidation

### Detaylı Referanslar
- **references/error-handling.md** - Hata yönetimi stratejileri
- **references/auth-patterns.md** - Kimlik doğrulama pattern'leri
```

#### 3. Git Workflow Standards

`skills/git-workflow/SKILL.md`:
```markdown
---
name: git-workflow
description: "This skill should be used when the user asks to \"commit changes\", \"create a branch\", \"make a PR\", \"review code\", or is performing any git-related operations."
version: 1.0.0
---

# Git Workflow Standards

## Branch İsimlendirme
- feature/kisa-aciklama
- fix/kisa-aciklama
- chore/kisa-aciklama
- hotfix/kisa-aciklama

## Commit Mesajı Formatı (Conventional Commits)

Format: <type>(<scope>): <description>

Types:
- feat: Yeni özellik
- fix: Bug düzeltme
- chore: Bakım işleri
- docs: Dokümantasyon
- style: Görsel değişiklikler
- refactor: Kod yeniden yapılandırma
- test: Test ekleme/düzeltme
- perf: Performans iyileştirme

Örnekler:
- feat(auth): add Google OAuth login
- fix(dashboard): resolve chart rendering on mobile
- chore(deps): update Next.js to v15.1

## PR Açma Kuralları
- Başlık: 70 karakter altı, açıklayıcı
- Body: ## Summary + ## Test Plan
- Kendi kendine review yap (lint, build, test)
- Draft PR: WIP işler için

## Commit Öncesi Kontrol
1. pnpm lint - hata olmamalı
2. pnpm build - başarılı olmalı
3. git diff --cached review - gereksiz dosya yok
4. console.log temizliği
5. .env dosyası commit'lenmemiş olmalı
```

---

## Bölüm C: Skill Konumları

Skills farklı yerlerde yaşayabilir:

### 1. Plugin İçinde (Tavsiye Edilen)

Plugin yapısı içinde skill'ler `skills/` dizininde yer alır:

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json
├── commands/
│   └── my-command.md
└── skills/
    └── my-skill/
        ├── SKILL.md
        └── references/
```

### 2. Proje İçinde (.claude/skills/)

Projeye özel skill'ler:

```
proje-kök/
├── .claude/
│   ├── commands/
│   └── skills/
│       └── my-skill/
│           └── SKILL.md
```

### 3. Global (~/.claude/skills/)

Tüm projelerde geçerli skill'ler:

```
~/.claude/
└── skills/
    └── my-skill/
        └── SKILL.md
```

---

## Bölüm D: Plugin Yapısı (Opsiyonel İleri Seviye)

Commands ve skills'i bir arada paketlemek istersen plugin oluşturabilirsin.

### Minimum Plugin

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json          # Zorunlu
└── commands/
    └── hello.md
```

**plugin.json:**
```json
{
  "name": "my-plugin"
}
```

### Tam Plugin

```
my-plugin/
├── .claude-plugin/
│   └── plugin.json
├── commands/               # Slash komutları
│   ├── build.md
│   └── test.md
├── agents/                 # Alt agent tanımları
│   └── reviewer.md
├── skills/                 # Beceriler
│   └── coding-standards/
│       ├── SKILL.md
│       └── references/
├── hooks/                  # Event hook'ları
│   └── hooks.json
└── scripts/                # Yardımcı script'ler
    └── helper.sh
```

**Tam plugin.json:**
```json
{
  "name": "my-nextjs-toolkit",
  "version": "1.0.0",
  "description": "Next.js gelistirme araci",
  "author": {
    "name": "Enes Demirci",
    "email": "enesdmcc@gmail.com"
  },
  "keywords": ["nextjs", "react", "typescript"]
}
```

### Plugin İçinde Portatif Yollar

Plugin script'lerine referans verirken her zaman `${CLAUDE_PLUGIN_ROOT}` kullan:

```markdown
# Command içinde
Script çalıştır: !`node ${CLAUDE_PLUGIN_ROOT}/scripts/analyze.js $1`
Template oku: @${CLAUDE_PLUGIN_ROOT}/templates/component.tsx
```

**Asla hardcoded yol kullanma:**
```markdown
# YANLIŞ
!`node /Users/enes/.claude/plugins/my-plugin/scripts/analyze.js`

# DOĞRU
!`node ${CLAUDE_PLUGIN_ROOT}/scripts/analyze.js`
```

---

## Bölüm E: Command Organizasyonu

### Az Komut (5-15 arası): Düz Yapı

```
.claude/commands/
├── component.md
├── api-route.md
├── review.md
├── test.md
├── deploy.md
└── cm.md
```

### Çok Komut (15+ arası): İsim Alanları

```
.claude/commands/
├── gen/
│   ├── component.md      # /component (project:gen)
│   ├── api-route.md      # /api-route (project:gen)
│   └── hook.md           # /hook (project:gen)
├── git/
│   ├── cm.md             # /cm (project:git)
│   ├── pr-check.md       # /pr-check (project:git)
│   └── branch.md         # /branch (project:git)
└── analyze/
    ├── deps.md           # /deps (project:analyze)
    ├── bundle.md         # /bundle (project:analyze)
    └── perf.md           # /perf (project:analyze)
```

---

## Özet: Hızlı Başvuru

### Command Oluşturma Adımları
1. `.claude/commands/` dizininde `.md` dosyası oluştur
2. Dosya adı = komut adı (`review.md` → `/review`)
3. İsteğe bağlı frontmatter ekle (description, allowed-tools, model, argument-hint)
4. Claude'a talimat olarak yaz (kullanıcıya mesaj DEĞİL)
5. `$ARGUMENTS` veya `$1`, `$2` ile argüman al
6. `@dosya` ile dosya referansı, `!`backtick ile bash çalıştır

### Skill Oluşturma Adımları
1. `skills/skill-adi/` dizini oluştur
2. `SKILL.md` dosyası yaz (frontmatter + body)
3. Description'da üçüncü şahıs + spesifik tetikleme ifadeleri kullan
4. Body'yi 1500-2000 kelime arasında tut
5. Detayları `references/` altına koy
6. Örnekleri `examples/` altına koy
7. Test et: skill'in tetiklenmesi gereken bir prompt dene

### En Önemli Fark
- **Command** = "Claude, bunu yap" (manuel tetikleme, `/` ile)
- **Skill** = "Claude, bunu böyle bilmelisin" (otomatik tetikleme, bağlamdan)

---

*Önceki Modül: [Modül 2 - Rules Sistemi](./modul-2-rules-sistemi.md)*
*Sonraki Modül: [Modül 4 - Hooks & Otomasyon](./modul-4-hooks-otomasyon.md)*
