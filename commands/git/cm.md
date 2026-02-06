---
description: Conventional Commits formatinda commit mesaji olustur
allowed-tools: Bash(git:*)
model: haiku
---

Staged degisikliklere bak:
!`git diff --cached --stat`

Detayli diff:
!`git diff --cached`

Son commit'lere bak (stil icin):
!`git log --oneline -5`

Bu degisiklikler icin Conventional Commits formatinda commit mesaji olustur ve commit'i at.

Format: <type>(<scope>): <description>

Types:
- feat: Yeni ozellik
- fix: Bug duzeltme
- chore: Bakim isleri (deps update, config)
- docs: Dokumantasyon
- style: Kod formatlama (logic degisikligi yok)
- refactor: Kod yeniden yapilandirma
- test: Test ekleme/duzeltme
- perf: Performans iyilestirme
- ci: CI/CD degisiklikleri

Kurallar:
- Baslik 50 karakter alti
- Ingilizce yaz
- Imperative mood kullan ("add" not "added")
- Scope: degisen modul/component adi
- Breaking change varsa body'ye BREAKING CHANGE: ekle
- Birden fazla tur degisiklik varsa en onemli type'i sec

Mesaji yazdir ve git commit komutunu calistir.
