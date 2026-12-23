# Praktikum Minggu ke-11
## Automated Testing pada InspectionRegistryV2

## 1. Identitas

| Keterangan | Isi |
|---|---|
| Nama | Jeffry Malik |
| NIM | 2413000001 |
| Repository | https://github.com/jeffrymalik/inspection-registry |
| Branch | `praktikum/minggu-11` |
| Commit baseline (minggu 10) | `cf5f0a4` |
| Commit final | `5e45237` |

## 2. Versi

| Komponen | Versi |
|---|---|
| Node.js / npm | v22.23.4 / 10.9.9 |
| Hardhat | 3.21.1 |
| Solidity | Compiler 0.8.34 |
| OpenZeppelin Contracts | 5.4.0 |

## 3. Perintah

```bash
npm ci
npx hardhat test
npx hardhat test solidity --coverage
```

Hasil yang diharapkan: 47 passing (45 Solidity, 2 Node.js).

| Kelompok | Jumlah test function |
|---|---|
| V2 acuan minggu 10 | 16 |
| Perubahan individual minggu 10 | 3 |
| Test matrix, edge case, dan fuzz | 8 |
| Mock dan integrasi lokal | 4 |
| Test individual minggu 11 | 1 |
| V1 dan Counter (Solidity) | 13 |
| Counter (Node.js) | 2 |
| **Total** | **47** |

`testAllTwelveStateOperationPairs` dihitung satu test function, tetapi memuat 12 skenario. Dua fuzz test minggu 11 masing-masing berjalan 256 kali.

## 4. Perbedaan dari panduan

V2 proyek ini melarang self-approval sejak minggu 10. Pada panduan, `testGateAgainstRealRegistry` memakai satu address sebagai vendor sekaligus regulator, sehingga gagal dengan error `SelfApproval` (`2-acuan-bentrok-self-approval.log`).

Penyesuaiannya hanya pada test: vendor dan regulator memakai dua address. Aturan di kontrak V2 tidak diubah.

## 5. Test matrix

| Status awal | submit (vendor) | approve (regulator) | revoke (regulator) |
|---|---|---|---|
| NONE | SUBMITTED | Ditolak | Ditolak |
| SUBMITTED | Ditolak | APPROVED | Ditolak |
| APPROVED | Ditolak | Ditolak | REVOKED |
| REVOKED | Ditolak | Ditolak | Ditolak |

Setiap skenario memakai kontrak baru, sehingga hasil satu skenario tidak memengaruhi yang lain. Semua penolakan memeriksa error `InvalidStatus` secara tepat.

| Requirement | Actor | State | Input | Expected | Actual | Test |
|---|---|---|---|---|---|---|
| Hanya transisi sah yang diterima | Vendor atau regulator sesuai aksi | NONE, SUBMITTED, APPROVED, REVOKED | submit, approve, revoke | 3 pasangan sah berhasil, 9 ditolak dengan InvalidStatus dan record tetap | Sesuai, lulus | `testAllTwelveStateOperationPairs` |
| Admin tidak boleh kosong | Deployer | Sebelum deploy | admin = 0 | ZeroAddress | Sesuai, lulus | `testConstructorRejectsZeroAdmin` |
| Regulator tidak boleh kosong | Deployer | Sebelum deploy | regulator = 0 | ZeroAddress | Sesuai, lulus | `testConstructorRejectsZeroRegulator` |
| Pencabutan tercatat lengkap | Regulator | APPROVED | ID, REASON | Dua event benar, alasan tersimpan | Sesuai, lulus | `testRevokeAuditEventAndReason` |
| Waktu boleh sama | Vendor, lalu regulator | NONE sampai REVOKED | Tiga aksi pada waktu 1000 | REVOKED, updatedAt = 1000 | Sesuai, lulus | `testSameTimestampDoesNotImplyWrongOrder` |
| Role diperiksa sebelum status | Vendor | NONE | approve(ID) | Error role, bukan InvalidStatus | Sesuai, lulus | `testUnauthorizedBeforeStateValidation` |
| Record saling independen | Vendor, lalu regulator | Dua record SUBMITTED | Dua ID acak | Record kedua tetap | Sesuai, lulus | `testFuzzTwoRecordsRemainIndependent` |
| ID tidak bisa dipakai ulang | Vendor | SUBMITTED | Evidence pengganti acak | InvalidStatus, record tetap | Sesuai, lulus | `testFuzzDuplicateCannotChangeEvidence` |
| Consumer menerima yang disetujui | Consumer | Mock APPROVED | ID | true | Sesuai, lulus | `testMockApprovedAccepted` |
| Consumer menolak yang dicabut | Consumer | Mock REVOKED | ID | NotApproved(ID, REVOKED) | Sesuai, lulus | `testMockRevokedRejected` |
| Gangguan dependency diteruskan | Consumer | Mock error | ID | DependencyUnavailable | Sesuai, lulus | `testMockDependencyFailurePropagates` |
| Consumer cocok dengan V2 asli | Vendor, regulator, consumer | APPROVED, lalu REVOKED | ID | Diterima, lalu NotApproved | Sesuai, lulus | `testGateAgainstRealRegistry` |
| **Hanya regulator yang boleh mencabut** | Vendor | APPROVED | ID, alasan valid | Error role, tanpa event, record dan alasan tetap | Sesuai, lulus | `testVendorCannotRevokeApprovedInspection` |

