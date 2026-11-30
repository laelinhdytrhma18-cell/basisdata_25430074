-- ============================================================================
-- Praktikum Basis Data - Modul 10: Menghubungkan Tabel dengan JOIN (KOPMA)
-- Nama      : Laelin Hidayaturrohma
-- NIM       : 25430074
-- Kelas     : C (Fakultas Ilmu Komputer)
-- Database  : kopma_25430074
-- ============================================================================
-- Catatan struktur aktual kopma_25430074:
-- 1. Tabel `barang` memuat langsung kolom `kategori_barang` ('Alat Tulis',
--    'Makanan', 'Minuman') tanpa tabel `kategori` terpisah.
-- 2. Data transaksi penjualan pada dump berada pada September-November 2026.
-- 3. Tabel `pembelian` dan `detail_pembelian` masih kosong pada dump saat ini,
--    sehingga LEFT JOIN menampilkan total 0 dengan aman.
-- ============================================================================

USE kopma_25430074;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN D: LANGKAH PERCOBAAN & TITIK ANALISIS (kopma_25430074)
-- ----------------------------------------------------------------------------

-- D.1: INNER JOIN 3 tabel (detail_penjualan -> barang -> penjualan)
-- Barang terlaris berdasarkan total qty terjual (termasuk data Oktober 2026)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    SUM(d.qty_detail_penjualan) AS total_terjual,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_omzet_detail
FROM detail_penjualan d
INNER JOIN barang b ON b.id_barang = d.id_barang
INNER JOIN penjualan p ON p.id_penjualan = d.id_penjualan
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang
ORDER BY total_terjual DESC;

-- D.1b: Filter rentang waktu tertentu (contoh: Oktober 2026 pada kopma_25430074)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    SUM(d.qty_detail_penjualan) AS terjual_oktober_2026
FROM detail_penjualan d
INNER JOIN barang b ON b.id_barang = d.id_barang
INNER JOIN penjualan p ON p.id_penjualan = d.id_penjualan
WHERE p.tgl_penjualan >= '2026-10-01 00:00:00'
  AND p.tgl_penjualan <  '2026-11-01 00:00:00'
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang
ORDER BY terjual_oktober_2026 DESC;

-- Titik Analisis 1: Barang dengan stok di bawah stok_min_barang sekaligus total qty terjual
-- (Pada data dump saat ini, stok_barang semua item masih >= stok_min_barang;
-- jika ada barang yang stok_barang < stok_min_barang, kueri ini menampilkannya beserta terjualnya)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    b.stok_barang,
    b.stok_min_barang,
    (b.stok_min_barang - b.stok_barang) AS selisih_dari_min,
    COALESCE(SUM(d.qty_detail_penjualan), 0) AS total_qty_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
WHERE b.stok_barang < b.stok_min_barang
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang, b.stok_barang, b.stok_min_barang
ORDER BY total_qty_terjual DESC;

-- D.2: JOIN 3 tabel (anggota -> penjualan -> detail_penjualan)
-- Rekap anggota dengan jumlah nota unik dan total belanja terbesar
SELECT
    a.no_anggota,
    a.npm_anggota,
    a.nama_anggota,
    COUNT(DISTINCT p.id_penjualan) AS jumlah_nota,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_belanja
FROM anggota a
INNER JOIN penjualan p ON p.id_anggota = a.id_anggota
INNER JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
GROUP BY a.id_anggota, a.no_anggota, a.npm_anggota, a.nama_anggota
ORDER BY total_belanja DESC;

-- D.3a: LEFT JOIN mencari barang yang belum pernah terjual (COUNT(kolom_kanan) = 0)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    COUNT(d.id_barang) AS jumlah_baris_terjual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang
HAVING COUNT(d.id_barang) = 0;

-- D.3b: Uji perbandingan dengan COUNT(*) (menampilkan semua grup karena COUNT(*) >= 1)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    COUNT(*) AS hasil_count_bintang
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang
ORDER BY b.id_barang ASC;

-- D.4a: Pembuktian perkalian Kartesius (tanpa syarat ON)
SELECT COUNT(*) AS jumlah_baris_kartesius
FROM penjualan, detail_penjualan;

