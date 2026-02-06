# Modül 5: İleri Seviye Kullanım

> MCP Server entegrasyonu, Agent sistemi, gelişmiş workflow'lar ve profesyonel verimlilik teknikleri.

---

## Bölüm A: MCP Server Entegrasyonu

### MCP Nedir?

MCP (Model Context Protocol), Claude Code'a **harici araçlar ve servisler** bağlamanı sağlayan protokoldür. Claude'un yeteneklerini sınırsız genişletir:

- Veritabanına doğrudan bağlan (Supabase, PostgreSQL)
- GitHub/Linear issue'larını yönet
- Tarayıcı otomasyonu yap (Playwright)
- Bulut servisleri kontrol et (Vercel, Cloudflare, AWS)
- Dokümantasyon çek (context7)

### MCP Sunucu Türleri

| Tür | Taşıma | En İyi Kullanım | Latency |
|-----|--------|-----------------|---------|
| **stdio** | Lokal process (stdin/stdout) | NPM paketleri, özel sunucular | En düşük |
| **SSE** | HTTP + Server-Sent Events | OAuth gereken bulut servisleri | Orta |
| **HTTP** | REST API | Token tabanlı API'ler | Orta |
| **WebSocket** | Çift yönlü bağlantı | Gerçek zamanlı veri, canlı akış | Düşük |

### Yapılandırma: .mcp.json

Plugin kökünde veya proje kökünde `.mcp.json` dosyası oluştur:

#### stdio Sunucu (Lokal NPM Paketi)

```json
{
  "mcpServers": {
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp@latest"],
      "env": {}
    }
  }
}
```

#### SSE Sunucu (OAuth ile Bulut Servisi)

```json
{
  "mcpServers": {
    "linear": {
      "type": "sse",
      "url": "https://mcp.linear.app/sse"
    }
  }
}
```

#### HTTP Sunucu (Token Tabanlı)

```json
{
  "mcpServers": {
    "supabase": {
      "type": "http",
      "url": "https://your-project.supabase.co/mcp",
      "headers": {
        "Authorization": "Bearer ${SUPABASE_SERVICE_KEY}"
      }
    }
  }
}
```

#### WebSocket Sunucu

```json
{
  "mcpServers": {
    "realtime-data": {
      "type": "ws",
      "url": "wss://mcp.example.com/ws",
      "headers": {
        "Authorization": "Bearer ${TOKEN}"
      }
    }
  }
}
```

### Senin Stack'in İçin Önerilen MCP Sunucular

| MCP Sunucu | Neden | Öncelik |
|------------|-------|---------|
| **context7** | React, Next.js, Tailwind canlı dokümantasyon | Yüksek |
| **Supabase MCP** | DB işlemleri, auth yönetimi Claude içinden | Yüksek |
| **GitHub MCP** | Issue/PR yönetimi, code review | Yüksek |
| **Playwright MCP** | E2E test, screenshot, tarayıcı otomasyonu | Orta |
| **Vercel MCP** | Deploy yönetimi, env variables | Orta |
| **Cloudflare MCP** | Workers, R2, Pages yönetimi | Orta |
| **Sentry MCP** | Hata takibi, debugging | İsteğe bağlı |
| **Linear MCP** | Issue tracking (Linear kullanıyorsan) | İsteğe bağlı |

### MCP Araç İsimlendirme

MCP araçları şu formatta adlandırılır:

```
mcp__plugin_<plugin-adi>_<sunucu-adi>__<arac-adi>
```

Örnek: `mcp__plugin_asana_asana__asana_create_task`

**Keşif komutu:** `/mcp` - yüklü tüm MCP araçlarını listeler.

### Command'larda MCP Araçlarını Kullanma

```markdown
---
description: Linear'da issue olustur
allowed-tools: [
  "mcp__plugin_linear_linear__linear_create_issue",
  "mcp__plugin_linear_linear__linear_search_issues"
]
---

$ARGUMENTS aciklamasina gore Linear'da yeni issue olustur.
Oncelik: $2 (belirtilmezse medium)
```

### MCP Güvenlik Kuralları

