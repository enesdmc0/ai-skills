# Modül 4: Hooks & Otomasyon

> Claude Code'da olaylara tepki veren otomatik kurallar, güvenlik politikaları ve iş akışı otomasyonları oluşturma rehberi.

---

## Hooks Nedir?

Hooks, Claude Code'da belirli olaylar gerçekleştiğinde **otomatik olarak çalışan** script'ler veya prompt'lardır. Bir "olay dinleyici" gibi düşün:

```
Olay gerçekleşir → Hook tetiklenir → Aksiyon alınır
```

**Gerçek hayat örnekleri:**
- Claude `rm -rf` yazınca → Hook engeller (güvenlik)
- Claude dosya düzenlediğinde → Hook console.log kontrolü yapar (kalite)
- Claude görevi bitirmek istediğinde → Hook test çalışıp çalışmadığını kontrol eder (doğrulama)
- Oturum başladığında → Hook proje tipini algılar ve bağlam yükler (context)

---

## Hook Olayları (Events)

| Olay | Ne Zaman Tetiklenir | Kullanım Alanı |
|------|---------------------|----------------|
| **PreToolUse** | Herhangi bir araç çalışmadan ÖNCE | Doğrulama, engelleme, input değiştirme |
| **PostToolUse** | Araç çalıştıktan SONRA | Sonuç kontrolü, loglama, geri bildirim |
| **Stop** | Claude görevi bitirmek istediğinde | Tamamlanma doğrulama, test kontrolü |
| **SubagentStop** | Alt agent durmak istediğinde | Alt görev doğrulama |
| **UserPromptSubmit** | Kullanıcı mesaj gönderdiğinde | Bağlam ekleme, prompt doğrulama |
| **SessionStart** | Oturum başladığında | Proje algılama, ortam değişkenleri |
| **SessionEnd** | Oturum kapandığında | Temizlik, loglama |
| **PreCompact** | Context sıkıştırılmadan önce | Kritik bilgileri koruma |
| **Notification** | Claude bildirim gönderdiğinde | Bildirim loglama |

---

## İki Hook Tipi

### 1. Prompt Hook (Önerilen)

Claude'un kendisi karar verir. LLM gücüyle akıllı, bağlama duyarlı değerlendirme yapar.

```json
{
  "type": "prompt",
  "prompt": "Evaluate if this tool use is appropriate: $TOOL_INPUT",
  "timeout": 30
}
```

**Ne zaman kullan:**
- Karmaşık karar gerektiren durumlar
- Bağlama göre değişen kurallar
- Edge case'lerin çok olduğu senaryolar

### 2. Command Hook

Bash script çalıştırır. Hızlı, deterministik kontroller için.

```json
{
  "type": "command",
  "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/validate.sh",
  "timeout": 60
}
```

**Ne zaman kullan:**
- Basit, hızlı kontroller (dosya varlığı, pattern arama)
- Harici araç çalıştırma (lint, test)
- Deterministik doğrulamalar

---

## Hook Yapılandırma Formatı

### Konum 1: Plugin İçinde (hooks/hooks.json)

```json
{
  "description": "Next.js geliştirme güvenlik hook'ları",
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [
          {
            "type": "prompt",
            "prompt": "Komut: $TOOL_INPUT. Güvenlik riski var mı kontrol et.",
            "timeout": 30
          }
        ]
      }
    ],
    "Stop": [
      {
        "matcher": "*",
        "hooks": [
          {
            "type": "prompt",
            "prompt": "Kod değişikliği yapıldıysa testler çalıştı mı kontrol et."
          }
        ]
      }
    ]
  }
}
```

### Konum 2: Settings İçinde (~/.claude/settings.json)

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {
            "type": "command",
            "command": "bash ~/scripts/check-sensitive-files.sh"
          }
        ]
      }
    ]
  }
}
```

---

## Matcher (Eşleştirici) Sistemi

Matcher, hook'un hangi araçlar için tetikleneceğini belirler:

```json
// Tek araç
"matcher": "Write"

// Birden fazla araç (pipe ile)
"matcher": "Read|Write|Edit"

// Tüm araçlar (wildcard)
"matcher": "*"

// Sadece Bash
"matcher": "Bash"

// Regex pattern
"matcher": "mcp__.*__delete.*"

