# NeoKota Builder v1.1 — Game City Builder PC (Godot 4)

Game membangun kota masa depan NeoKota 2099, dibuat pakai **Godot Engine 4.7.2** (GDScript).
Semua gambar & suara dibuat prosedural dari kode, jadi project-nya ringan dan gampang diubah.

## Cara main (versi .exe)
Klik dua kali `NeoKota-Builder.exe` — langsung main, nggak perlu install apa-apa.
Kalau Windows SmartScreen muncul: klik **More info** lalu **Run anyway** (exe belum ditandatangani digital).

## Cara buka project-nya di Godot
1. Download Godot 4.7.x dari https://godotengine.org/download (versi Standard, bukan .NET).
2. Buka Godot → **Import** → pilih file `project.godot` di folder ini.
3. Tekan **F5** buat menjalankan, atau **Project → Export** buat bikin .exe sendiri
   (preset "Windows Desktop" sudah disiapkan; Godot akan minta download export template sekali).

## Kontrol
- **Klik kiri**: bangun / pilih lahan
- **Seret klik kiri**: bikin jalan & taman berderet
- **Seret klik kanan / tengah**: geser kamera
- **Roda mouse**: zoom — **Tombol panah**: geser kamera
- **1–9, 0, Q, E, R, T**: pilih bangunan — **B**: hancurkan — **Esc**: mode pilih — **G**: grafik
- **Spasi**: jeda/lanjut — **F**: layar penuh — **M**: suara on/off — **Ctrl+S**: simpan

## Isi game
- 14 jenis bangunan: jalan, rumah, apartemen, kantor, toko, mall, pabrik, taman,
  pembangkit listrik, menara air, sekolah, rumah sakit, kantor polisi, pemadam kebakaran
- Atur tarif pajak 0–25% (tombol −/+ atau tombol - dan =), level kota dari Dusun sampai NeoKota Megah
- Minimap yang bisa diklik buat lompat kamera, grafik penduduk & uang (tombol G), cuaca hujan
- Bangunan harus nempel jalan biar aktif; listrik & air harus cukup
- Ekonomi bulanan: pajak dari penduduk & pekerja, dikurangi perawatan
- Kebahagiaan warga dipengaruhi taman, toko, sekolah, RS, polusi pabrik, pengangguran
- 9 misi wali kota berhadiah, kejadian acak (festival, investor, kebakaran)
- Mobil lalu-lalang, asap pabrik, siklus siang–malam (jendela menyala malam hari)
- Simpan/muat kota, kecepatan waktu 0–3x

## Struktur
- `main.gd` — seluruh logika & gambar game (±1.000 baris, berkomentar Bahasa Indonesia)
- `main.tscn` — scene utama
- `project.godot`, `export_presets.cfg`, `icon.svg`
