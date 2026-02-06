# Modül 2: CLAUDE.md & Rules Sistemi

> Claude Code'un projeni nasıl anlayacağını, hangi kurallara uyacağını ve nasıl davranacağını belirleyen sistem.

---

## Rules Sistemi Neden Kritik?

Claude Code'a her seferinde aynı şeyleri tekrar tekrar söylemek yerine, kuralları bir kez yaz ve her oturumda otomatik olarak uygulansın. Bu sistem:

- **Tutarlılık sağlar:** Her oturumda aynı kod standartlarına uyulur
- **Zaman kazandırır:** "Tailwind kullan", "TypeScript yaz" gibi tekrarlardan kurtulursun
- **Takım uyumu:** Ekipteki herkes aynı kurallarla çalışır (repo'ya commit edilebilir)
- **Bağlam verir:** Claude projenin ne olduğunu, hangi teknolojileri kullandığını bilir

---

## Kural Dosyaları Hiyerarşisi

Claude Code kuralları **katmanlı** bir sistemle çalışır. Üstten alta doğru spesifikleşir:

```
~/.claude/CLAUDE.md                    (1) Global - Tüm projeler
    │
    ├── proje-kök/CLAUDE.md            (2) Proje - Bu repo için
    │
    ├── proje-kök/.claude/CLAUDE.md    (3) Proje (alternatif konum)
    │
    └── proje-kök/src/CLAUDE.md        (4) Dizin - Sadece src/ içinde
        │
        └── src/components/CLAUDE.md   (5) Alt dizin - Sadece components/ içinde
```

### Katman Detayları

#### 1. Global Kurallar: `~/.claude/CLAUDE.md`

Tüm projelerde geçerli olan kişisel tercihlerini buraya yaz.

**Örnek içerik:**
```markdown
# Global Kurallar

## Dil Tercihi
- Bana her zaman Türkçe yanıt ver
- Kod içi yorumları İngilizce yaz
- Commit mesajları İngilizce olsun

## Kod Stili
- Her zaman TypeScript kullan, JavaScript yazma
- Fonksiyonel yaklaşımı tercih et, class kullanma
- Arrow function kullan

## Genel Davranış
- Kodu açıklamadan önce çalışır hale getir
- Gereksiz yorum satırı ekleme
- console.log bırakma
```

#### 2. Proje Kuralları: `proje-kök/CLAUDE.md`

Projeye özgü kurallar. **En sık kullanacağın katman budur.**

**Örnek Next.js projesi:**
```markdown
# Proje: E-Ticaret Dashboard

## Proje Hakkında
Bu proje Next.js 15 App Router ile geliştirilmiş bir admin dashboard'dur.
Supabase backend, Drizzle ORM ve Tailwind CSS kullanır.

## Teknoloji Stack
- Next.js 15 (App Router)
- TypeScript (strict mode)
- Tailwind CSS + shadcn/ui
- Supabase (auth + database)
- Drizzle ORM
- Zustand (state management)
- React Query (server state)

## Dizin Yapısı
src/
├── app/           # Next.js App Router sayfaları
├── components/    # Paylaşılan UI bileşenleri
│   ├── ui/        # shadcn/ui bileşenleri
│   └── shared/    # Proje geneli ortak bileşenler
├── lib/           # Yardımcı fonksiyonlar, config
├── hooks/         # Custom React hooks
├── stores/        # Zustand store'ları
├── types/         # TypeScript tip tanımları
├── actions/       # Server actions
└── db/            # Drizzle schema ve migration'lar

## Kod Kuralları

### Component Yazımı
- Tüm component'ler fonksiyonel olmalı (arrow function + export)
- Props için inline type yerine ayrı type/interface tanımla
- "use client" sadece gerçekten gerektiğinde kullan
- Server Component varsayılan tercih olsun

### Stil
- Inline style kullanma, her zaman Tailwind CSS kullan
- shadcn/ui component'lerini mümkün olduğunca kullan
- Responsive tasarım: mobile-first yaklaşım (sm: md: lg:)
- cn() helper'ını kullanarak className birleştir

### State Management
- Server state için React Query kullan
- Client state için Zustand kullan
- URL state için nuqs kullan
- Prop drilling yerine composition pattern tercih et

### Veritabanı
- Drizzle ORM kullan, raw SQL yazma
- Migration'lar db/migrations/ altında olsun
- Her tablo için ayrı schema dosyası: db/schema/tabloAdi.ts

## Sık Kullanılan Komutlar
- `pnpm dev` - Development server
- `pnpm build` - Production build
- `pnpm lint` - ESLint kontrolü
- `pnpm db:push` - Schema'yı DB'ye pushla
- `pnpm db:studio` - Drizzle Studio aç
```

#### 3. Dizin Kuralları: `src/components/CLAUDE.md`

Belirli bir dizin için geçerli kurallar. Çok büyük projelerde kullanışlı.

**Örnek:**
```markdown
# Component Kuralları

- Her component kendi klasöründe olsun: ComponentAdi/index.tsx
- Storybook story dosyası oluştur: ComponentAdi/ComponentAdi.stories.tsx
- Test dosyası ekle: ComponentAdi/ComponentAdi.test.tsx
- Prop types'ı aynı dosyada tanımla, export et
```

---

## Settings Dosyaları (İzinler & Yapılandırma)

Kuralların yanı sıra **settings** dosyaları Claude'un hangi araçları kullanabileceğini belirler:

### Settings Hiyerarşisi

```
~/.claude/settings.json              # Global (kişisel)
proje-kök/.claude/settings.json      # Proje (repo'ya dahil - takımla paylaşılır)
proje-kök/.claude/settings.local.json # Proje lokal (git ignore - kişisel)
```

### Settings Dosyası Yapısı

```json
{
  "permissions": {
    "allow": [
      "Read",
      "Glob",
      "Grep",
      "Bash(npm run lint)",
      "Bash(npm run test*)",
      "Bash(npm run build)",
      "Bash(git status)",
      "Bash(git diff*)",
      "Bash(git log*)"
    ],
    "deny": [
      "Bash(rm -rf *)",
      "Bash(git push --force*)"
    ]
  }
}
```

### Allow vs Deny Mantığı

| Ayar | Açıklama | Örnek |
|------|----------|-------|
| `allow` | Bu araçları sormadan kullanabilir | `"Bash(npm test)"` |
| `deny` | Bu araçları asla kullanamaz | `"Bash(rm -rf *)"` |
| Tanımsız | Her seferinde kullanıcıya sorar | Diğer tüm Bash komutları |

**Wildcard desteği:** `*` ile pattern matching yapabilirsin:
- `Bash(git *)` → git ile başlayan tüm komutlar
- `Bash(npm run *)` → tüm npm scriptleri
- `Bash(docker *)` → tüm docker komutları

---

## Etkili Rule Yazma Teknikleri

### 1. Spesifik Ol, Genel Konuşma

```markdown
# KÖTÜ - Çok genel
- İyi kod yaz
- Performanslı olsun
- Hata yapma

# İYİ - Spesifik ve aksiyon alınabilir
- React component'lerde useCallback kullan: event handler prop olarak geçiliyorsa
- Image component'i kullan: next/image ile, width ve height her zaman belirt
- API route'larda try-catch ile sarma, hata durumunda NextResponse.json({ error }, { status: 500 }) döndür
```

### 2. Örnekle Göster

```markdown
# KÖTÜ
- Component'leri doğru şekilde yaz

# İYİ
- Component yapısı bu pattern'i takip etsin:

type ButtonProps = {
  variant: "primary" | "secondary"
  children: React.ReactNode
  onClick?: () => void
}

export const Button = ({ variant, children, onClick }: ButtonProps) => {
  return (
    <button
      className={cn(
        "px-4 py-2 rounded-lg font-medium",
        variant === "primary" && "bg-blue-600 text-white",
        variant === "secondary" && "bg-gray-200 text-gray-800"
      )}
      onClick={onClick}
    >
      {children}
    </button>
  )
}
```

### 3. Negatif Kurallar Koy (Yapma Listesi)

```markdown
## Yapma (Don'ts)
- `any` tipi kullanma, her zaman spesifik tip belirt
- `useEffect` içinde veri çekme yapma, React Query veya Server Component kullan
- `var` kullanma, `const` veya `let` kullan
- Index'i key olarak kullanma: `key={index}` YASAK, benzersiz id kullan
- Inline style yazma, Tailwind class kullan
- `// eslint-disable` kullanma, sorunu düzelt
```

### 4. Bağlam Ver (Neden Kuralı Koydun)

```markdown
# KÖTÜ
- Barrel export kullanma

# İYİ
- Barrel export (index.ts re-export) kullanma.
  Sebep: Next.js App Router'da tree-shaking'i bozar ve bundle size'ı şişirir.
  Bunun yerine: Doğrudan dosyadan import et → import { Button } from "@/components/Button"
```

### 5. Kural Kategorileri ile Organize Et

```markdown
## Mimari Kurallar
...

## Stil Kuralları
...

## Test Kuralları
...

## Git Kuralları
...

## Performans Kuralları
...
```

---

## CLAUDE.md Yazarken Kullanabileceğin Şablon

```markdown
# Proje Adı

## Genel Bilgi
[Projenin ne olduğu, amacı - 2-3 cümle]

## Teknoloji Stack
[Kullanılan teknolojiler listesi]

## Dizin Yapısı
[Temel klasör yapısı ve her birinin ne işe yaradığı]

## Geliştirme Ortamı
- Paket yöneticisi: [pnpm/npm/yarn/bun]
- Node versiyonu: [v20+]
- Ortam değişkenleri: [.env.local dosyası gerekli]

## Sık Kullanılan Komutlar
- `komut` - açıklama
- `komut` - açıklama

## Kod Kuralları

### Genel
[Tüm dosyalar için geçerli kurallar]

### Component Yazımı
[React/UI component kuralları]

### API & Veri Katmanı
[Backend, API route, veri erişim kuralları]

### Stil
[CSS, Tailwind, tasarım kuralları]

### Test
[Test yazma kuralları]

## Yapma Listesi (Don'ts)
[Kesinlikle yapılmaması gerekenler]

## Commit Kuralları
[Commit mesaj formatı, branch isimlendirme]
```

---

## Gerçek Dünya: İyi vs Kötü CLAUDE.md Karşılaştırması

### KÖTÜ CLAUDE.md

```markdown
# Projem
React projesi. TypeScript kullan. İyi kod yaz. Hata yapma.
Tailwind kullan. Test yaz.
```

**Sorunları:**
- Çok genel, aksiyon alınamaz
- Proje hakkında bilgi yok
- Dizin yapısı yok
- Komutlar yok
- Örnekler yok

### İYİ CLAUDE.md

```markdown
# FinTrack - Kişisel Finans Takip Uygulaması

## Genel Bilgi
Kullanıcıların gelir-gider takibi yapabildiği, bütçe hedefleri
koyabildiği bir SaaS uygulaması. Türkiye pazarına yönelik,
TL bazlı, Türkçe arayüz.

## Stack
- Next.js 15 (App Router, Turbopack)
- TypeScript 5.x (strict: true)
- Tailwind CSS 4 + shadcn/ui
- Supabase (Auth, PostgreSQL, Realtime)
- Drizzle ORM
- Zustand + React Query
- Vercel (deploy)

## Dizin Yapısı
src/
├── app/              # Sayfalar (App Router)
│   ├── (auth)/       # Login, register (layout group)
│   ├── (dashboard)/  # Ana dashboard sayfaları
│   └── api/          # API route handlers
├── components/
│   ├── ui/           # shadcn/ui (dokunma)
│   └── shared/       # Paylaşılan component'ler
├── lib/
│   ├── supabase/     # Supabase client config
│   └── utils.ts      # cn() ve yardımcı fonksiyonlar
├── hooks/            # Custom hooks
├── stores/           # Zustand store'ları
├── types/            # Paylaşılan tipler
├── actions/          # Server actions
└── db/
    ├── schema/       # Drizzle tablo tanımları
    └── migrations/   # SQL migration dosyaları

## Komutlar
- `pnpm dev` → dev server (localhost:3000)
- `pnpm build` → production build
- `pnpm lint` → ESLint
- `pnpm db:push` → schema push
- `pnpm db:generate` → migration oluştur
- `pnpm db:studio` → Drizzle Studio

## Kod Kuralları

### Component
- Fonksiyonel component + arrow function:
  `export const MyComponent = ({ prop }: Props) => { ... }`
- Props type ayrı tanımla:
  `type MyComponentProps = { ... }`
- "use client" sadece interaktivite gerektiğinde
- Server Component varsayılan

### Stil
- Sadece Tailwind CSS, inline style YASAK
- shadcn/ui component'lerini kullan ve customize et
- Mobile-first: base → sm → md → lg → xl
- className birleştirme: cn() kullan (lib/utils.ts)
- Renk paleti: CSS variables kullan (globals.css)

### State
- Server state → React Query (useQuery, useMutation)
- UI state → Zustand (stores/ altında)
- URL state → nuqs
- Form state → react-hook-form + zod

### API & Veri
- Server Actions tercih et (app/actions/)
- Drizzle ORM kullan, raw SQL YASAK
- Zod ile input validation yap
- Supabase RLS aktif, her tabloda policy olmalı

### Yapma Listesi
- `any` tipi YASAK
- `useEffect` ile veri çekme YASAK
- `var` YASAK
- Barrel export (index.ts) YASAK
- `// @ts-ignore` YASAK
- `console.log` commit'leme YASAK
- Türkçe değişken ismi YASAK

### Git
- Commit: Conventional Commits (feat:, fix:, chore:, docs:)
- Branch: feature/kisa-aciklama, fix/kisa-aciklama
- PR açmadan önce: pnpm lint && pnpm build başarılı olmalı
```

---

## Pratikte Rule Güncelleme Akışı

Rules statik değildir. Proje geliştikçe güncellenmelidir:

```
1. Proje başlangıcı     → /init ile temel CLAUDE.md oluştur
2. İlk hafta            → Eksikleri fark et, kuralları detaylandır
3. Tekrar eden sorunlar  → "Yapma listesi"ne ekle
4. Yeni pattern'ler     → Örneklerle ekle
5. Takım büyümesi       → Takım standartlarını ekle
```

> **Pro Tip:** Claude bir hata yaptığında veya istemediğin bir şey ürettiğinde, "bir daha yapma" demek yerine CLAUDE.md'ye kural olarak ekle. Böylece gelecek oturumlarda da geçerli olur.

---

## Özet

| Dosya | Konum | Kapsam | Repo'ya Dahil? |
|-------|-------|--------|----------------|
| `~/.claude/CLAUDE.md` | Home dizini | Tüm projeler | Hayır (kişisel) |
| `CLAUDE.md` | Proje kökü | Bu proje | Evet (takımla paylaş) |
| `.claude/CLAUDE.md` | Proje kökü | Bu proje (alternatif) | Evet |
| `src/CLAUDE.md` | Alt dizin | Sadece o dizin | Evet |
| `~/.claude/settings.json` | Home dizini | Tüm projeler | Hayır |
| `.claude/settings.json` | Proje kökü | Bu proje | Evet |
| `.claude/settings.local.json` | Proje kökü | Bu proje (kişisel) | Hayır (.gitignore) |

---

*Önceki Modül: [Modül 1 - Slash Komutları](./modul-1-slash-komutlari.md)*
*Sonraki Modül: [Modül 3 - Custom Skills Geliştirme](./modul-3-custom-skills.md)*