-- Bandingkan jumlah baris tiap tabel:
SELECT
    (SELECT COUNT(*) FROM penjualan) AS baris_penjualan,
    (SELECT COUNT(*) FROM detail_penjualan) AS baris_detail_penjualan;

-- D.4b: Penggabungan dengan syarat ON yang tepat
SELECT COUNT(*) AS jumlah_baris_join_valid
FROM penjualan p
INNER JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan;

-- ----------------------------------------------------------------------------
-- BAGIAN E: LATIHAN & MODIFIKASI (kopma_25430074)
-- ----------------------------------------------------------------------------

-- E.1: Rekap penjualan per kategori_barang (INNER JOIN barang + detail_penjualan)
SELECT
    b.kategori_barang,
    COUNT(DISTINCT d.id_penjualan) AS jumlah_nota,
    SUM(d.qty_detail_penjualan) AS total_unit_terjual,
    SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS total_pendapatan
FROM barang b
INNER JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.kategori_barang
ORDER BY total_pendapatan DESC;

-- E.2: Daftar seluruh barang beserta total unit terjual & nilai jual (LEFT JOIN)
SELECT
    b.id_barang,
    b.nama_barang,
    b.kategori_barang,
    b.harga_jual_barang,
    b.stok_barang,
    COALESCE(SUM(d.qty_detail_penjualan), 0) AS total_unit_terjual,
    COALESCE(SUM(d.qty_detail_penjualan * d.harga_satuan_detail_penjualan), 0) AS total_nilai_jual
FROM barang b
LEFT JOIN detail_penjualan d ON d.id_barang = b.id_barang
GROUP BY b.id_barang, b.nama_barang, b.kategori_barang, b.harga_jual_barang, b.stok_barang
ORDER BY b.id_barang ASC;

-- E.3: Daftar anggota (termasuk yang belum pernah bertransaksi penjualan) menggunakan LEFT JOIN
SELECT
    a.no_anggota,
    a.npm_anggota,
    a.nama_anggota,
    a.status_anggota,
    COUNT(DISTINCT p.id_penjualan) AS jumlah_transaksi,
    COALESCE(SUM(p.bayar_penjualan), 0) AS total_bayar_nota
FROM anggota a
LEFT JOIN penjualan p ON p.id_anggota = a.id_anggota
GROUP BY a.id_anggota, a.no_anggota, a.npm_anggota, a.nama_anggota, a.status_anggota
ORDER BY a.id_anggota ASC;

-- E.4: Rincian nota penjualan lengkap (4 tabel: penjualan, anggota, petugas, detail_penjualan + barang)
SELECT
    p.no_nota_penjualan,
    p.tgl_penjualan,
    pt.nama_petugas,
    COALESCE(a.nama_anggota, 'Non-Anggota / Umum') AS nama_anggota,
    b.nama_barang,
    d.qty_detail_penjualan AS qty,
    d.harga_satuan_detail_penjualan AS harga_satuan,
    (d.qty_detail_penjualan * d.harga_satuan_detail_penjualan) AS subtotal
FROM penjualan p
INNER JOIN petugas pt ON pt.id_petugas = p.id_petugas
LEFT JOIN anggota a ON a.id_anggota = p.id_anggota
INNER JOIN detail_penjualan d ON d.id_penjualan = p.id_penjualan
INNER JOIN barang b ON b.id_barang = d.id_barang
ORDER BY p.tgl_penjualan ASC, p.no_nota_penjualan ASC, b.id_barang ASC;

-- E.5: Rekap pemasok & riwayat pembelian (LEFT JOIN pemasok -> pembelian -> detail_pembelian)
SELECT
    pm.id_pemasok,
    pm.nama_pemasok,
    pm.telepon_pemasok,
    COUNT(DISTINCT pb.id_pembelian) AS jumlah_faktur_beli,
    COALESCE(SUM(dp.qty_detail_pembelian), 0) AS total_qty_beli,
    COALESCE(SUM(dp.qty_detail_pembelian * dp.harga_beli_detail_pembelian), 0) AS total_nilai_beli
FROM pemasok pm
LEFT JOIN pembelian pb ON pb.id_pemasok = pm.id_pemasok
LEFT JOIN detail_pembelian dp ON dp.id_pembelian = pb.id_pembelian
GROUP BY pm.id_pemasok, pm.nama_pemasok, pm.telepon_pemasok
ORDER BY pm.id_pemasok ASC;
