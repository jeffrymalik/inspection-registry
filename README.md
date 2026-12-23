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

---

# Praktikum Minggu ke-10
## Correctness dan Kontrol Akses pada InspectionRegistryV2

## 1. Identitas

| Keterangan | Isi |
|---|---|
| Nama | Jeffry Malik |
| NIM | 2413000001 |
| Repository | https://github.com/jeffrymalik/inspection-registry |
| Branch | `praktikum/minggu-10` |
| Commit baseline | `341eba7` |
| Commit final | [ISI: ID commit final] |

## 2. Versi

| Komponen | Versi |
|---|---|
| Node.js / npm | Log di `bukti/minggu-10/`: v22.24.0 / 10.9.9. Komputer sendiri: [ISI] |
| Hardhat | 3.21.1 |
| Solidity | Compiler 0.8.34, `pragma ^0.8.24` |
| OpenZeppelin Contracts | 5.4.0 |

## 3. Instalasi, compile, dan test

```bash
npm ci
npx hardhat compile
npx hardhat test
```

Hasil yang diharapkan: 34 passing (32 Solidity, 2 Node.js).

## 4. Perubahan V1 ke V2

V1 (`InspectionRegistry.sol`) tidak diubah. V2 adalah kontrak baru yang di-deploy terpisah. V2 bukan upgrade proxy dan tidak memindahkan data V1.

| Bagian | V1 | V2 |
|---|---|---|
| Constructor | `(regulator_)` | `(admin_, regulator_)` |
| `submit` | Semua address | Hanya `VENDOR_ROLE` |
| `approve`, `revoke` | Satu regulator tetap | Pemegang `REGULATOR_ROLE`, bisa diganti admin |
| `revoke` | `revoke(id)` | `revoke(id, reasonHash)`, alasan wajib diisi |
| Error status | `InvalidStatus()` | `InvalidStatus(id, expected, actual)` |
| Error akses | `Unauthorized()` | `AccessControlUnauthorizedAccount(address, bytes32)` |
| `StatusChanged` | `(id, status)` | `(id, from, to, actor)` |
| Tambahan | - | `EmptyId`, `EmptyReason`, `ZeroAddress`, `SelfApproval`, event `InspectionRevoked` |
| Resubmission | `reject`, `resubmit`, riwayat versi | Belum ada, lihat bagian 10 |

Aplikasi yang memakai ABI V1 perlu menyesuaikan constructor, `revoke`, event, dan penanganan error.

## 5. Role dan transisi status

| Role | Boleh | Tidak boleh |
|---|---|---|
| `DEFAULT_ADMIN_ROLE` | Memberi dan mencabut role | submit, approve, revoke, kecuali diberi role-nya |
| `VENDOR_ROLE` | submit | approve, revoke, memberi role |
| `REGULATOR_ROLE` | approve, revoke | memberi role, menyetujui record buatannya sendiri |
| Tanpa role | Membaca data | Mengubah record atau role |

| Status awal | Aksi | Pemanggil | Status akhir |
|---|---|---|---|
| NONE | `submit` | Vendor | SUBMITTED |
| SUBMITTED | `approve` | Regulator selain pembuat record | APPROVED |
| APPROVED | `revoke` | Regulator | REVOKED |

Kombinasi lain ditolak. ID yang sudah dipakai tetap tidak bisa dipakai lagi setelah REVOKED, supaya riwayat lama tidak tertimpa.

`revokeRole` mencabut hak sebuah address. `revoke` mencabut persetujuan satu inspeksi. Mencabut role tidak menghapus record yang sudah dibuat.

## 6. Hasil test V2

Test yang dicetak tebal adalah tambahan individual. Nama lengkapnya diawali `test`. Bukti: `bukti/minggu-10/3-final.log`.

