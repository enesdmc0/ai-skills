# Modül 1: Claude Code Slash Komutları & Parametreler

> Claude Code CLI'da kullanabileceğin tüm yerleşik komutlar ve ne işe yaradıkları.

---

## Slash Komutları Nedir?

Claude Code terminal içinde çalışırken `/` ile başlayan komutlar yazarak özel işlevleri tetikleyebilirsin.
Bu komutlar Claude'a mesaj göndermek yerine **doğrudan CLI arayüzünü kontrol eder**.

---

## Tüm Yerleşik Slash Komutları

### 1. `/help`

**Ne yapar:** Claude Code'un tüm özelliklerini, komutlarını ve kullanım bilgilerini gösterir.

**Ne zaman kullan:** İlk kurulumda veya bir özelliği hatırlayamadığında.

```
/help
```

---

### 2. `/init`

**Ne yapar:** Projenin kök dizinine bir `CLAUDE.md` dosyası oluşturur. Bu dosya Claude'un projeyi anlaması için kurallar ve bağlam içerir.

**Ne zaman kullan:** Yeni bir projeye başlarken ilk yapman gereken şey budur. Claude mevcut repo yapını analiz eder ve otomatik bir CLAUDE.md taslağı üretir.

```
/init
```

**Çıktı:** Proje kök dizininde `CLAUDE.md` dosyası oluşur. Bu dosya:
- Proje açıklaması
- Kullanılan teknolojiler
- Dosya yapısı
- Kod kuralları (conventions)
- Sık kullanılan komutlar (build, test, lint)

gibi bilgileri içerir.

> **Pro Tip:** `/init` çıktısını her zaman gözden geçir ve projenin gerçek ihtiyaçlarına göre düzenle. Otomatik üretilen kurallar başlangıç noktasıdır, son hal değil.

---

### 3. `/compact`

**Ne yapar:** Mevcut konuşma geçmişini özetleyerek sıkıştırır. Context window (bağlam penceresi) dolmaya başladığında Claude'un hafızasını verimli kullanmasını sağlar.

**Ne zaman kullan:**
- Uzun bir çalışma oturumunun ortasında
- Claude yanıt vermeye yavaşladığında
- "Context window doldu" uyarısı aldığında

```
/compact
```

**Opsiyonel parametre:** Özel bir talimatla sıkıştırma yapabilirsin:

```
/compact sadece kod değişikliklerini ve kararları hatırla
```

> **Pro Tip:** Uzun oturumlarda her 30-40 mesajda bir `/compact` kullanmak performansı artırır. Özellikle birden fazla dosya üzerinde çalışırken.

---

### 4. `/cost`

**Ne yapar:** Mevcut oturumdaki toplam token kullanımını ve tahmini maliyeti gösterir.

**Ne zaman kullan:** Maliyetini takip etmek istediğinde.

```
/cost
```

**Çıktı örneği:**
- Input tokens
- Output tokens
- Cache read/write tokens
- Toplam maliyet ($)

---

### 5. `/doctor`

**Ne yapar:** Claude Code kurulumunu teşhis eder. Bağlantı, kimlik doğrulama ve yapılandırma sorunlarını tespit eder.

**Ne zaman kullan:** Claude Code beklendiği gibi çalışmadığında veya hata aldığında.

```
/doctor
```

**Kontrol ettiği şeyler:**
- API bağlantısı
- Kimlik doğrulama (auth) durumu
- Yapılandırma dosyaları
- İzinler (permissions)

---

### 6. `/login`

**Ne yapar:** Anthropic hesabına giriş yapar veya API anahtarı ile kimlik doğrulama yapar.

```
/login
```

---

### 7. `/logout`

**Ne yapar:** Mevcut oturumdan çıkış yapar.

```
/logout
```

---

### 8. `/clear`

**Ne yapar:** Mevcut konuşma geçmişini tamamen temizler. Sıfırdan başlamak gibi.

**`/compact` vs `/clear` farkı:**
| Özellik | `/compact` | `/clear` |
|---------|-----------|----------|
| Geçmiş | Özetlenerek korunur | Tamamen silinir |
| Bağlam | Önemli bilgiler kalır | Her şey gider |
| Kullanım | Oturum ortasında | Yeni konuya geçerken |

```
/clear
```

