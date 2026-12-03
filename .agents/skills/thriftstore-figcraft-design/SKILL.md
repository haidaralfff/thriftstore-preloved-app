---
name: thriftstore-figcraft-design
description: Panduan merancang UI/UX aplikasi ThriftStore / PreLovedApp (Android / Flutter Material Design 3) secara langsung menggunakan MCP FigCraft (storytold/figcraft) dengan standar craft Impeccable. Gunakan skill ini saat membuat wireframe, design system, komponen, layar katalog, filter rentang harga, kamera real-time, form validasi angka positif, atau melakukan inspeksi visual dan ekspor aset dari FigCraft.
---

# ThriftStore / PreLovedApp — UI/UX Design dengan MCP FigCraft & Impeccable Craft

Skill ini memandu agen untuk merancang seluruh antarmuka **ThriftStore / PreLovedApp** langsung di **FigCraft** melalui **MCP FigCraft** sebelum implementasi Flutter, dengan disiplin desain **Impeccable** (mode `Operate`, standar **Android Material Design 3**, anti-slop, dan verifikasi visual nyata).

## 1. Prinsip Desain (Impeccable — Operate Mode + Material 3)

Aplikasi ini termasuk permukaan **Operate** (pengguna menjalankan tugas nyata: mengelola katalog preloved, memotret kondisi barang, memfilter rentang harga, dan mengecek stok):

- **Familiaritas yang tajam mengalahkan dekorasi**: pengguna Android harus langsung percaya pada alur navigasi, kontrol form, bottom sheet, chip, dan tombol tanpa belajar pola buatan sendiri.
- **Material Design 3 adalah aturan utama** (target Flutter → Android):
  - Kanvas perangkat standar: **`412 × 915`** (Android phone modern, 1 unit FigCraft = 1 dp). Sisakan safe area status bar atas (`32–44`) dan gesture bar bawah (`24`).
  - Target sentuh minimum **`48 × 48`** dengan jarak antar target minimal **`8`**.
  - **Satu FAB untuk satu aksi utama** (`+ Tambah Barang`); jangan menumpuk FAB.
  - Gunakan komponen Material 3 (Top App Bar, Filter Chip, Modal Bottom Sheet, Filled/Outlined Button, Outlined TextField, Snackbar) — **jangan** meniru switch/dialog/navigasi bergaya iOS.
- **Craft Floor & Anti-Slop (Wajib Dipatuhi)**:
  - **Kontras**: teks isi & placeholder minimal **4.5:1**, teks besar minimal **3:1**. Di atas permukaan berwarna, warnai teks sekunder dari turunan hue permukaan/foreground — jangan abu-abu polos mati.
  - **Dilarang**:
    - Eyebrow/kicker kecil di atas setiap judul layar atau section.
    - *Nested cards* (kartu di dalam kartu).
    - Teks gradasi atau *hard offset shadow* (`4px 4px 0`) di luar estetika neobrutalist.
    - Emoji atau karakter Unicode sebagai pengganti sistem ikon — buat ikon vektor (`type: "vector"` dengan `path` SVG) berketebalan stroke konsisten.
    - Garis aksen tebal (`border-left > 1px`) yang sekadar dekoratif pada kartu/alert.
    - *Lorem ipsum* — gunakan copy Bahasa Indonesia realistis khas UMKM preloved (mis. *"Jaket Denim Levi's Vintage M"*, *"Converse Chuck 70 Low 41"*, *"Tas Kanvas Preloved"*, harga `Rp 145.000`, `Stok: 1`).

## 2. Sistem Token Visual (Warm Curated Thrift — Material 3 Roles)

Gunakan palet **restrained warm editorial** agar foto kondisi fisik barang (pakaian, sepatu, aksesoris) selalu menjadi fokus utama:

| Material 3 Role | Hex (Light Mode) | Penggunaan |
|---|---|---|
| `surface` | `#FAF8F5` | Latar utama layar (warm off-white, nyaman dilihat lama) |
| `surfaceContainerLowest` | `#FFFFFF` | Kartu produk, bottom sheet, input field |
| `surfaceContainerLow` | `#F3EFE9` | Chip non-aktif, kolom pencarian, placeholder foto |
| `surfaceContainerHigh` | `#E8E2D9` | Divider lembut, elemen sekunder |
| `primary` | `#2E5A44` | Forest green — tombol utama, FAB, state filter aktif |
| `onPrimary` | `#FFFFFF` | Teks & ikon di atas `primary` |
| `primaryContainer` | `#D7EBE0` | Background chip terpilih, badge kategori terpilih |
| `onPrimaryContainer` | `#123524` | Teks di atas `primaryContainer` |
| `secondary` | `#A65332` | Terracotta muted — aksen stok terbatas / highlight harga |
| `onSurface` | `#1C1B19` | Judul, `nama_barang`, `harga` utama |
| `onSurfaceVariant` | `#5C5852` | Label form, metadata `stok`, teks bantu |
| `outlineVariant` | `#D4CEC4` | Border tipis `1px` pada input & tombol outlined |
| `error` | `#BA1A1A` | Pesan error validasi angka positif & aksi hapus |
| `errorContainer` | `#FFDAD6` | Latar alert validasi rentang harga / input invalid |

### Tipografi & Skala (Satu Keluarga Font Sans)
- Gunakan satu keluarga font sans yang bersih (`Plus Jakarta Sans` atau `Roboto` / `Inter` — cek warning `fontStyle` dari `set_properties` bila face tidak tersedia di OS).
- **Headline Small**: `24 / 32`, SemiBold — judul layar utama (`Katalog Preloved`).
- **Title Medium**: `16 / 22`, SemiBold — judul bottom sheet, `harga` pada detail, nama section.
- **Title Small**: `14 / 20`, SemiBold — `nama_barang` di kartu, label tombol.
- **Body Medium**: `14 / 20`, Regular — nilai input, deskripsi kondisi fisik, pesan empty state.
- **Label Medium**: `12 / 16`, Medium — chip kategori, badge `Stok: 2`, helper/error validasi.
- Radius konsisten: kartu `16`, tombol/input `12`, chip/pill `999` atau `8`, bottom sheet top corners `[24, 24, 0, 0]`.

## 3. Peta Halaman & Layar Wajib di FigCraft

Simpan dokumen utama di **`design/thriftstore_ui.figcraft`** dengan 2 halaman terstruktur:

### Page 1: `01 Design System`
- Swatch warna berdasarkan Material 3 roles di atas.
- Skala tipografi (Headline, Title, Body, Label).
- Komponen reusable (`component.create`):
  - `BarangCard` (foto 4:3, badge kategori, `nama_barang` maks 2 baris, `harga` Rp, indikator `stok`)
  - `FilterChip` (default & selected)
  - `InputField` (default, focused, dan **error state** validasi angka positif)
  - `PrimaryButton`, `OutlinedButton`, `FAB`
  - `ActiveFilterBanner` (`Rp 50.000 – Rp 150.000 (4 barang) [×]`)

### Page 2: `02 App Screens (412x915)`
Susun frame layar secara horizontal dengan jarak `80` px:

1. **`01_Katalog_Utama`**
   - Top App Bar (`ThriftStore`) + search bar + tombol **Filter Harga** (dengan indikator dot jika aktif).
   - Baris chip kategori: `Semua` (aktif), `Pakaian`, `Sepatu`, `Aksesoris`.
   - Grid 2 kolom (4–6 item realistis) menampilkan `foto_barang`, `nama_barang`, `harga` (`Rp ...`), dan `stok`.
   - 1 FAB `+ Tambah` di kanan bawah.
2. **`02_Filter_Rentang_Harga`**
   - Katalog di latar belakang dengan scrim `#00000066` + Material 3 Modal Bottom Sheet.
   - Judul `Filter Rentang Harga`, 2 kolom input `Harga Minimum (Rp)` & `Harga Maksimum (Rp)`.
   - Preset cepat: `< Rp50rb`, `Rp50rb–150rb`, `> Rp150rb`.
   - Tombol bawah: `Reset` (outlined) & `Terapkan Filter` (filled primary).
   - Sertakan frame kecil pendamping (`02b_Filter_Error_State`) yang memperlihatkan pesan error saat `Harga Minimum > Harga Maksimum` atau angka `<= 0`.