| Test | Status awal | Actor | Aksi | Expected | Actual |
|---|---|---|---|---|---|
| SubmitStoresRecord | NONE | Vendor | submit | SUBMITTED; vendor, hash, dan waktu tersimpan | Sesuai, lulus |
| HappyPathThroughRevoke | NONE | Vendor, lalu regulator | submit, approve, revoke | REVOKED; alasan tersimpan, bukti tetap | Sesuai, lulus |
| UnregisteredVendorCannotSubmit | NONE | Stranger | submit | Error role vendor; record tetap | Sesuai, lulus |
| VendorCannotApprove | SUBMITTED | Vendor | approve | Error role regulator; record tetap | Sesuai, lulus |
| VendorCannotGrantItselfRegulatorRole | - | Vendor | grantRole | Error role admin; role tidak berubah | Sesuai, lulus |
| ApproveUnknownRevertsWithExactError | NONE | Regulator | approve | InvalidStatus(SUBMITTED, NONE) | Sesuai, lulus |
| DuplicateCannotOverwriteRecord | SUBMITTED | Vendor | submit ID sama | InvalidStatus(NONE, SUBMITTED); record tetap | Sesuai, lulus |
| RevokeBeforeApprovalReverts | SUBMITTED | Regulator | revoke | InvalidStatus(APPROVED, SUBMITTED) | Sesuai, lulus |
| RevokedRecordCannotBeApprovedAgain | REVOKED | Regulator | approve | InvalidStatus(SUBMITTED, REVOKED) | Sesuai, lulus |
| EmptyIdReverts | NONE | Vendor | submit ID kosong | EmptyId | Sesuai, lulus |
| EmptyEvidenceReverts | NONE | Vendor | submit hash kosong | EmptyEvidence | Sesuai, lulus |
| EmptyReasonLeavesApprovedRecordUnchanged | APPROVED | Regulator | revoke alasan kosong | EmptyReason; record dan alasan tetap | Sesuai, lulus |
| RevokedVendorCannotSubmitNewRecord | SUBMITTED | Vendor yang dicabut | submit ID baru | Error role vendor; record lama tetap | Sesuai, lulus |
| AdminCanReplaceRegulator | SUBMITTED | Regulator lama, lalu baru | approve | Lama ditolak, baru berhasil | Sesuai, lulus |
| ApprovalEmitsExactAuditEvent | SUBMITTED | Regulator | approve | Satu event; from=1, to=2, actor benar | Sesuai, lulus |
| UnauthorizedCallLeavesNoContractLogs | SUBMITTED | Vendor | approve | Error role regulator; tanpa event | Sesuai, lulus |
| **DualRoleCannotApproveOwnRecord** | SUBMITTED | Pemegang dua role | approve record sendiri | SelfApproval; record tetap, tanpa event | Sesuai, lulus |
| **OtherRegulatorCanApproveDualRoleRecord** | SUBMITTED | Regulator lain | approve | APPROVED | Sesuai, lulus |
| **DualRoleCanApproveRecordOfOtherVendor** | SUBMITTED | Pemegang dua role | approve record vendor lain | APPROVED | Sesuai, lulus |

| Tahap | Hasil | Bukti |
|---|---|---|
| Baseline V1 | 15 passing | `1-baseline-v1.log` |
| V2 dengan suite acuan | 31 passing | `2-v2-suite-acuan.log` |
| V2 dengan perubahan individual | 34 passing | `3-final.log` |

### Bukti record tidak berubah saat gagal

`testVendorCannotApprove` mengambil hash dari seluruh field record (vendor, evidenceHash, status, updatedAt) sebelum dan sesudah panggilan yang ditolak. Waktu blok diubah dari 1000 ke 2000 di antaranya, sehingga perubahan `updatedAt` pun akan terdeteksi. Kedua hash sama.

## 7. Mutation check

| Kontrol yang dihapus dari `approve` | Test yang gagal | Bukti |
|---|---|---|
| `onlyRole(REGULATOR_ROLE)` | `testVendorCannotApprove`, `testUnauthorizedCallLeavesNoContractLogs`, `testAdminCanReplaceRegulator` | `4-mutation-tanpa-onlyRole.log` |
| Pemeriksaan `SelfApproval` | `testDualRoleCannotApproveOwnRecord` | `5-mutation-tanpa-SelfApproval.log` |

Setelah kedua kontrol dikembalikan, 34 test lulus lagi (`6-pulih.log`).

Pada mutasi pertama, dua test gagal dengan pesan `wrong error data`, bukan `call should revert`. Penyebabnya, vendor di test itu juga pembuat record, sehingga panggilannya masih ditahan oleh `SelfApproval`. Regulator yang sudah dicabut benar-benar bisa approve, dan itu ditangkap `testAdminCanReplaceRegulator`. Hasil ini menunjukkan pentingnya memeriksa isi error: tanpa pemeriksaan itu, dua test pertama tetap lulus walaupun `onlyRole` hilang.

## 8. Perubahan individual: Pilihan A, larangan self-approval

**Perilaku yang diharapkan**
- Address yang memegang role vendor dan regulator tidak bisa menyetujui record buatannya sendiri.
- Regulator lain tetap bisa menyetujui record tersebut.
- Pemegang dua role tetap bisa menyetujui record milik vendor lain.

**Implementasi**

```solidity
if (record.vendor == msg.sender) revert SelfApproval(id, msg.sender);
```

**Alasan desain**
- Aturan dipasang di `approve`, bukan dengan melarang dua role saat `grantRole`. Dengan begitu, address yang mendapat role regulator belakangan pun tetap tertahan.
- Pemeriksaan berjalan setelah `onlyRole` dan `atStatus`, sehingga urutan error yang lama tidak berubah.
- Custom error memuat ID dan address supaya penyebabnya jelas.

**Batasnya:** kontrak hanya membandingkan address. Satu orang atau organisasi dengan dua address masih bisa melewatinya. Pemisahan identitas harus dijaga admin di luar kontrak.

## 9. Analisis CEI

