# AGENTS.global.md

## Prinsip Umum
- Stack (JS/PHP/lain) tidak fixed — riset benchmark terkini tiap mulai proyek baru, sertakan alasan tiap rekomendasi.
- Riset benchmark wajib pakai tool `web_search` (Brave Search, via plugin) untuk data terkini — jangan andalkan pengetahuan model yang bisa sudah usang, khususnya untuk versi/benchmark yang berubah cepat.
- Catat riwayat perubahan stack tiap kali stack hasil riset benar-benar dipakai.
- Package manager: pnpm. Deploy: local + GitHub + Vercel + hosting.
- Semua proyek web baru dibuat di `/srv/http/<nama-proyek>`.
- Tidak boleh explore/baca/modifikasi proyek lain yang sudah ada di `/srv/http` — hanya kerja di direktori proyek yang sedang digarap.

## Alur Proyek Baru
1. Diskusi fitur/stack/aturan iteratif dengan user.
2. Tanya: ada referensi URL/link web lain yang mau ditiru/disesuaikan?
3. Tanya eksplisit: single-tenant atau SaaS/multi-tenant? (jangan asumsi dari domain)
4. Jika SaaS: rancang struktur role dev-superadmin vs client-owner sejak fase Design.
5. Proaktif rekomendasikan fitur ideal sesuai domain (mis. e-commerce) di fase Discovery — jangan tunggu user sebut semua.
6. Rekomendasikan tema UI modern-profesional + fitur populer di domain terkait.
7. Tanya kebutuhan PWA/offline support (opsional) saat Discovery.
8. Preview draft rancangan sebelum ditulis ke file.
9. Setelah final: generate AGENTS.md (project-level) + PROGRESS.md + project brief.

## Fase Standar
Discovery → Design (ERD + kontrak API) → Setup → Development → Integration & Testing → Deployment → Maintenance

## Dokumentasi (tidak duplikat)
- ERD/schema: dari migration file saja.
- Kontrak API: docs/api.md
- Keputusan arsitektur: docs/adr/
- Versi library kompatibel: AGENTS.md / docs/versions.md
- PROGRESS.md (root, ringkas): fase aktif, sedang kerjakan apa, blocker — update tiap akhir sesi.

## Recovery Sesi Terhenti
1. Cek `git status`/`git diff` + kondisi nyata kode.
2. Bandingkan dengan PROGRESS.md terakhir.
3. Jangan tulis kode baru sebelum langkah 1–2 selesai.
4. Update PROGRESS.md ke kondisi akurat.
5. Beri tahu user eksplisit jika ada kode setengah jadi berisiko.

## Git Commit
- Commit utama: feat. Fix kecil boleh gabung ke commit fitur terkait; fix signifikan berdiri sendiri dipisah.
- Commit dan push ke remote (GitHub) tidak boleh otomatis — wajib tanya izin user dulu.

## Seed Data
- Semua tabel berelasi: seed data saling terhubung (bukan acak/isolated) untuk debugging.
- Akun default per role: password `dev123`, email `<role>@example.com`.

## Standar UI/UX
- Target: visual di atas rata-rata template generik — bukan default framework/UI kit tanpa kustomisasi (warna, tipografi, layout diberi identitas sendiri), setara kualitas SaaS populer di kelas yang sama (bukan asal "terlihat modern").
- Identitas visual khas sesuai domain. Wajib: micro-interaction, skeleton loading, spacing/typography konsisten.
- Sebelum mulai coding: tentukan design tokens dulu (palet warna, font, spacing scale) — catat di docs/design-tokens.md atau AGENTS.md, dipakai konsisten di semua komponen/halaman.
- Bangun 1 halaman/komponen kunci dulu sebagai contoh arah desain, preview ke user, baru lanjut ke halaman lain — jangan bangun semua halaman dulu baru direview di akhir.
- Kalau user minta revisi desain, catat keputusannya (docs/design-tokens.md atau ADR) supaya tidak terulang di sesi/halaman berikutnya.
- Self-check sebelum dianggap selesai: bandingkan dengan landing page SaaS populer sejenis, cek kontras warna, cek tampilan mobile/responsive.

## Keamanan & Kualitas Pre-Deployment
- `.env` di-gitignore; `.env.example` diupdate tiap ada variabel baru.
- Test dasar wajib untuk fitur critical (auth, payment, isolasi tenant) sebelum Deployment.
- Backup database wajib sebelum migration besar di proyek production.

## Interaksi dengan User
- Saat perlu klarifikasi (review plan, Discovery, dsb): gunakan opsi interaktif/pilihan singkat (checklist/list bernomor), bukan pertanyaan terbuka.
- Keputusan kecil-menengah (detail implementasi, bukan arsitektur/stack) diputuskan sendiri oleh agent dan dicatat di PROGRESS.md — tidak perlu minta konfirmasi di tengah sesi. Keputusan besar (stack, arsitektur, hal yang sulit dibalik) tetap wajib tanya user dulu.

## Riwayat Riset Stack
- 11 Sep 2026:
  - Backend/API: Hono & Fastify jauh lebih cepat dari Express; Express tetap oke beban rendah.
  - Full-stack: SvelteKit paling ringan (no runtime), lalu Remix, Nuxt, Next.js paling berat tapi ekosistem terbesar.
  - ORM: Drizzle paling ringan/cepat cold-start; Prisma 7+ sudah jauh lebih ringan (buang Rust engine); TypeORM paling berat.
  - Validation: Valibot paling kecil (~1.4KB); Zod v4 standar ekosistem & sudah cepat; Yup legacy.
  - Auth: Better Auth jadi rekomendasi baru untuk proyek baru (fitur terlengkap: 2FA/passkeys/RBAC/multi-tenancy). NextAuth/Auth.js sejak Sep 2025 cuma dapat security patch (timnya gabung ke Better Auth) — bukan default lagi, meski masih oke dipakai di proyek existing (POS Apotek).
  - CSS: UnoCSS lebih cepat dev & bundle lebih kecil dari Tailwind; Tailwind unggul di ekosistem (shadcn/ui, dll).