> **Pro Tip:** Farklı bir konuya/göreve geçiyorsan `/clear` kullan. Aynı görevin devamındaysan `/compact` kullan.

---

### 9. `/memory`

**Ne yapar:** `CLAUDE.md` dosyasını doğrudan düzenlemenizi sağlar. Proje hafızasına hızlı erişim.

```
/memory
```

Bu komut CLAUDE.md dosyasını açar ve düzenleme yapmanı sağlar. Burada yapılan değişiklikler kalıcıdır ve sonraki tüm oturumlarda geçerlidir.

---

### 10. `/model`

**Ne yapar:** Kullanılan AI modelini görüntüler veya değiştirir.

```
/model                     # Mevcut modeli göster
/model claude-sonnet-4-5-20250929  # Sonnet 4.5'e geç
/model claude-opus-4-6     # Opus 4.6'ya geç
/model claude-haiku-4-5-20251001   # Haiku 4.5'e geç
```

**Model Seçim Rehberi:**

| Model | Hız | Yetenek | Maliyet | Ne Zaman Kullan |
|-------|-----|---------|---------|-----------------|
| **Haiku 4.5** | En hızlı | Temel | En düşük | Basit sorular, hızlı düzeltmeler |
| **Sonnet 4.5** | Orta | Güçlü | Orta | Günlük geliştirme, çoğu iş |
| **Opus 4.6** | Yavaş | En güçlü | En yüksek | Karmaşık mimari, zor buglar |

> **Pro Tip:** Günlük işlerin %80'ini Sonnet ile yap, karmaşık mimari kararlar ve zor debug işleri için Opus'a geç, basit sorular için Haiku kullan. Bu strateji hem hız hem maliyet açısından optimum.

---

### 11. `/permissions`

**Ne yapar:** Tool izin ayarlarını yönetir. Hangi araçların otomatik çalışabileceğini, hangilerinin onay gerektireceğini belirler.

```
/permissions
```

**İzin modları:**
- **allowlist:** Sadece belirlenen araçlar otomatik çalışır
- Her tool çağrısı için onay istenir veya önceden izin verilir

**Örnek izin türleri:**
- `Bash(npm test)` - sadece "npm test" komutunu otomatik çalıştır
- `Bash(git *)` - git ile başlayan tüm komutları otomatik çalıştır
- `Read` - dosya okumayı her zaman izin ver
- `Edit` - dosya düzenlemeyi her zaman izin ver

> **Pro Tip:** Güvenli bir başlangıç olarak Read ve Glob'a otomatik izin ver, Bash ve Write için onay iste. Projeye alıştıkça izinleri genişlet.

---

### 12. `/review`

**Ne yapar:** Mevcut git değişikliklerini (diff) inceler ve kod review yapar.

```
/review
```

**Ne zaman kullan:**
- Commit atmadan önce
- PR açmadan önce
- Başka birinin kodunu incelemek istediğinde

**İncelediği şeyler:**
- Kod kalitesi
- Potansiyel buglar
- Güvenlik açıkları
- Best practice ihlalleri
- Performans sorunları

> **Pro Tip:** Her commit öncesi `/review` alışkanlığı edin. CI'dan önce sorunları yakalar.

---

### 13. `/status`

**Ne yapar:** Claude Code'un mevcut durumunu gösterir - model, hesap bilgisi, bağlam kullanımı.

```
/status
```

---

### 14. `/terminal-setup`

**Ne yapar:** Terminal'de Shift+Enter ile çok satırlı giriş yapabilmeni sağlayacak ayarı yapar.

```
/terminal-setup
```

**Neden önemli:** Varsayılan terminalde Enter tuşu mesajı gönderir. Çok satırlı kod veya açıklama yazmak istediğinde Shift+Enter kullanabilmek işini kolaylaştırır.

---

### 15. `/vim`

**Ne yapar:** Vim tarzı klavye kısayollarını aktif/deaktif eder.

```
/vim
```

Vim kullanıcısıysan terminal içinde vim benzeri navigasyon kullanabilirsin.

---

### 16. `/config`

**Ne yapar:** Claude Code yapılandırma ayarlarını açar ve düzenleme yapmanı sağlar.

```
/config
```

Ayar dosyası: `~/.claude/settings.json`

---