Baris tebal adalah test individual. Bukti: `bukti/minggu-11/10-final.log`.

### Batas fuzz test

- `testFuzzTwoRecordsRemainIndependent` mengubah input supaya kedua ID berbeda dan tidak nol. Jadi, test ini tidak menguji ID kosong atau ID ganda. Keduanya diuji oleh `testEmptyIdReverts` dan `testDuplicateCannotOverwriteRecord`.
- `testFuzzDuplicateCannotChangeEvidence` menerima semua nilai, termasuk nol. Status diperiksa lebih dulu, sehingga error-nya tetap `InvalidStatus`.
- Keduanya hanya mengacak input pada alur tetap, bukan urutan aksi.

### Batas mock

Mock mengembalikan status yang ditentukan oleh test. Mock berguna untuk menguji consumer pada kondisi tertentu, tetapi tidak membuktikan registry asli, oracle, RPC, atau aplikasi sudah benar. `testGateAgainstRealRegistry` menguji consumer dengan V2 asli, tetapi masih di EVM lokal.

## 6. Coverage

| File | Line | Statement |
|---|---|---|
| `InspectionRegistryV2.sol` | 100% | 100% |
| `InspectionRegistry.sol` (V1) | 80,43% | 79,25% |
| `Counter.sol` | 60% | 60% |
| Total | 86,25% | 85,06% |

- **Branch coverage:** tidak tersedia. Laporan HTML menampilkan 100% dengan data 0/0, artinya branch tidak diukur, bukan sudah tercakup semua.
- **Sumber angka:** ringkasan terminal. Persentase statement di laporan HTML sedikit berbeda karena cara hitungnya mengikuti baris.
- **Cakupan angka:** 100% hanya untuk file V2. Total mencakup tiga kontrak sumber proyek. Test contract, mock, dan OpenZeppelin tidak ada dalam laporan. Test Node.js juga tidak ikut dihitung.
- **Contoh baris yang diperiksa:** `revocationReasons[id] = reasonHash;` pada `revoke`. Hasilnya diperiksa `testRevokeAuditEventAndReason` lewat `require(registry.revocationReasons(ID) == REASON)`.
- **Yang belum dijamin:** perilaku untuk urutan aksi acak, misalnya grant, submit, cabut role, lalu approve dalam berbagai kombinasi.

Coverage V2 sudah 100% **sebelum** test individual ditambahkan, padahal hilangnya kontrol akses pada `revoke` belum terdeteksi (`13-coverage-sebelum-test-individual.log`). Jadi, coverage tinggi tidak berarti semua aturan sudah diperiksa.

Bukti: `11-coverage.log` dan `12-coverage-html.png`.

## 7. Mutation check

