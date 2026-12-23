# Praktikum Minggu ke-9
## Implementasi Smart Contract Dasar dengan Solidity, Remix, dan Hardhat 3

## 1. Identitas Mahasiswa

| Nama | NIM |
|---|---|
| Jeffry Malik | 2413000001 |
| Dimas Wahyu Saputra | 2413000012 |

## 2. Versi Node.js dan Perangkat

| Teknologi | Versi |
|---|---|
| Node.js | v22.23.4 |
| npm | 10.9.9 |
| Hardhat | Hardhat 3 |
| Solidity Compiler | 0.8.34 |

## 3. Langkah Instalasi Dependency

### 3.1 Membuat Folder Proyek

Membuat folder proyek dengan nama `InspectionRegistry` dan masuk ke direktori proyek.

```bash
mkdir inspection-registry
cd inspection-registry
```

### 3.2 Inisialisasi Hardhat 3

Melakukan inisialisasi proyek menggunakan perintah:

```bash
npx hardhat --init
```

Pada proses inisialisasi, menggunakan template Hardhat 3 berbasis `node:test` dan `viem`.

### 3.3 Instalasi Dependency

Dependency proyek dikelola menggunakan npm berdasarkan konfigurasi `package.json`.

```bash
npm install
```

### 3.4 Pemeriksaan Versi Perangkat

```bash
node --version
npm --version
```

Hasil pemeriksaan:
- Node.js: `v22.23.4`
- npm: `10.9.9`

### 3.5 Menambahkan Smart Contract

Smart contract utama disimpan pada:

```text
contracts/InspectionRegistry.sol
```

File unit test Solidity disimpan pada:

```text
contracts/InspectionRegistry.t.sol
```

## 4. Perintah Compile dan Test

### 4.1 Compile Smart Contract

Melakukan kompilasi smart contract menggunakan:

```bash
npx hardhat compile
```

Output:

```text
Compiled 3 Solidity files with solc 0.8.34 (evm target: osaka)
```

### 4.2 Menjalankan Unit Test

Menjalankan seluruh pengujian menggunakan:

```bash
npx hardhat test
```

## 5. Ringkasan Hasil Test

Berdasarkan pengujian menggunakan Hardhat 3, diperoleh hasil **15 passing**, dengan rincian:

- 13 Solidity tests berhasil.
- 2 Node.js tests berhasil.
- Seluruh pengujian berhasil tanpa test yang gagal.

## 6. Screenshot dan Output Pengujian

### 6.1 Output Hardhat Test

```text
Running Solidity tests

contracts/InspectionRegistry.t.sol:InspectionRegistryTest
  ✔ testVersionHistoryPreserved()
  ✔ testSubmitThenApprove()
  ✔ testResubmitWithoutRejectionReverts()
  ✔ testResubmitCreatesNewVersion()
  ✔ testRejectInspection()
  ✔ testOtherVendorCannotResubmit()
  ✔ testNonRegulatorCannotReject()
  ✔ testNonRegulatorCannotApprove()
  ✔ testDuplicateSubmissionReverts()
  ✔ testApproveUnknownReverts()

contracts/Counter.t.sol:CounterTest
  ✔ test_InitialValue()
  ✔ test_IncByZero()
  ✔ testFuzz_Inc(uint8) (runs: 256)

Running node:test tests

Counter
  ✔ Should emit the Increment event when calling the inc() function
  ✔ The sum of the Increment events should match the current value

15 passing (13 solidity, 2 nodejs)
```

### 6.2 Screenshot Pengujian

Screenshot hasil pengujian Hardhat dilampirkan sebagai bukti bahwa seluruh unit test berhasil dijalankan.

Screenshot pengujian Remix juga dilampirkan untuk menunjukkan proses compile, deployment, submit, authorization, approve, dan revoke.

## 7. Jawaban Pertanyaan Analisis Praktikum Remix IDE

1. Mengapa fungsi `approve()` dan `revoke()` memeriksa `msg.sender`?**

Fungsi `approve()` dan `revoke()` memeriksa `msg.sender` agar hanya akun yang berperan sebagai regulator yang dapat menyetujui atau membatalkan hasil inspeksi. Dengan begitu, vendor atau pihak lain tidak bisa mengubah status inspeksi secara sembarangan.

2. Mengapa fungsi `submit()` memeriksa bahwa status awal harus `NONE`?**

Pemeriksaan status `NONE` bertujuan memastikan bahwa ID inspeksi belum pernah digunakan. Jika statusnya sudah berubah, data dengan ID tersebut tidak bisa dikirim ulang. Hal ini mencegah pengiriman data duplikat dan mencegah data inspeksi sebelumnya tertimpa.

3. Apa yang terjadi pada perubahan state ketika transaksi mengalami `revert`?**

Ketika transaksi mengalami `revert`, seluruh perubahan data yang dilakukan dalam transaksi tersebut dibatalkan. Data akan kembali ke kondisi sebelum transaksi dijalankan.

4. Mengapa dokumen inspeksi tidak disimpan langsung di dalam smart contract?**

Dokumen inspeksi tidak disimpan langsung di dalam smart contract karena penyimpanan data di blockchain membutuhkan biaya gas yang cukup besar. Oleh karena itu, kontrak hanya menyimpan `evidenceHash` sebagai identitas digital dokumen, sedangkan dokumen aslinya disimpan di luar blockchain.

5. Apa perbedaan informasi pada `records(id)` dan event log?**

`records(id)` digunakan untuk membaca data inspeksi terkini, seperti alamat vendor, evidence hash, status, dan waktu pembaruan. Sementara itu, event log mencatat aktivitas yang terjadi, seperti pengiriman, persetujuan, atau pembatalan inspeksi.

## 8. Challenge yang Dikerjakan

### Challenge C — Resubmission dengan Versioning

Challenge C dilakukan dengan menambahkan mekanisme pengiriman ulang dokumen inspeksi ketika pengajuan sebelumnya ditolak oleh regulator.

Pengembangan meliputi:

- Menambahkan status `REJECTED`.
- Menambahkan fungsi `reject()` dan `resubmit()`.
- Menggunakan `currentVersion` untuk mencatat versi terbaru.
- Menggunakan `evidenceHistory` untuk menyimpan riwayat hash dokumen agar versi sebelumnya tidak tertimpa.

Dengan mekanisme ini, vendor dapat mengirimkan dokumen revisi tanpa menghilangkan riwayat pengiriman sebelumnya.

## 9. Keterbatasan Desain

Smart contract hanya menyimpan hash dokumen inspeksi, sedangkan dokumen aslinya disimpan secara off-chain. Oleh karena itu, ketersediaan dokumen asli bergantung pada sistem penyimpanan di luar blockchain.

## 10. Deklarasi Penggunaan AI Generatif

Dalam pengerjaan praktikum ini, AI generatif digunakan sebagai alat bantu untuk memahami konsep Solidity, membantu penyusunan kode smart contract, membuat unit test, serta menyusun dokumentasi proyek.

Seluruh kode yang dihasilkan telah diperiksa, disesuaikan, dan diuji kembali menggunakan Hardhat 3 untuk memastikan fungsionalitasnya berjalan sesuai dengan ketentuan praktikum.