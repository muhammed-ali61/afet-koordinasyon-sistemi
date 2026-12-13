-- ============================================================================
-- BSM 211 Veritabani Yonetim Sistemleri - Afet ve Acil Koordinasyon Sistemi
-- 01_schema.sql : 25 Tablo, Kalitim, Yabanci Anahtarlar, CHECK ve UNIQUE Kisitlari
-- Database-First yaklasimi ile PostgreSQL icin hazirlanmistir.
-- ============================================================================

DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;

-- 1. KONUM MODULU
CREATE TABLE il (
    il_id SERIAL PRIMARY KEY,
    il_adi VARCHAR(100) NOT NULL,
    plaka_kodu CHAR(2) NOT NULL UNIQUE
);

CREATE TABLE ilce (
    ilce_id SERIAL PRIMARY KEY,
    ilce_adi VARCHAR(100) NOT NULL,
    il_id INT NOT NULL REFERENCES il(il_id) ON DELETE RESTRICT
);

CREATE TABLE mahalle (
    mahalle_id SERIAL PRIMARY KEY,
    mahalle_adi VARCHAR(120) NOT NULL,
    risk_seviyesi VARCHAR(30) NOT NULL CHECK (risk_seviyesi IN ('DUSUK', 'ORTA', 'YUKSEK', 'KRITIK')),
    ilce_id INT NOT NULL REFERENCES ilce(ilce_id) ON DELETE RESTRICT
);

-- 2. AFET TURLERI VE OLAYLARI
CREATE TABLE afet_turu (
    afet_turu_id SERIAL PRIMARY KEY,
    tur_adi VARCHAR(80) NOT NULL UNIQUE,
    aciklama TEXT
);

CREATE TABLE afet_olayi (
    afet_id SERIAL PRIMARY KEY,
    baslik VARCHAR(150) NOT NULL,
    buyukluk_siddet REAL CHECK (buyukluk_siddet >= 0),
    baslangic_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    bitis_zamani TIMESTAMP,
    durum VARCHAR(30) NOT NULL DEFAULT 'AKTIF' CHECK (durum IN ('AKTIF', 'KONTROL_ALTINDA', 'SONA_ERDI')),
    afet_turu_id INT NOT NULL REFERENCES afet_turu(afet_turu_id) ON DELETE RESTRICT,
    CHECK (bitis_zamani IS NULL OR bitis_zamani >= baslangic_zamani)
);

CREATE TABLE afet_mahalle (
    afet_mahalle_id SERIAL PRIMARY KEY,
    afet_id INT NOT NULL REFERENCES afet_olayi(afet_id) ON DELETE CASCADE,
    mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT,
    UNIQUE (afet_id, mahalle_id)
);

-- 3. KISILER VE KALITIM (ISA: Kismi & Ortusen -> PERSONEL, GONULLU, AFETZEDE)
CREATE TABLE kisi (
    kisi_id SERIAL PRIMARY KEY,
    tc_no CHAR(11) NOT NULL UNIQUE CHECK (tc_no ~ '^[0-9]{11}$'),
    ad VARCHAR(80) NOT NULL,
    soyad VARCHAR(80) NOT NULL,
    telefon VARCHAR(20) NOT NULL,
    kan_grubu VARCHAR(10),
    mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT
);

CREATE TABLE personel (
    kisi_id INT PRIMARY KEY REFERENCES kisi(kisi_id) ON DELETE CASCADE,
    sicil_no VARCHAR(30) NOT NULL UNIQUE,
    unvan VARCHAR(80) NOT NULL,
    uzmanlik_alani VARCHAR(100) NOT NULL
);

CREATE TABLE gonullu (
    kisi_id INT PRIMARY KEY REFERENCES kisi(kisi_id) ON DELETE CASCADE,
    egitim_durumu VARCHAR(80) NOT NULL,
    musaitlik_durumu VARCHAR(30) NOT NULL DEFAULT 'MUSAIT' CHECK (musaitlik_durumu IN ('MUSAIT', 'GOREVDE', 'IZINLI'))
);

CREATE TABLE afetzede (
    kisi_id INT PRIMARY KEY REFERENCES kisi(kisi_id) ON DELETE CASCADE,
    hasar_durumu VARCHAR(60) NOT NULL,
    ozel_ihtiyac VARCHAR(200),
    kayit_tarihi TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    afet_id INT NOT NULL REFERENCES afet_olayi(afet_id) ON DELETE RESTRICT
);