// Tüm MCP araçları
"matcher": "mcp__.*"
```

**Matcher büyük-küçük harf duyarlıdır!**

---

## Hook Aksiyonları ve Çıktı Formatı

### PreToolUse Çıktısı

```json
{
  "hookSpecificOutput": {
    "permissionDecision": "allow",
    "updatedInput": { "field": "modified_value" }
  },
  "systemMessage": "Claude'a gösterilecek açıklama"
}
```

**İzin kararları:**
| Karar | Etki |
|-------|------|
| `"allow"` | Aracı çalıştır |
| `"deny"` | Aracı engelle |
| `"ask"` | Kullanıcıya sor (izin modu ne olursa olsun) |

### Stop Hook Çıktısı

```json
{
  "decision": "approve",
  "reason": "Testler başarıyla çalıştı"
}
```

veya

```json
{
  "decision": "block",
  "reason": "Testler henüz çalıştırılmadı"
}
```

### Exit Code'lar

| Kod | Anlam | Etki |
|-----|-------|------|
| `0` | Başarılı | stdout gösterilir |
| `2` | Engelleyici hata | stderr Claude'a iletilir |
| Diğer | Engelleyici olmayan hata | Uyarı olarak gösterilir |

---

## Hook Input Formatı (stdin)

Her hook stdin üzerinden JSON alır:

```json
{
  "session_id": "abc123",
  "transcript_path": "/path/to/transcript.txt",
  "cwd": "/current/working/dir",
  "permission_mode": "ask",
  "hook_event_name": "PreToolUse",
  "tool_name": "Write",
  "tool_input": {
    "file_path": "/src/components/Button.tsx",
    "content": "..."
  }
}
```

**Olaya göre ek alanlar:**
- **PreToolUse/PostToolUse:** `tool_name`, `tool_input`, `tool_result`
- **UserPromptSubmit:** `user_prompt`
- **Stop/SubagentStop:** `reason`

### Prompt İçinde Kullanılabilen Değişkenler

| Değişken | Açıklama |
|----------|----------|
| `$TOOL_INPUT` | Araca gönderilen girdi |
| `$TOOL_RESULT` | Araçtan dönen sonuç |
| `$USER_PROMPT` | Kullanıcının yazdığı mesaj |
| `$TRANSCRIPT_PATH` | Konuşma transcript dosya yolu |
| `$SESSION_ID` | Oturum kimliği |
| `$CWD` | Çalışma dizini |

### Ortam Değişkenleri (Command Hook'lar İçin)

| Değişken | Açıklama |
|----------|----------|
| `$CLAUDE_PROJECT_DIR` | Proje kök dizini |
| `$CLAUDE_PLUGIN_ROOT` | Plugin dizini (portatif yollar için) |
| `$CLAUDE_ENV_FILE` | Ortam değişkeni dosyası (SessionStart) |

---

## Gerçek Dünya Örnekleri

### 1. Tehlikeli rm Komutlarını Engelle

```json
{
  "PreToolUse": [
    {
      "matcher": "Bash",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "Komut: $TOOL_INPUT.command\n\nBu komut 'rm -rf' veya 'rm -r' içeriyorsa:\n1. Silinecek yolun güvenli olduğunu doğrula\n2. Proje dizini dışına çıkmıyorsa izin ver\n3. node_modules, .next, dist gibi build artifact'leri silinebilir\n4. src/, app/, components/ gibi kaynak kodları SİLİNEMEZ\n\nKararını 'approve' veya 'deny' olarak ver."
        }
      ]
    }
  ]
}
```

### 2. Hassas Dosya Yazma Kontrolü

```json
{
  "PreToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "Dosya yolu: $TOOL_INPUT.file_path\n\nKontrol et:\n1. .env, .env.local, credentials, secrets dosyası mı?\n2. Sistem dizini mi (/etc, /usr)?\n3. Path traversal (..) içeriyor mu?\n\nHassas dosyaysa 'deny', güvenliyse 'approve' döndür."
        }
      ]
    }
  ]
}
```

### 3. Test Zorunluluğu (Stop Hook)

```json
{
  "Stop": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "Transcript'i incele: $TRANSCRIPT_PATH\n\nKod değişikliği yapıldıysa (Write veya Edit araçları kullanıldıysa):\n1. Test komutları çalıştırıldı mı? (pnpm test, npm test, jest, vitest)\n2. Build başarılı mı? (pnpm build)\n3. Lint hatası yok mu? (pnpm lint)\n\nTestler çalışmadıysa 'block' ile 'Testler çalıştırılmalı' mesajı döndür.\nHer şey tamamsa 'approve' döndür."
        }
      ]
    }
  ]
}
```

### 4. console.log Uyarısı

```json
{
  "PostToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "prompt",
          "prompt": "Yazılan/düzenlenen dosya içeriği: $TOOL_RESULT\n\nconsole.log ifadesi varsa Claude'a uyar: 'console.log tespit edildi. Production'a gitmeden kaldırılmalı.'\n\nYoksa sessizce geç."
        }
      ]
    }
  ]
}
```

### 5. Oturum Başlangıcında Proje Algılama

```json
{
  "SessionStart": [
    {
      "matcher": "*",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/detect-project.sh"
        }
      ]
    }
  ]
}
```

**scripts/detect-project.sh:**
```bash
#!/bin/bash
set -euo pipefail