3. **`03_Katalog_Terfilter_dan_Empty`**
   - Varian A: Katalog menampilkan banner filter aktif (`Harga: Rp50.000 – Rp150.000 · 3 barang`) + tombol reset cepat `[×]`.
   - Varian B (`03b_Empty_Filter`): Empty state ramah *"Tidak ada barang pada rentang harga Rp50.000 – Rp75.000"* + tombol `Reset Filter`.
4. **`04_Kamera_RealTime`**
   - Latar gelap `#111210` fokus ke viewfinder live kamera HP.
   - Bingkai panduan (`frame guide`) rasio 4:3 + instruksi ringkas: *"Arahkan kamera ke kondisi fisik barang secara jelas"*.
   - Top bar transparan: tombol Tutup (`×`) & Toggle Flash (`Auto` / `On` / `Off`).
   - Bottom bar: tombol shutter besar (`72 × 72`) dengan ring luar putih — tanpa fokus galeri agar sesuai kriteria potret real-time.
5. **`05_Preview_Foto_Barang`**
   - Pratinjau penuh foto kondisi fisik hasil jepretan kamera.
   - Bar aksi bawah yang kontras: `Ulangi Foto` (outlined) dan `Gunakan Foto` (filled primary).
6. **`06_Form_Barang_dan_Validasi`**
   - Varian A (`06a_Form_Tambah_Barang`): Kotak preview `foto_barang` + tombol `Ambil Foto Kamera`, input `Nama Barang` (`nama_barang`), pilihan `Kategori`, `Harga (Rp)` (`harga`), `Stok` (`stok`), `Kondisi Fisik` (opsional), dan tombol `Simpan Barang`.
   - Varian B (`06b_Form_Validasi_Error`): Menampilkan state validasi ketat angka positif secara eksplisit — field `harga` (`0` / `-15000`) bertanda border `error` dengan helper *"Harga harus berupa angka positif lebih dari 0"*, dan field `stok` (`0`) dengan *"Stok harus berupa angka positif lebih dari 0"*.
7. **`07_Detail_Barang`**
   - Foto besar kondisi fisik barang (`412 × 360`), tombol kembali & menu edit/hapus.
   - Badge kategori + badge `Stok: 2`, `nama_barang`, `harga` menonjol, keterangan kondisi fisik.
   - Bar aksi bawah: `Edit Barang` (outlined) & `Hapus` (destructive tonal/outlined).

## 4. Aturan Teknis MCP FigCraft (`storytold/figcraft`)

Ikuti konvensi tool MCP FigCraft berikut agar desain bersih, cepat, dan mudah diedit ulang:

### Tool Utama
- **Inspeksi & Penemuan**: `inspect_document`, `get_node`, `list_commands` (gunakan parameter `filter` seperti `"style"`, `"component"`, `"page"`, `"node"`).
- **Pembuatan & Styling**: `create_node`, `set_properties`, `run_command`, dan **`batch`** (pilihan utama untuk membuat komponen/layar dalam 1 langkah undo atomik).
- **Verifikasi & Output**: `screenshot`, `save_file`, `export`.

### Pola Wajib `batch` + Auto Layout
- Selalu gunakan **Auto Layout** (`layout: "vertical"` atau `"horizontal"`, `gap`, `padding`, `mainAlign`, `crossAlign`, `sizingH`, `sizingV`) pada frame, kartu, tombol, chip, dan form agar elemen tidak saling menimpa.
- Rakit satu komponen atau satu section layar dalam satu panggilan `batch` memakai `"as"` dan `{"$ref": "..."}`:

```json
{
  "label": "Create BarangCard",
  "onError": "abort",
  "commands": [
    {
      "as": "card",
      "command": "node.create",
      "params": {
        "type": "frame",
        "name": "BarangCard",
        "width": 182,
        "props": {
          "fill": "#FFFFFF",
          "cornerRadius": 16,
          "stroke": "#E8E2D9",
          "strokeWeight": 1,
          "clip": true,
          "layout": "vertical",
          "sizingV": "hug",
          "gap": 0
        }
      }
    },
    {
      "as": "photo",
      "command": "node.create",
      "params": {
        "type": "rectangle",
        "name": "foto_barang",
        "parent": { "$ref": "card" },
        "width": 182,
        "height": 140,
        "props": { "fill": "#EDE7DD", "sizingH": "fill" }
      }
    },
    {
      "as": "body",
      "command": "node.create",
      "params": {
        "type": "frame",
        "name": "CardBody",
        "parent": { "$ref": "card" },
        "props": {
          "layout": "vertical",
          "sizingH": "fill",
          "sizingV": "hug",
          "padding": 12,
          "gap": 6
        }
      }
    },
    {
      "command": "node.create",
      "params": {
        "type": "text",
        "name": "nama_barang",
        "parent": { "$ref": "body" },
        "text": "Jaket Denim Levi's Vintage M",
        "width": 158,
        "props": {
          "fontFamily": "Plus Jakarta Sans",
          "fontStyle": "SemiBold",
          "fontSize": 14,
          "lineHeight": 20,
          "fill": "#1C1B19",
          "sizingH": "fill"
        }
      }
    }
  ]
}
```

### Aturan Penting Koordinat & Properti FigCraft
- `x`/`y` pada `create_node` dan `set_properties` bersifat **relatif terhadap parent frame** (anak di dalam Auto Layout diposisikan otomatis oleh layout).
- Untuk `type: "vector"` dengan `path`, mulai path dari origin `0,0` agar tidak bergeser.
- Format warna wajib `"#RRGGBB"` atau `"#RRGGBBAA"` (contoh shadow halus: `{"type": "dropShadow", "color": "#1C1B1914", "offset": [0, 4], "radius": 12}`).
- Perhatikan `warnings` pada hasil `set_properties` (mis. fallback `fontStyle` atau properti Auto Layout yang dilewati).

## 5. Loop Verifikasi Visual & Handoff ke Flutter

Jangan pernah menganggap layar selesai hanya dari JSON pembuatan:

1. **Verifikasi Struktural**: panggil `inspect_document` (`outline: true` atau `depth: 4`) untuk memastikan tidak ada anak yang keluar frame (`clip`), lebar teks tidak kolaps, dan hirarki rapi.
2. **Verifikasi Visual Batched**: panggil `screenshot` dengan `ids: [screenId1, screenId2]` (`maxSize: 1600`) untuk meninjau hasil render PNG. Periksa sekaligus dalam satu pass:
   - Kontras teks & tombol (termasuk state error & layar kamera gelap).
   - Tidak ada teks terpotong, tumpang tindih, atau padding terlalu sempit.
   - Semua kriteria aplikasi terlihat jelas dalam hitungan detik (`nama_barang`, `harga`, `stok`, `foto_barang`, kamera real-time, filter rentang harga, validasi angka positif).
3. **Simpan & Ekspor**:
   - Simpan file sumber ke `design/thriftstore_ui.figcraft` via `save_file`.
   - Ekspor preview PNG (`scale: 2`) ke `design/exports/` dan ikon vektor kustom (`format: "svg"` atau `"xml"` untuk Android Vector Drawable) via `export`.
   - Dokumentasikan token final ke `DESIGN.md` agar implementasi `lib/core/theme/app_theme.dart` di Flutter 100% selaras dengan desain FigCraft.

## Checklist Kesiapan Desain FigCraft

- [ ] File `design/thriftstore_ui.figcraft` tersimpan dan punya halaman `01 Design System` & `02 App Screens (412x915)`.
- [ ] Seluruh 7 alur inti + state error validasi angka positif & empty state filter terdesain lengkap.
- [ ] Semua elemen menggunakan Auto Layout, touch target ≥ `48×48`, dan ikon vektor (bukan emoji).
- [ ] Setiap layar telah diverifikasi secara visual lewat `screenshot` tanpa teks terpotong atau overlap.
- [ ] Token warna, tipografi, radius, dan spacing siap diterjemahkan ke `lib/core/theme/app_theme.dart`.