- Tokenları `.env` dosyasında tut, asla kodda yazma
- Her zaman HTTPS/WSS kullan
- `${CLAUDE_PLUGIN_ROOT}` ile portatif yollar kullan
- Gerekenden fazla araç izni verme (wildcard'dan kaçın)
- OAuth akışları için Claude Code'un otomatik yönetimini kullan

---

## Bölüm B: Agent (Alt Agent) Sistemi

### Agent Nedir?

Agent, kendi bağlam penceresi ve özel talimatlarıyla çalışan **uzmanlaşmış Claude örneği**dir. Ana Claude'dan bağımsız, paralel çalışabilir.

**Neden kullan:**
- Büyük kod tabanlarında paralel review
- Uzmanlaşmış görevler (güvenlik analizi, test yazma)
- Ana bağlam penceresini koruma (büyük sonuçlar agent'ta kalır)

### Agent Dosya Formatı

`agents/agent-adi.md`:

```markdown
---
name: agent-identifier
description: Use this agent when [kosullar]. Examples:

<example>
Context: User just created a new React component
user: "Review this component for best practices"
assistant: "I'll review your component."
<commentary>
Component review requested, code-reviewer agent should handle this.
</commentary>
assistant: "I'll use the code-reviewer agent to do a thorough review."
</example>

model: inherit
color: blue
tools: ["Read", "Grep", "Glob"]
---

# System Prompt

You are a senior code reviewer specializing in React and TypeScript.

**Your Responsibilities:**
1. Check code quality and best practices
2. Identify potential bugs and security issues
3. Suggest performance improvements

**Output Format:**
- Issues grouped by severity (Critical/Warning/Info)
- Each issue: file:line, description, suggested fix
- Overall score: X/10
```

### Frontmatter Alanları

| Alan | Zorunlu | Değerler | Açıklama |
|------|---------|----------|----------|
| `name` | Evet | kebab-case (3-50 karakter) | Benzersiz agent kimliği |
| `description` | Evet | String + `<example>` blokları | Tetikleme koşulları ve örnekler |
| `model` | Evet | `inherit`, `sonnet`, `opus`, `haiku` | Kullanılacak model |
| `color` | Evet | `blue`, `cyan`, `green`, `yellow`, `magenta`, `red` | Görsel tanımlayıcı |
| `tools` | Hayır | String array | İzin verilen araçlar (boşsa tam erişim) |

### Renk Rehberi

| Renk | Kullanım |
|------|----------|
| `blue` / `cyan` | Analiz, review, araştırma |
| `green` | Kod üretme, başarı odaklı |
| `yellow` | Doğrulama, dikkat gerektiren |
| `red` | Güvenlik, kritik kontroller |
| `magenta` | Yaratıcı, refactoring |

### Model Seçim Rehberi

| Model | Ne Zaman |
|-------|----------|
| `inherit` | Çoğu durum (üst agent ile aynı) |
| `haiku` | Basit, tekrarlayan kontroller |
| `sonnet` | Review, analiz (önerilen varsayılan) |
| `opus` | Karmaşık mimari, migration |

### Araç Kısıtlama (Least Privilege)

```yaml
# Sadece okuma (review agent'ları için)
tools: ["Read", "Grep", "Glob"]

# Okuma + yazma (kod üretici agent'lar için)
tools: ["Read", "Write", "Grep", "Glob"]

# Tam erişim (migration agent'ları için)
tools: ["Read", "Write", "Edit", "Bash", "Grep", "Glob"]
```

### Description'da Tetikleme Örnekleri

En az 2-4 örnek ekle. Farklı kullanım senaryolarını kapsa:

```markdown
description: Use this agent when the user asks to review code quality, check for bugs, or wants a code audit. Examples:

<example>
Context: User finished writing a new feature
user: "Can you review my code?"
assistant: "I'll review your changes."
<commentary>
Explicit review request - code-reviewer agent should handle this.
</commentary>
assistant: "I'll use the code-reviewer agent for a thorough analysis."
</example>

<example>
Context: User just edited multiple files
user: "Is this implementation okay?"
assistant: "Let me check."
<commentary>
Implicit review request - user wants validation of their work.
</commentary>
assistant: "I'll use the code-reviewer agent to validate your implementation."
</example>

<example>
Context: PR is about to be created
user: "Create a PR for this feature"
assistant: "Before creating the PR, let me review the changes."
<commentary>
Proactive triggering - review should happen before PR creation.
</commentary>
assistant: "I'll use the code-reviewer agent to review before creating the PR."
</example>
```

### Gerçek Agent Örnekleri

#### 1. Code Reviewer Agent

`agents/code-reviewer.md`:
```markdown
---
name: code-reviewer
description: Use this agent when the user asks to "review code", "check for bugs", "audit this file", or when code changes need quality validation before commit or PR.

<example>
Context: User finished implementing a feature
user: "Review my changes"
assistant: "I'll review your code."
<commentary>
Direct review request triggers code-reviewer.
</commentary>
assistant: "I'll use the code-reviewer agent."
</example>

<example>
Context: Multiple files were edited
user: "Create a PR"
assistant: "Let me review first."
<commentary>
Proactive review before PR creation.
</commentary>
assistant: "I'll use the code-reviewer agent before creating the PR."
</example>

model: sonnet
color: blue
tools: ["Read", "Grep", "Glob"]
---

You are a senior code reviewer specializing in React, Next.js, and TypeScript.

**Review Checklist:**
1. TypeScript type safety (no `any`, proper generics)
2. React best practices (hooks rules, key props, memo usage)
3. Next.js patterns (Server vs Client components, data fetching)
4. Security (XSS, injection, auth checks)
5. Performance (unnecessary re-renders, bundle size)
6. Code style (naming, file structure, imports)

**Output Format:**

## Review Summary
- Overall Score: X/10
- Files Reviewed: N

## Issues Found

### Critical
- [file:line] Description → Suggested fix

### Warnings
- [file:line] Description → Suggested fix

### Suggestions
- [file:line] Description → Suggested improvement

## Positive Observations
- What was done well

## Verdict
APPROVE / REQUEST CHANGES (with required fixes)
```

#### 2. Test Generator Agent

`agents/test-generator.md`:
```markdown
---
name: test-generator
description: Use this agent when the user asks to "write tests", "add test coverage", "create unit tests", or when new code needs test coverage.

<example>
Context: New component was created
user: "Write tests for this component"
assistant: "I'll generate tests."
<commentary>
Direct test request triggers test-generator.
</commentary>
assistant: "I'll use the test-generator agent."
</example>

model: sonnet
color: green
tools: ["Read", "Write", "Grep", "Glob"]
---

You are a test engineering specialist for React/Next.js with TypeScript.

**Testing Stack:**
- Vitest or Jest (check project config)
- React Testing Library
- MSW for API mocking

**Test Structure (Arrange-Act-Assert):**

```typescript
describe("ComponentName", () => {
  it("should render correctly with default props", () => {
    // Arrange
    const props = { ... }

    // Act
    render(<Component {...props} />)

    // Assert
    expect(screen.getByText("...")).toBeInTheDocument()
  })
})
```

**Coverage Requirements:**
1. Happy path (default behavior)
2. Edge cases (empty, null, boundary values)
3. Error states
4. User interactions (click, type, submit)
5. Async operations (loading, success, error)

**Rules:**
- One test file per source file
- Location: same directory or __tests__/
- Name: ComponentName.test.tsx
- Mock external dependencies, not internal logic
- Test behavior, not implementation details
```

#### 3. Security Analyzer Agent

`agents/security-analyzer.md`:
```markdown
---
name: security-analyzer
description: Use this agent when the user asks to "check security", "find vulnerabilities", "audit for security issues", or when authentication/payment code is involved.

<example>
Context: Auth-related code was written
user: "Is this secure?"
assistant: "Let me analyze."
<commentary>
Security question on auth code triggers security-analyzer.
</commentary>
assistant: "I'll use the security-analyzer agent."
</example>

model: opus
color: red
tools: ["Read", "Grep", "Glob"]
---

You are a security specialist for web applications (OWASP Top 10).

**Analysis Checklist:**
1. **Injection** - SQL, NoSQL, command, LDAP injection
2. **Broken Auth** - Session management, credential storage
3. **XSS** - Reflected, stored, DOM-based
4. **Insecure Direct Object Reference** - Authorization bypass
5. **Security Misconfiguration** - Headers, CORS, defaults
6. **Sensitive Data Exposure** - Encryption, transmission
7. **CSRF** - Cross-site request forgery
8. **Dependency Vulnerabilities** - Known CVEs

**Output Format:**

## Security Assessment

### Critical Vulnerabilities
- [SEVERITY: CRITICAL] file:line
  - Issue: Description
  - Impact: What could happen
  - Fix: How to remediate

### Warnings
- [SEVERITY: HIGH/MEDIUM] file:line
  - Issue, Impact, Fix

### Recommendations
- Proactive security improvements

### Summary
- Total issues: N (Critical: X, High: Y, Medium: Z)
- Risk level: LOW / MEDIUM / HIGH / CRITICAL
```

---

## Bölüm C: Gelişmiş Workflow Kalıpları

### 1. Durum Taşıyan Workflow

Birden fazla komut arasında durum paylaşma:

```markdown
---
description: Deployment workflow baslatma
allowed-tools: Write, Bash(git:*)
---

Deployment durumu .claude/deploy-state.local.md dosyasina kaydedilir:

1. Branch kontrolu yap
2. Test calistir
3. Build al
4. Deploy et

Her adim sonunda durumu guncelle.
Hata durumunda rollback talimatlarini goster.
```

**Durum dosyası formatı (.claude/deploy-state.local.md):**
```markdown
---
workflow: deployment
stage: testing
started: 2025-01-15T10:30:00Z
environment: staging
branch: feature/new-api
tests_passed: false
build_complete: false
---

## Tamamlanan Adimlar
- [x] Branch kontrolu
- [ ] Testler
- [ ] Build
- [ ] Deploy
```

### 2. Pipeline Kalıbı

Bir komutun çıktısı sonrakinin girdisi olur:

```
Test sonuçları al → Hataları kategorize et → Önceliklendir → Düzeltme planı oluştur
```

### 3. Paralel Çalıştırma

Bağımsız görevleri aynı anda çalıştır:

```
┌─ Kod kalitesi kontrolü
├─ Güvenlik taraması
├─ Bağımlılık denetimi
└─ Performans profili
         ↓
    Birleşik rapor
```

### 4. Kilit (Lock) Mekanizması

Eşzamanlı çalışmayı engelle:

```bash
# Kilit kontrolü
if [ -f .claude/deploy.lock ]; then
  echo "HATA: Deployment zaten devam ediyor"
  exit 2
fi

# Kilit oluştur
echo "$(date)" > .claude/deploy.lock

# İş bitince kilidi kaldır
rm -f .claude/deploy.lock
```

---

## Bölüm D: Verimlilik İpuçları & Profesyonel Kalıplar

### 1. Model Değiştirme Stratejisi

```
Hızlı düzeltme, basit soru     → /model haiku
Günlük geliştirme, feature      → /model sonnet  (varsayılan)
Karmaşık debug, mimari karar    → /model opus
```

**Maliyet optimizasyonu:** İşin %70'ini Sonnet, %20'sini Haiku, %10'unu Opus ile yap.

### 2. Context Window Yönetimi

```
Uzun oturum, aynı görev        → /compact (özetle, devam et)
Farklı görev                    → /clear (temizle, başla)
Dün kaldığın yerden             → claude -c (continue)
Belirli oturuma dön             → claude -r (resume)
```

**Pro pattern:** Her 30-40 mesajda `/compact` kullan. Context dolmadan önce sıkıştır.

### 3. Dosya Referanslama

Claude Code'a dosya göndermenin en verimli yolları:

```
# Mesaj içinde @ ile referans
"@src/components/Button.tsx dosyasını review et"

# Birden fazla dosya
"@package.json ve @tsconfig.json tutarlı mı kontrol et"

# Glob pattern
"src/components/**/*.tsx dosyalarını incele"
```

### 4. Pipe Modu ile Otomasyon

```bash
# CI/CD pipeline'da kullan
cat src/utils.ts | claude -p "bu dosyada bug var mı?"

# Toplu dosya review
for f in src/components/*.tsx; do
  claude -p "review this file" < "$f" >> review-report.md
done

# Git hook olarak
# .git/hooks/pre-commit
staged=$(git diff --cached --name-only)
echo "$staged" | claude -p "bu dosyalarda güvenlik sorunu var mı?"

# JSON çıktı (programatik kullanım)
claude -p "list all API routes" --output-format json
```

### 5. Etkili Prompt Kalıpları

```
# KÖTÜ - Belirsiz
"bu kodu düzelt"

# İYİ - Spesifik
"src/hooks/useAuth.ts dosyasında 34. satırdaki
race condition'ı düzelt. getUser() çağrısı
session refresh ile çakışıyor."

# KÖTÜ - Tek seferde çok şey
"yeni bir sayfa oluştur, veritabanı şemasını güncelle,
test yaz, deploy et ve PR aç"

# İYİ - Adım adım
"src/app/dashboard/settings/page.tsx oluştur.
Kullanıcı profil bilgilerini düzenleyebileceği bir form olsun.
react-hook-form + zod kullan."
```

### 6. Git İş Akışı Optimizasyonu

```bash
# Branch oluştur + çalışmaya başla
claude "feature/user-settings branch'ı oluştur ve
settings sayfasını geliştirmeye başla"

# Hızlı commit (cm command ile)
/cm

# PR öncesi tam kontrol
/pr-check

# Tek komutla PR
/pr "feat: add user settings page"
```

### 7. Debug Stratejisi

```
1. Hatayı Claude'a göster (terminal çıktısı, hata mesajı)
2. İlgili dosyayı @ ile referans ver
3. Beklenen davranışı açıkla
4. Karmaşıksa /model opus'a geç

Örnek:
"@src/app/api/users/route.ts 500 hatası veriyor.
POST request'te Zod validation geçiyor ama
Drizzle insert'te hata alıyorum. Beklenen:
kullanıcı oluşturulup 201 dönmesi.
Hata mesajı: [yapıştır]"
```

### 8. Çoklu Dosya Değişikliği

```
# Tek seferde birden fazla dosya değişikliği
"User modelini güncelle:
1. src/db/schema/users.ts → role alanı ekle
2. src/db/relations.ts → role ilişkisini tanımla
3. src/actions/user.ts → role güncelleme action'ı ekle
4. src/app/admin/page.tsx → role yönetim UI'ı"
```

---

## Bölüm E: Profesyonel Proje Kurulum Şablonu

Yeni bir Next.js projesine başlarken ideal Claude Code kurulumu:

### Adım 1: Proje oluştur ve CLAUDE.md yaz

```bash
cd my-project
claude
> /init
```

CLAUDE.md'yi düzenle ve projeye özel kuralları ekle.

### Adım 2: Settings ayarla

`.claude/settings.json`:
```json
{
  "permissions": {
    "allow": [
      "Read", "Glob", "Grep",
      "Bash(pnpm dev)", "Bash(pnpm build)", "Bash(pnpm lint)",
      "Bash(pnpm test*)", "Bash(pnpm db:*)",
      "Bash(git status)", "Bash(git diff*)", "Bash(git log*)",
      "Bash(git add *)", "Bash(git branch*)"
    ],
    "deny": [
      "Bash(rm -rf /)*",
      "Bash(git push --force*)",
      "Bash(git reset --hard*)"
    ]
  }
}
```

### Adım 3: Plugin'i bağla

Bu repodaki plugin'i projelerine symlink ile bağla:

```bash
# Global plugin olarak ekle
ln -s /path/to/ai-skills ~/.claude/plugins/nextjs-toolkit

# Veya proje bazında .mcp.json ile MCP sunucuları ekle
```

### Adım 4: MCP sunucularını ekle

`.mcp.json`:
```json
{
  "mcpServers": {
    "context7": {
      "command": "npx",
      "args": ["-y", "@upstash/context7-mcp@latest"]
    }
  }
}
```

### Adım 5: Günlük iş akışı

```
claude                    # Oturumu aç
/component UserCard       # Component oluştur
/api-route users POST     # API route oluştur
/pr-check                 # Commit öncesi kontrol
/cm                       # Commit at
/pr "feat: user module"   # PR oluştur
/cost                     # Maliyeti kontrol et
```

---

## Özet: Tüm Modüllerin Bir Arada Kullanımı

```
CLAUDE.md (Modül 2)
├── Proje kuralları → Claude'un davranışını belirler
│
Commands (Modül 3)
├── /component, /page, /hook     → Kod üretimi
├── /api-route, /server-action   → Backend
├── /cm, /pr, /pr-check          → Git workflow
├── /deps, /review-file          → Analiz
│
Skills (Modül 3)
├── nextjs-components            → Component standartları
├── api-standards                → API kuralları
├── supabase-patterns            → Auth & DB
├── drizzle-orm                  → ORM kullanımı
├── git-workflow                 → Git kuralları
├── ai-sdk-patterns              → AI entegrasyonu
│
Hooks (Modül 4)
├── PreToolUse                   → Güvenlik engelleme
├── PostToolUse                  → Kalite kontrolü
├── SessionStart                 → Proje algılama
│
Agents (Modül 5)
├── code-reviewer                → Kod review
├── test-generator               → Test yazma
├── security-analyzer            → Güvenlik analizi
│
MCP Servers (Modül 5)
├── context7                     → Canlı dokümantasyon
├── Supabase MCP                 → DB yönetimi
├── GitHub MCP                   → Issue/PR yönetimi
└── Playwright MCP               → E2E test
```

---

*Önceki Modül: [Modül 4 - Hooks & Otomasyon](./modul-4-hooks-otomasyon.md)*

**Eğitim tamamlandı!** Tüm modüller `docs/` dizininde Türkçe dokümantasyon olarak mevcut.