cd "$CLAUDE_PROJECT_DIR" || exit 1

if [ -f "next.config.ts" ] || [ -f "next.config.js" ] || [ -f "next.config.mjs" ]; then
  echo "Next.js projesi algılandı"
  echo "export PROJECT_TYPE=nextjs" >> "$CLAUDE_ENV_FILE"

  if [ -f "drizzle.config.ts" ]; then
    echo "Drizzle ORM algılandı"
    echo "export HAS_DRIZZLE=true" >> "$CLAUDE_ENV_FILE"
  fi

  if grep -q "supabase" package.json 2>/dev/null; then
    echo "Supabase algılandı"
    echo "export HAS_SUPABASE=true" >> "$CLAUDE_ENV_FILE"
  fi
fi

# Paket yöneticisini algıla
if [ -f "pnpm-lock.yaml" ]; then
  echo "export PKG_MANAGER=pnpm" >> "$CLAUDE_ENV_FILE"
elif [ -f "bun.lockb" ]; then
  echo "export PKG_MANAGER=bun" >> "$CLAUDE_ENV_FILE"
elif [ -f "yarn.lock" ]; then
  echo "export PKG_MANAGER=yarn" >> "$CLAUDE_ENV_FILE"
else
  echo "export PKG_MANAGER=npm" >> "$CLAUDE_ENV_FILE"
fi
```

### 6. Build Doğrulama (Post-Edit)

```json
{
  "PostToolUse": [
    {
      "matcher": "Write|Edit",
      "hooks": [
        {
          "type": "command",
          "command": "bash ${CLAUDE_PLUGIN_ROOT}/scripts/type-check.sh",
          "timeout": 120
        }
      ]
    }
  ]
}
```

**scripts/type-check.sh:**
```bash
#!/bin/bash
set -euo pipefail

input=$(cat)
file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

# Sadece TypeScript/JavaScript dosyaları için çalış
if [[ "$file_path" == *.ts ]] || [[ "$file_path" == *.tsx ]]; then
  cd "$CLAUDE_PROJECT_DIR" || exit 1

  # Hızlı tip kontrolü (sadece değişen dosya)
  if command -v npx &> /dev/null; then
    result=$(npx tsc --noEmit --pretty 2>&1 | head -20)
    if [ $? -ne 0 ]; then
      echo "{\"systemMessage\": \"TypeScript hataları tespit edildi:\\n$result\"}"
      exit 0
    fi
  fi
fi

echo "{\"continue\": true, \"suppressOutput\": true}"
```

---

## Hookify: Basitleştirilmiş Hook Sistemi

Hookify, tam JSON formatı yerine **Markdown dosyaları** ile hook tanımlama imkanı sunar. Daha basit senaryolar için idealdir.

### Hookify Dosya Formatı

Konum: `.claude/hookify.{kural-adi}.local.md`

```markdown
---
name: kural-adi
enabled: true
event: bash|file|stop|prompt|all
pattern: regex-pattern
action: warn|block
---

Hook tetiklendiğinde Claude'a gösterilecek mesaj.
Markdown formatı desteklenir.
```

### Frontmatter Alanları

| Alan | Zorunlu | Değerler | Açıklama |
|------|---------|----------|----------|
| `name` | Evet | kebab-case string | Benzersiz kural kimliği |
| `enabled` | Evet | true/false | Kural aktif mi |
| `event` | Evet | bash, file, stop, prompt, all | Hangi olayda tetiklenir |
| `action` | Hayır | warn (varsayılan), block | Uyar mı engelle mi |
| `pattern` | Hayır* | regex | Basit tek koşul |
| `conditions` | Hayır* | array | Gelişmiş çoklu koşul |

*`pattern` veya `conditions`'dan biri gerekli

### Hookify Condition Sistemi

```yaml
conditions:
  - field: file_path        # Kontrol edilecek alan
    operator: regex_match   # Operatör
    pattern: \.env$         # Değer