| Eksperimen | Kode berubah | Test yang mendeteksi | Mengapa gagal | Setelah dipulihkan |
|---|---|---|---|---|
| M1 | `onlyRole` pada `approve` dihapus | `testAdminCanReplaceRegulator` | Regulator yang sudah dicabut berhasil approve | 45 test Solidity lulus |
| M1 | sama | `testVendorCannotApprove`, `testUnauthorizedCallLeavesNoContractLogs`, `testUnauthorizedBeforeStateValidation` | Panggilan tetap ditolak, tetapi error-nya berubah | sama |
| M2 | Event `InspectionRevoked` dikomentari | `testRevokeAuditEventAndReason` | Hanya ada satu event, bukan dua | 45 test Solidity lulus |
| M3 (individual) | `onlyRole` pada `revoke` dihapus | `testVendorCannotRevokeApprovedInspection` | Vendor berhasil mencabut inspeksi | 45 test Solidity lulus |

Pada M1, hanya `testAdminCanReplaceRegulator` yang membuktikan akses terlarang benar-benar berhasil. Tiga test lain mendeteksi perubahan error, karena panggilannya masih ditahan oleh `SelfApproval` atau `atStatus`.

Bukti: log `3` sampai `9` di `bukti/minggu-11/`. Kontrak V2 yang dikumpulkan sudah dipulihkan dan sama dengan versi minggu 10.

## 8. Test individual

**Requirement:** hanya regulator yang boleh mencabut inspeksi yang sudah APPROVED.

| Tahap | Hasil |
|---|---|
| M3 sebelum test ditambahkan | 44 lulus, 0 gagal: bug tidak terdeteksi (`3-M3-sebelum-test-individual.log`) |
| M3 sesudah test ditambahkan | 44 lulus, 1 gagal: bug terdeteksi (`4-M3-sesudah-test-individual.log`) |
| Kode dipulihkan | 45 lulus (`5-aman-sebelum-mutasi.log`) |

**Perbedaan dari test lama:** `testVendorCannotApprove` hanya memeriksa `approve`. Test lain yang memanggil `revoke` selalu memakai regulator. Belum ada test yang mencoba `revoke` dari akun tanpa hak.

Kontrak V2 sudah benar sejak awal, sehingga tidak ada perubahan pada kode produksi. Test ini disimpan sebagai pelindung jika kontrol tersebut hilang di kemudian hari.

## 9. Peer review

| Keterangan | Isi |
|---|---|
| Reviewer | Dimas Wahyu Saputra (2413000012) |
| Temuan | Perlu dipastikan `approve()` dan `revoke()` hanya dapat dijalankan oleh regulator yang memiliki hak akses. |
| Respons | Modifier `onlyRole` pada kedua fungsi dipertahankan. Untuk `approve()`, aksesnya sudah diuji `testVendorCannotApprove` dari minggu 10. Untuk `revoke()` belum ada, jadi ditambahkan test baru. |
| Test tambahan | `testVendorCannotRevokeApprovedInspection` |

## 10. Refleksi

Suite minggu ke-10 belum memeriksa event `InspectionRevoked`. Ketika event itu saya hilangkan, semua test lama tetap lulus, dan hanya `testRevokeAuditEventAndReason` yang gagal. Test individual terpenting adalah `testVendorCannotRevokeApprovedInspection`. Saat `onlyRole` dihapus dari `revoke()`, 44 test lain tetap lulus, padahal vendor dapat mencabut persetujuan. Coverage V2 pun sudah 100% sebelum test ini ditambahkan. Dari sini saya memahami bahwa coverage hanya menunjukkan baris yang dijalankan, bukan aturan yang benar-benar diperiksa. Mock juga terbatas: `RegistryReadMockWeek11` mengembalikan status yang saya tentukan sendiri, sehingga tidak membuktikan registry asli benar. Karena itu, `testGateAgainstRealRegistry` tetap diperlukan. Fuzz test hanya mengacak input pada alur tetap, bukan urutan aksinya. Keterbatasan ini masih bisa menyembunyikan bug pada kombinasi aksi tertentu.

## 11. Deklarasi Penggunaan AI Generatif

Dalam pengerjaan praktikum ini, AI digunakan sebagai alat bantu untuk memahami konsep automated testing pada Solidity, membantu penyusunan test matrix, fuzz test, mock, dan test individual, menjalankan coverage dan mutation check, serta menyusun dokumentasi proyek dan draf refleksi.

Kode diuji kembali di komputer sendiri menggunakan Hardhat 3 dengan hasil: 47 passing.
