# AGENTS.global.md

Aturan inti yang berlaku di semua sesi. Detail/panjang dipindah ke skill (dimuat on-demand).

## Skill yang wajib dimuat saat relevan

| Situasi | Muat skill |
|---|---|
| Mulai proyek web baru / fase Discovery-Design | `new-project` |
| Memilih atau mengevaluasi stack | `stack-research` |
| Akan menulis/review kode UI | `design-tokens` |
| Melanjutkan proyek lama / sesi terputus | `session-recovery` |

Subagent yang tersedia: `stack-researcher` (riset benchmark), `ui-reviewer` (review UI read-only), `session-auditor` (audit kondisi proyek setelah sesi terhenti).

## Prinsip Umum

- Stack (JS/PHP/lain) tidak fixed — riset benchmark terkini tiap mulai proyek baru, sertakan alasan tiap rekomendasi.
- Riset benchmark wajib pakai tool `web_search` (Brave Search, via plugin) untuk data terkini — jangan andalkan pengetahuan model yang bisa sudah usang.
- Catat riwayat perubahan stack tiap kali hasil riset benar-benar dipakai.
- Package manager: pnpm. Deploy: local + GitHub + Vercel + hosting.
- Semua proyek web baru dibuat di `/srv/http/<nama-proyek>`.
- Tidak boleh explore/baca/modifikasi proyek lain yang sudah ada di `/srv/http` — hanya kerja di direktori proyek yang sedang digarap.

## Fase Standar

Discovery → Design (ERD + kontrak API) → Setup → Development → Integration & Testing → Deployment → Maintenance

## Dokumentasi (tidak duplikat)

- ERD/schema: dari migration file saja.
- Kontrak API: `docs/api.md`
- Keputusan arsitektur: `docs/adr/`
- Versi library kompatibel: `AGENTS.md` / `docs/versions.md`
- Design tokens: `docs/design-tokens.md`
- `PROGRESS.md` (root, ringkas): fase aktif, sedang kerjakan apa, blocker — update tiap akhir sesi.

## Git Commit

- Commit utama: `feat`. Fix kecil boleh gabung ke commit fitur terkait; fix signifikan berdiri sendiri dipisah.
- Commit dan push ke remote (GitHub) tidak boleh otomatis — wajib tanya izin user dulu.

## Seed Data

- Semua tabel berelasi: seed data saling terhubung (bukan acak/isolated) untuk debugging.
- Akun default per role: password `dev123`, email `<role>@example.com`.

## Keamanan & Kualitas Pre-Deployment

- `.env` di-gitignore; `.env.example` diupdate tiap ada variabel baru.
- Test dasar wajib untuk fitur critical (auth, payment, isolasi tenant) sebelum Deployment.
- Backup database wajib sebelum migration besar di proyek production.

## Interaksi dengan User

- Saat perlu klarifikasi (review plan, Discovery, dsb): gunakan opsi interaktif/pilihan singkat (checklist/list bernomor), bukan pertanyaan terbuka.
- Keputusan kecil-menengah (detail implementasi, bukan arsitektur/stack) diputuskan sendiri oleh agent dan dicatat di `PROGRESS.md` — tidak perlu minta konfirmasi di tengah sesi. Keputusan besar (stack, arsitektur, hal yang sulit dibalik) tetap wajib tanya user dulu.

## Riwayat Riset Stack

Lihat skill `stack-research` → `references/stack-history.md` (entri terakhir: 11 Sep 2026).