-- 4. DURUM RAPORLAMA (Kural 30-31: Yalnizca etkilenen mahalle icin personel tarafindan)
CREATE TABLE durum_raporu (
    rapor_id SERIAL PRIMARY KEY,
    olusturulma_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    ozet TEXT NOT NULL,
    hasar_seviyesi VARCHAR(30) NOT NULL CHECK (hasar_seviyesi IN ('AZ', 'ORTA', 'AGIR', 'YIKIK')),
    kisi_id INT NOT NULL REFERENCES personel(kisi_id) ON DELETE RESTRICT,
    afet_id INT NOT NULL,
    mahalle_id INT NOT NULL,
    CONSTRAINT fk_rapor_afet_mahalle FOREIGN KEY (afet_id, mahalle_id)
        REFERENCES afet_mahalle(afet_id, mahalle_id) ON DELETE RESTRICT
);

-- 5. EKIP, YARDIM TALEBI, GOREV VE ARAC MODULU
CREATE TABLE ekip (
    ekip_id SERIAL PRIMARY KEY,
    ekip_adi VARCHAR(100) NOT NULL,
    ekip_turu VARCHAR(60) NOT NULL,
    aktif_mi BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE ekip_uye (
    ekip_uye_id SERIAL PRIMARY KEY,
    rol VARCHAR(60) NOT NULL,
    katilma_tarihi DATE NOT NULL DEFAULT CURRENT_DATE,
    ayrilma_tarihi DATE,
    ekip_id INT NOT NULL REFERENCES ekip(ekip_id) ON DELETE CASCADE,
    kisi_id INT NOT NULL REFERENCES kisi(kisi_id) ON DELETE RESTRICT,
    CHECK (ayrilma_tarihi IS NULL OR ayrilma_tarihi >= katilma_tarihi)
);

CREATE TABLE yardim_talebi (
    talep_id SERIAL PRIMARY KEY,
    talep_turu VARCHAR(60) NOT NULL,
    aciliyet VARCHAR(20) NOT NULL CHECK (aciliyet IN ('DUSUK', 'ORTA', 'YUKSEK', 'ACIL')),
    durum VARCHAR(30) NOT NULL DEFAULT 'BEKLIYOR' CHECK (durum IN ('BEKLIYOR', 'ISLEMDE', 'TAMAMLANDI', 'IPTAL')),
    talep_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    aciklama TEXT NOT NULL,
    kisi_id INT NOT NULL REFERENCES afetzede(kisi_id) ON DELETE CASCADE,
    mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT
);

CREATE TABLE gorev (
    gorev_id SERIAL PRIMARY KEY,
    gorev_aciklamasi TEXT NOT NULL,
    oncelik VARCHAR(20) NOT NULL CHECK (oncelik IN ('DUSUK', 'ORTA', 'YUKSEK', 'ACIL')),
    durum VARCHAR(30) NOT NULL DEFAULT 'BEKLIYOR' CHECK (durum IN ('BEKLIYOR', 'DEVAM_EDIYOR', 'TAMAMLANDI', 'IPTAL')),
    atanma_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tamamlanma_zamani TIMESTAMP,
    ekip_id INT NOT NULL REFERENCES ekip(ekip_id) ON DELETE RESTRICT,
    afet_id INT NOT NULL REFERENCES afet_olayi(afet_id) ON DELETE RESTRICT,
    talep_id INT REFERENCES yardim_talebi(talep_id) ON DELETE SET NULL
);

CREATE TABLE arac (
    arac_id SERIAL PRIMARY KEY,
    plaka VARCHAR(20) NOT NULL UNIQUE,
    arac_tipi VARCHAR(60) NOT NULL,
    kapasite REAL NOT NULL CHECK (kapasite > 0),
    durum VARCHAR(30) NOT NULL DEFAULT 'MUSAIT' CHECK (durum IN ('MUSAIT', 'GOREVDE', 'BAKIMDA'))
);

CREATE TABLE gorev_arac (
    gorev_arac_id SERIAL PRIMARY KEY,
    kullanim_baslangic TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    kullanim_bitis TIMESTAMP,
    gorev_id INT NOT NULL REFERENCES gorev(gorev_id) ON DELETE CASCADE,
    arac_id INT NOT NULL REFERENCES arac(arac_id) ON DELETE RESTRICT,
    CHECK (kullanim_bitis IS NULL OR kullanim_bitis >= kullanim_baslangic)
);

-- 6. BARINMA MODULU
CREATE TABLE barinma_alani (
    barinma_id SERIAL PRIMARY KEY,
    alan_adi VARCHAR(120) NOT NULL,
    alan_tipi VARCHAR(60) NOT NULL,
    kapasite INT NOT NULL CHECK (kapasite > 0),
    durum VARCHAR(30) NOT NULL DEFAULT 'AKTIF' CHECK (durum IN ('AKTIF', 'DOLU', 'KAPALI')),
    mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT
);

CREATE TABLE barinma_kaydi (
    kayit_id SERIAL PRIMARY KEY,
    giris_tarihi TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cikis_tarihi TIMESTAMP,
    kisi_id INT NOT NULL REFERENCES afetzede(kisi_id) ON DELETE CASCADE,
    barinma_id INT NOT NULL REFERENCES barinma_alani(barinma_id) ON DELETE RESTRICT,
    CHECK (cikis_tarihi IS NULL OR cikis_tarihi >= giris_tarihi)
);

-- Kural 26: Bir afetzede ayni anda yalnizca tek bir barinma alaninda aktif kayda sahip olabilir.
CREATE UNIQUE INDEX uq_aktif_barinma_kisi ON barinma_kaydi(kisi_id) WHERE cikis_tarihi IS NULL;

-- 7. DEPO, STOK, UYARI VE SEVKIYAT MODULU
CREATE TABLE depo (
    depo_id SERIAL PRIMARY KEY,
    depo_adi VARCHAR(120) NOT NULL,
    adres TEXT NOT NULL,
    kapasite REAL NOT NULL CHECK (kapasite > 0),
    mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT
);

CREATE TABLE malzeme (
    malzeme_id SERIAL PRIMARY KEY,
    malzeme_adi VARCHAR(120) NOT NULL,
    birim VARCHAR(30) NOT NULL,
    son_kullanma_tarihi DATE,
    kritik_stok_siniri INT NOT NULL CHECK (kritik_stok_siniri >= 0)
);

CREATE TABLE depo_stok (
    depo_stok_id SERIAL PRIMARY KEY,
    miktar INT NOT NULL CHECK (miktar >= 0),
    depo_id INT NOT NULL REFERENCES depo(depo_id) ON DELETE CASCADE,
    malzeme_id INT NOT NULL REFERENCES malzeme(malzeme_id) ON DELETE RESTRICT,
    UNIQUE (depo_id, malzeme_id)
);

CREATE TABLE stok_uyari (
    uyari_id SERIAL PRIMARY KEY,
    uyari_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    mevcut_miktar INT NOT NULL,
    kritik_sinir INT NOT NULL,
    durum VARCHAR(30) NOT NULL DEFAULT 'AKTIF' CHECK (durum IN ('AKTIF', 'INCELENDI', 'COZULDU')),
    depo_stok_id INT NOT NULL REFERENCES depo_stok(depo_stok_id) ON DELETE CASCADE
);

CREATE TABLE sevkiyat (
    sevkiyat_id SERIAL PRIMARY KEY,
    cikis_zamani TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    varis_zamani TIMESTAMP,
    durum VARCHAR(30) NOT NULL DEFAULT 'HAZIRLANIYOR' CHECK (durum IN ('HAZIRLANIYOR', 'YOLDA', 'TESLIM_EDILDI', 'IPTAL')),
    depo_id INT NOT NULL REFERENCES depo(depo_id) ON DELETE RESTRICT,
    arac_id INT NOT NULL REFERENCES arac(arac_id) ON DELETE RESTRICT,
    hedef_mahalle_id INT NOT NULL REFERENCES mahalle(mahalle_id) ON DELETE RESTRICT,
    hedef_barinma_id INT REFERENCES barinma_alani(barinma_id) ON DELETE RESTRICT,
    CHECK (varis_zamani IS NULL OR varis_zamani >= cikis_zamani)
);

CREATE TABLE sevkiyat_kalem (
    kalem_id SERIAL PRIMARY KEY,
    miktar INT NOT NULL CHECK (miktar > 0),
    sevkiyat_id INT NOT NULL REFERENCES sevkiyat(sevkiyat_id) ON DELETE CASCADE,
    malzeme_id INT NOT NULL REFERENCES malzeme(malzeme_id) ON DELETE RESTRICT,
    UNIQUE (sevkiyat_id, malzeme_id)
);
