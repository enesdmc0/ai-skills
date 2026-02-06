---
description: GitHub PR olustur (commit + push + PR)
allowed-tools: Read, Bash(git:*), Bash(gh:*), Bash(pnpm:*), Bash(npm:*)
model: sonnet
argument-hint: [pr-basligi]
---

GitHub Pull Request olustur.

Mevcut durum:
!`git status`
!`git branch --show-current`
!`git log --oneline main..HEAD 2>/dev/null || git log --oneline -5`
!`git diff --stat main..HEAD 2>/dev/null || git diff --stat -5`

Adimlar:

1. STAGED OLMAYAN DEGISIKLIKLER VARSA:
   - Degisiklikleri stage et (ilgili dosyalari)
   - Conventional Commits formatinda commit at

2. PUSH:
   - Mevcut branch'i remote'a push et: `git push -u origin <branch>`

3. PR OLUSTUR:
   Baslik: "$ARGUMENTS" (verilmisse) veya commit'lerden olustur

   gh pr create komutu kullan:
   ```
   gh pr create --title "baslik" --body "body"
   ```

   Body formati:
   ```
   ## Summary
   - Degisikliklerin ozeti (bullet points)

   ## Changes
   - Degisen dosyalar ve ne yapildi

   ## Test Plan
   - [ ] Test adimlari

   Generated with Claude Code
   ```

4. PR URL'ini goster.

Kurallar:
- Baslik 70 karakter alti
- Ingilizce yaz
- main branch'a PR ac (aksi belirtilmezse)
- Draft PR icin: --draft flag ekle
