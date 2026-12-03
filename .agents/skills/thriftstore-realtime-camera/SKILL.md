---
name: thriftstore-realtime-camera
description: Implementasi fitur memotret kondisi fisik barang secara real-time langsung dari kamera HP di Flutter untuk aplikasi ThriftStore / PreLovedApp. Gunakan skill ini saat membangun layar kamera in-app, izin kamera Android, preview hasil foto, kompresi gambar sebelum upload, atau penanganan lifecycle kamera.
---

# ThriftStore / PreLovedApp — Kamera Real-Time Kondisi Fisik Barang

Skill ini mengatur implementasi fitur **memotret kondisi fisik barang secara real-time dari kamera HP** untuk mengisi field `foto_barang` pada katalog **ThriftStore / PreLovedApp**.

## Prinsip Utama (Sesuai Kriteria Aplikasi)

1. **Prioritas Real-Time Camera Capture**: Pengambilan foto barang wajib menggunakan **kamera HP secara langsung** agar foto mencerminkan kondisi fisik asli pakaian, sepatu, atau aksesoris yang dijual.
2. **Gunakan In-App Live Camera (`camera` plugin)** sebagai implementasi utama agar pengguna mendapatkan live viewfinder real-time, panduan bingkai foto, kontrol flash, dan pratinjau langsung sebelum menyimpan.
3. Jangan jadikan galeri sebagai jalur utama input foto (hindari ketergantungan pada foto stok/lama).

## Konfigurasi Android Wajib

### 1. `android/app/src/main/AndroidManifest.xml`
Tambahkan deklarasi izin dan fitur kamera:

```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" android:required="false" />
<uses-feature android:name="android.hardware.camera.autofocus" android:required="false" />
```

### 2. Runtime Permission Flow
Sebelum menginisialisasi `CameraController`:
- Minta izin kamera via `Permission.camera.request()` (`permission_handler`).
- Tangani 3 kondisi izin:
  - **Granted**: Inisialisasi kamera belakang (`CameraLensDirection.back`).
  - **Denied**: Tampilkan layar penjelasan ramah ("Izin kamera diperlukan untuk memotret kondisi fisik barang") + tombol **"Izinkan Kamera"**.
  - **Permanently Denied**: Tampilkan instruksi + tombol **"Buka Pengaturan"** (`openAppSettings()`).

## Arsitektur Layar Kamera Real-Time

### 1. `RealtimeCameraScreen`
- Pilih kamera belakang (`CameraLensDirection.back`) sebagai default; fallback ke kamera pertama jika hanya ada 1 kamera.
- Gunakan `ResolutionPreset.high` (cukup tajam untuk detail jahitan/kondisi fisik tanpa membebani memori).
- Set `enableAudio: false` (aplikasi hanya mengambil foto, sehingga tidak perlu meminta izin mikrofon).
- **UI Overlay yang berguna untuk UMKM Preloved**:
  - Bingkai panduan (`frame guide`) 4:3 atau 1:1 di tengah viewfinder dengan teks singkat: *"Arahkan kamera ke kondisi fisik barang secara jelas"*.
  - Tombol **Toggle Flash** (`FlashMode.off` -> `FlashMode.auto` -> `FlashMode.torch`/`always`) untuk memotret detail noda/cacat di ruangan redup.
  - Tombol **Shutter** besar di tengah bawah dengan indikator loading saat capture berlangsung (cegah double-tap saat `_isTakingPicture == true`).
  - Tap-to-focus opsional melalui `controller.setFocusPoint(...)`.

### 2. Lifecycle Safety (`WidgetsBindingObserver`)
Wajib menangani perpindahan aplikasi agar kamera tidak crash atau mengunci hardware:
- `AppLifecycleState.inactive` / `paused`: dispose `CameraController` dengan aman.
- `AppLifecycleState.resumed`: inisialisasi ulang kamera jika izin masih diberikan.
- `dispose()`: lepas observer dan panggil `_controller?.dispose()`.
- Selalu cek `mounted` sebelum memanggil `setState` setelah operasi `async`.

### 3. `PhotoPreviewScreen` (Konfirmasi Kondisi Fisik)
Setelah `controller.takePicture()` menghasilkan `XFile`:
- Tampilkan foto hasil jepretan secara penuh agar penjual bisa mengecek ketajaman & detail kondisi fisik barang.
- Sediakan 2 aksi jelas:
  - **"Ulangi Foto"**: hapus file temporary sebelumnya dan kembali ke viewfinder.
  - **"Gunakan Foto"**: kompres gambar lalu kembalikan `File` hasil kompresi ke `BarangFormScreen`.

## Kompresi & Optimasi Sebelum Upload

Foto kamera HP modern sering berukuran 3–8 MB. Kompres sebelum dikirim ke Supabase Storage:
- Gunakan `flutter_image_compress`:
  - `quality: 80`
  - `minWidth: 1080`, `minHeight: 1080` (menjaga rasio aspek asli)
  - `format: CompressFormat.jpeg`
  - `autoCorrectionAngle: true` (mencegah foto miring akibat metadata EXIF)
- Simpan hasil kompresi ke direktori temporary (`getTemporaryDirectory()`), lalu hapus file temporary setelah upload ke Supabase Storage selesai.

```dart
Future<File> compressCapturedPhoto(File sourceFile) async {
  final tempDir = await getTemporaryDirectory();
  final targetPath = p.join(
    tempDir.path,
    'thrift_${DateTime.now().millisecondsSinceEpoch}.jpg',
  );

  final compressed = await FlutterImageCompress.compressAndGetFile(
    sourceFile.absolute.path,
    targetPath,
    quality: 80,
    minWidth: 1080,
    minHeight: 1080,
    format: CompressFormat.jpeg,
    autoCorrectionAngle: true,
  );

  return compressed != null ? File(compressed.path) : sourceFile;
}
```

## Penanganan Kasus Edge & Testing

- **Tidak ada kamera terdeteksi** (`availableCameras()` kosong): tampilkan pesan jelas alih-alih *range error*.
- **Android Emulator**: pastikan AVD di Android Studio mengaktifkan *Back Camera = VirtualScene / Webcam0* saat pengujian.
- **Perangkat fisik Android**: uji rotasi orientasi potret, kondisi minim cahaya dengan flash, serta tombol Back saat kamera aktif.

## Checklist Verifikasi Kamera

- [ ] Tidak meminta izin mikrofon (`enableAudio: false`).
- [ ] Live preview kamera tampil lancar tanpa distorsi rasio ekstrem.
- [ ] Penjual bisa memotret, melihat pratinjau, mengulang, atau memakai foto untuk `foto_barang`.
- [ ] Berpindah aplikasi (Home -> kembali ke app) tidak membuat kamera hang atau crash.
- [ ] Ukuran file hasil kompresi berada di bawah 1 MB sebelum diunggah ke Supabase Storage.