```

**Alanlar (field):**
| Event | Kullanılabilir Alanlar |
|-------|----------------------|
| `bash` | `command` |
| `file` | `file_path`, `new_text`, `old_text`, `content` |
| `prompt` | `user_prompt` |
| `stop` | `transcript` |

**Operatörler:**
| Operatör | Açıklama |
|----------|----------|
| `regex_match` | Regex ile eşleştir |
| `contains` | İçeriyor mu |
| `equals` | Tam eşit mi |
| `not_contains` | İçermiyor mu |
| `starts_with` | İle başlıyor mu |
| `ends_with` | İle bitiyor mu |

### Hookify Örnekleri

#### console.log Uyarısı

`.claude/hookify.console-log.local.md`:
```markdown
---
name: warn-console-log
enabled: true
event: file
pattern: console\.log\(
action: warn
---

console.log tespit edildi. Production'a gitmeden önce kaldır veya
proper logging kütüphanesi kullan.
```

#### .env Dosyası Koruması

`.claude/hookify.env-protection.local.md`:
```markdown
---
name: block-env-edit
enabled: true
event: file
action: block
conditions:
  - field: file_path
    operator: regex_match
    pattern: \.env$|\.env\.local$|\.env\.production$
---

.env dosyaları Claude tarafından düzenlenemez.
Ortam değişkenlerini manuel olarak düzenle.
```

#### Test Zorunluluğu

`.claude/hookify.require-tests.local.md`:
```markdown
---
name: require-tests
enabled: true
event: stop
action: block
conditions:
  - field: transcript
    operator: not_contains
    pattern: pnpm test|npm test|vitest|jest
---

Kod değişikliği yapıldı ama test çalıştırılmadı!

Durma ve şu komutlardan birini çalıştır:
- `pnpm test`
- `pnpm vitest`
```

---

## Hook'ları Plugin'e Ekleme

Mevcut plugin'imize hook'lar ekleyelim:

### Plugin Yapısına Entegrasyon

```
nextjs-fullstack-toolkit/
├── .claude-plugin/
│   └── plugin.json
├── commands/
├── skills/
├── hooks/                    ← YENİ
│   └── hooks.json
└── scripts/                  ← YENİ (hook script'leri)
    ├── detect-project.sh
    └── type-check.sh
```

---

## Performans ve Best Practices

### Hook Çalışma Modeli

- Eşleşen tüm hook'lar **paralel** çalışır (sıralı değil)
- Hook'lar birbirinin çıktısını görmez
- Session başında yüklenir, değişiklik için **yeniden başlatma** gerekir

### Performans İpuçları

1. **Command hook** → hızlı, deterministik kontroller (< 50ms)
2. **Prompt hook** → karmaşık, bağlama duyarlı kararlar
3. Gereksiz hook'ları `enabled: false` yap
4. Timeout değerlerini uygun tut (varsayılan: command 60s, prompt 30s)
5. Matcher'ı mümkün olduğunca dar tut (`*` yerine `Write|Edit`)

### Güvenlik Best Practices

1. **Her zaman değişkenleri tırnak içinde kullan:** `"$file_path"` (injection riski)
2. **Path traversal kontrolü:** `..` içeren yolları reddet
3. **Hassas dosya kontrolü:** `.env`, credentials, secrets
4. **set -euo pipefail:** Script başında hata yönetimi
5. **jq ile JSON parse:** stdin'den gelen veriyi güvenli parse et

### Debug İpuçları

```bash
# Debug modu ile başlat
claude --debug

# Hook'ları listele
/hooks

# Hook script'ini manuel test et
echo '{"tool_name":"Write","tool_input":{"file_path":"/test"}}' | \
  bash scripts/validate.sh

# JSON çıktısını doğrula
output=$(bash scripts/hook.sh < test-input.json)
echo "$output" | jq .
```

---

## Özet Tablosu

| Özellik | hooks.json | Hookify (.md) |
|---------|-----------|---------------|
| Format | JSON | Markdown + YAML |
| Karmaşıklık | Yüksek (esnek) | Düşük (basit) |
| Hook tipi | prompt + command | Sadece prompt |
| Çoklu koşul | Manuel | conditions array |
| Script desteği | Evet (command tipi) | Hayır |
| Kullanım | Plugin içi / settings | Proje bazlı |
| En uygun | Karmaşık, paylaşılabilir kurallar | Hızlı, proje özel kurallar |

### Ne Zaman Hangisini Kullan?

- **Basit kural, tek proje** → Hookify (`.claude/hookify.*.local.md`)
- **Paylaşılacak, karmaşık kurallar** → hooks.json (plugin içi)
- **Script çalıştırma gerekiyor** → hooks.json (command tipi)
- **LLM tabanlı akıllı karar** → hooks.json (prompt tipi)

---

*Önceki Modül: [Modül 3 - Custom Skills](./modul-3-custom-skills.md)*
*Sonraki Modül: [Modül 5 - İleri Seviye Kullanım](./modul-5-ileri-seviye.md)*