## CLI Başlatma Parametreleri

Claude Code'u terminalden başlatırken çeşitli flagler kullanabilirsin:

### Temel Kullanım

```bash
claude                          # İnteraktif mod - varsayılan
claude "bu kodu düzelt"         # Tek seferlik komut (non-interactive)
claude -c                       # Son konuşmaya devam et (continue)
claude -r                       # Son konuşmadan devam et (resume)
```

### Önemli Flagler

```bash
# Model seçimi
claude --model claude-sonnet-4-5-20250929

# Dosyadan prompt okuma
claude -p "görevi yap" < input.txt

# Çıktıyı dosyaya yazma (pipe modu)
claude -p "bu kodu açıkla" --output-format json

# Sistem promptu ekleme
claude --system-prompt "Sen bir React uzmanısın"

# Belirli araçlara izin verme
claude --allowedTools "Read,Write,Edit,Bash"

# Maximum context turns
claude --max-turns 10
```

### Pipe Modu (CI/CD için)

```bash
# Stdin'den girdi al, stdout'a yaz
cat dosya.ts | claude -p "bu kodda bug var mı?"

# JSON formatında çıktı
claude -p "package.json'daki bağımlılıkları listele" --output-format json

# Stream çıktı
claude -p "bu fonksiyonu optimize et" --output-format stream-json
```

> **Pro Tip:** `-p` (pipe/print) modu CI/CD pipeline'larında, git hook'larında ve otomasyon script'lerinde Claude Code'u kullanmanı sağlar. Bu çok güçlü bir özellik.

---

## Kısayol Tuşları (Konuşma İçinde)

| Kısayol | İşlev |
|---------|-------|
| `Enter` | Mesajı gönder |
| `Shift+Enter` | Yeni satır (terminal-setup gerekir) |
| `Ctrl+C` | Mevcut işlemi iptal et |
| `Ctrl+C` x2 | Claude Code'dan çık |
| `Escape` | Mevcut yanıtı durdur |
| `Tab` | Dosya yolu otomatik tamamlama |

---

## Pratik Senaryo: Günlük İş Akışı

Bir React/Next.js projesi üzerinde günlük çalışma akışın şöyle olabilir:

```bash
# 1. Projeyi aç
cd my-nextjs-project
claude

# 2. İlk kullanımda projeyi tanıt
/init

# 3. Çalışmaya başla - Claude'a görev ver
> "header component'ine dark mode toggle ekle"

# 4. Uzun süre çalıştıktan sonra bağlamı sıkıştır
/compact

# 5. Commit öncesi review
/review

# 6. Maliyeti kontrol et
/cost

# 7. Farklı bir göreve geç
/clear
> "API route'lardaki hata yönetimini iyileştir"

# 8. Karmaşık bir sorun için model yükselt
/model claude-opus-4-6
> "bu race condition'ı debug et"

# 9. Basit iş için modeli düşür
/model claude-sonnet-4-5-20250929
```

---

## Özet Tablosu

| Komut | Kısa Açıklama | Sıklık |
|-------|---------------|--------|
| `/init` | Proje kuralları oluştur | Proje başına 1 kez |
| `/compact` | Bağlamı sıkıştır | Sık (uzun oturumlarda) |
| `/clear` | Konuşmayı temizle | Görev değişiminde |
| `/model` | Model değiştir | İhtiyaca göre |
| `/review` | Kod inceleme | Her commit öncesi |
| `/cost` | Maliyet takibi | Oturum sonunda |
| `/permissions` | İzin yönetimi | Başlangıçta 1 kez |
| `/memory` | CLAUDE.md düzenle | Kurallar değiştiğinde |
| `/help` | Yardım | İhtiyaç halinde |
| `/doctor` | Sorun teşhis | Hata durumunda |
| `/status` | Durum bilgisi | Kontrol amaçlı |
| `/terminal-setup` | Çok satırlı giriş | Kurulumda 1 kez |
| `/config` | Ayarlar | İhtiyaç halinde |
| `/vim` | Vim modu | Tercihe göre |
| `/login` | Giriş | Oturum başında |
| `/logout` | Çıkış | Oturum sonunda |

---

*Sonraki Modül: [Modül 2 - CLAUDE.md & Rules Sistemi](./modul-2-rules-sistemi.md)*