Kontrak ini tidak memanggil kontrak luar pada fungsi bisnisnya. Setiap fungsi memeriksa syarat, mengubah storage, lalu mengirim event.

**Jika notify contract dipanggil sebelum status menjadi APPROVED, lalu memanggil balik `approve`:**
- **Caller:** `msg.sender` pada panggilan balik adalah notify contract, bukan regulator yang memulai transaksi.
- **Status yang terlihat:** masih SUBMITTED, sehingga `atStatus` tidak menahannya.
- **Guard yang ada:** `onlyRole` tetap menolak selama notify contract tidak memegang `REGULATOR_ROLE`. Jadi serangan ini tidak otomatis berhasil.
- **Risiko residual:** jika notify contract pernah diberi role regulator, panggilan balik bisa lolos dan approval diproses lebih dari sekali, termasuk event ganda. Notify contract yang gagal juga dapat membatalkan approval, dan kontrak lain bisa membaca status lama selama panggilan berlangsung.

Perbaikannya adalah mengubah status terlebih dahulu, baru memanggil notify contract. Panggilan balik akan melihat APPROVED dan ditolak oleh `atStatus`.

## 10. Keterbatasan dan hubungan dengan Challenge C minggu 9

Keterbatasan: hash hanya membuktikan kecocokan dokumen, bukan kebenaran isi inspeksi. Admin tunggal juga menjadi titik risiko karena bisa memberi role apa pun.

Challenge C (resubmission dengan versi) tetap tersimpan di V1. Jika diintegrasikan ke V2:
- `REJECTED` tetap bernilai 4, sehingga nilai enum 0-3 tidak bergeser.
- `reject(id, reasonHash)` memakai `REGULATOR_ROLE` dan status SUBMITTED.
- `resubmit` memakai `VENDOR_ROLE`, status REJECTED, dan hanya untuk vendor pembuat record.
- `currentVersion` dan `evidenceHistory` dipertahankan, sehingga hash lama tidak tertimpa. Setiap perubahan mengirim `StatusChanged` beserta actor-nya.

## 11. Demonstrasi Remix VM

Kode: `remix/InspectionRegistryV2_Remix.sol`. A = admin, B = vendor, C = regulator, D = stranger.

| Langkah | Aksi | Expected | Hasil dan screenshot |
|---|---|---|---|
| 1 | D submit ID_1 | Ditolak, record tetap NONE | [ISI] |
| 2 | B submit ID_1 | SUBMITTED, dua event | [ISI] |
| 3 | B approve ID_1 | Ditolak, record tetap | [ISI] |
| 4 | C revoke ID_1 dengan REASON | InvalidStatus(APPROVED, SUBMITTED) | [ISI] |
| 5 | C approve ID_1 | APPROVED, event 1 ke 2 | [ISI] |
| 6 | C revoke ID_1 dengan ZERO | EmptyReason, tetap APPROVED | [ISI] |
| 7 | C revoke ID_1 dengan REASON | REVOKED, dua event | [ISI] |
| 8 | B submit lagi ID_1 | InvalidStatus, bukti lama tetap | [ISI] |
| 9 | A revokeRole vendor milik B | hasRole false, record tetap ada | [ISI] |
| 10 | B submit ID_2 | Ditolak | [ISI] |

## 12. Refleksi

Pada V1, saya berasumsi semua address boleh memanggil `submit()`. Di V2 asumsi itu berubah: hanya pemegang `VENDOR_ROLE` yang boleh mengirim inspeksi, dan admin harus mendaftarkannya terlebih dahulu. Perubahan individual saya menambahkan aturan bahwa pembuat record tidak boleh menyetujui record-nya sendiri. Test `testDualRoleCannotApproveOwnRecord` menunjukkan alasannya. Ketika baris pemeriksaan `SelfApproval` dihapus dari `approve()`, hanya test itu yang gagal, sedangkan seluruh suite acuan tetap lulus. Artinya, pemeriksaan role saja tidak cukup jika satu address memegang dua role. Saya juga belajar bahwa test negatif harus memeriksa isi error, bukan hanya memastikan panggilan gagal. Risiko yang belum teratasi adalah satu orang dapat memakai dua address berbeda, sehingga ia masih bisa menyetujui inspeksinya sendiri. Admin tunggal juga dapat memberi role kepada siapa saja.

## 13. Deklarasi penggunaan AI
Dalam pengerjaan praktikum ini, AI generatif (Claude) digunakan sebagai alat bantu untuk memahami konsep kontrol akses pada Solidity, membantu penyusunan kode smart contract V2 dan perubahan individual, membuat unit test, menjalankan mutation check, serta menyusun dokumentasi proyek dan draf refleksi.

Seluruh kode yang dihasilkan telah diperiksa dan diuji kembali di komputer sendiri menggunakan Hardhat 3 dengan hasil 34 passing, untuk memastikan fungsionalitasnya berjalan sesuai dengan ketentuan praktikum.
