-- ============================================================================
-- Praktikum Basis Data - Modul 10: Menghubungkan Tabel dengan JOIN (PROYEK MANDIRI)
-- Nama      : Laelin Hidayaturrohma
-- NIM       : 25430074
-- Kelas     : C (Fakultas Ilmu Komputer)
-- Tema      : Toko Daring Aksesoris Rambut "Laelin Scrunchie & Hair Accessories"
-- Database  : toko_074
-- ============================================================================
-- Catatan struktur & data aktual toko_074:
-- - Kolom detail_pesanan: `qty_detail_pesanan`, `harga_satuan_detail`
-- - Kolom status pada tabel `pesanan`: `status_pembayaran` ('Pending', 'Lunas', 'Batal')
-- - Tabel `pembayaran`: `id_pembayaran`, `id_pesanan`, `tgl_pembayaran`,
--   `metode_pembayaran` ('QRIS', 'Transfer', 'Tunai'), `bukti_pembayaran`
-- ============================================================================

USE toko_074;
SET SESSION sql_mode = CONCAT(@@sql_mode, ',ONLY_FULL_GROUP_BY');

-- ----------------------------------------------------------------------------
-- BAGIAN F: TUGAS PROYEK MANDIRI (toko_074)
-- ----------------------------------------------------------------------------

-- F.1 (INNER JOIN 2 Tabel): Katalog produk aksesoris rambut beserta nama kategori
SELECT
    pr.id_produk,
    pr.nama_produk,
    kt.nama_kategori,
    pr.harga_produk,
    pr.stok_produk
FROM produk pr
INNER JOIN kategori kt ON kt.id_kategori = pr.id_kategori
ORDER BY pr.id_produk ASC;

-- F.2 (INNER JOIN 4 Tabel): Peringkat produk terlaris & omzet (mengecualikan pesanan 'Batal')
SELECT
    pr.id_produk,
    pr.nama_produk,
    kt.nama_kategori,
    SUM(dp.qty_detail_pesanan) AS total_qty_terjual,
    SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail) AS total_omzet_kotor
FROM detail_pesanan dp
INNER JOIN produk pr ON pr.id_produk = dp.id_produk
INNER JOIN kategori kt ON kt.id_kategori = pr.id_kategori
INNER JOIN pesanan ps ON ps.id_pesanan = dp.id_pesanan
WHERE ps.status_pembayaran <> 'Batal'
GROUP BY pr.id_produk, pr.nama_produk, kt.nama_kategori
ORDER BY total_qty_terjual DESC;

-- F.3 (INNER JOIN 3 Tabel): Rekap belanja pelanggan (pelanggan -> pesanan -> detail_pesanan)
SELECT
    pl.id_pelanggan,
    pl.nama_pelanggan,
    pl.status_member,
    COUNT(DISTINCT ps.id_pesanan) AS jumlah_pesanan,
    SUM(dp.qty_detail_pesanan) AS total_item_dipesan,
    SUM(dp.qty_detail_pesanan * dp.harga_satuan_detail) AS total_nilai_pesanan
FROM pelanggan pl
INNER JOIN pesanan ps ON ps.id_pelanggan = pl.id_pelanggan
INNER JOIN detail_pesanan dp ON dp.id_pesanan = ps.id_pesanan
GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.status_member
ORDER BY total_nilai_pesanan DESC;

-- F.4 (LEFT JOIN): Produk yang BELUM pernah dipesan (memakai COUNT(dp.id_pesanan) = 0)
SELECT
    pr.id_produk,
    pr.nama_produk,
    kt.nama_kategori,
    pr.stok_produk,
    COUNT(dp.id_pesanan) AS frekuensi_dipesan
FROM produk pr
INNER JOIN kategori kt ON kt.id_kategori = pr.id_kategori
LEFT JOIN detail_pesanan dp ON dp.id_produk = pr.id_produk
GROUP BY pr.id_produk, pr.nama_produk, kt.nama_kategori, pr.stok_produk
HAVING COUNT(dp.id_pesanan) = 0;

-- F.5 (LEFT JOIN): Pelanggan yang belum pernah membuat pesanan (memakai COUNT(ps.id_pesanan) = 0)
SELECT
    pl.id_pelanggan,
    pl.nama_pelanggan,
    pl.email_pelanggan,
    pl.status_member,
    COUNT(ps.id_pesanan) AS jumlah_pesanan
FROM pelanggan pl
LEFT JOIN pesanan ps ON ps.id_pelanggan = pl.id_pelanggan
GROUP BY pl.id_pelanggan, pl.nama_pelanggan, pl.email_pelanggan, pl.status_member
HAVING COUNT(ps.id_pesanan) = 0;

-- F.6 (INNER JOIN + LEFT JOIN): Status pesanan pelanggan dan data pembayaran
SELECT
    ps.no_nota_pesanan,
    ps.tgl_pesanan,
    pl.nama_pelanggan,
    pl.status_member,
    ps.status_pembayaran,
    pb.metode_pembayaran,
    pb.tgl_pembayaran,
    pb.bukti_pembayaran
FROM pesanan ps
INNER JOIN pelanggan pl ON pl.id_pelanggan = ps.id_pelanggan
LEFT JOIN pembayaran pb ON pb.id_pesanan = ps.id_pesanan
ORDER BY ps.id_pesanan ASC;
