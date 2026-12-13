-- ============================================================================
-- FILE: 01_schema.sql
-- ============================================================================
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


-- ============================================================================
-- FILE: 02_triggers.sql
-- ============================================================================
-- ============================================================================
-- 02_triggers.sql : Is Kurallarini Uygulayan 6 Adet PostgreSQL Tetikleyicisi
-- ============================================================================

-- 1) KURAL 10: Ekibe yalnizca PERSONEL veya GONULLU uye olabilir.
CREATE OR REPLACE FUNCTION fn_trg_ekip_uye_kontrol()
RETURNS TRIGGER AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM personel WHERE kisi_id = NEW.kisi_id)
       AND NOT EXISTS (SELECT 1 FROM gonullu WHERE kisi_id = NEW.kisi_id) THEN
        RAISE EXCEPTION 'Kural 10 ihlali: Ekip uyesi yalnizca PERSONEL veya GONULLU olabilir (sadece afetzede uye eklenemez).';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_ekip_uye_kontrol ON ekip_uye;
CREATE TRIGGER trg_ekip_uye_kontrol
BEFORE INSERT OR UPDATE ON ekip_uye
FOR EACH ROW
EXECUTE FUNCTION fn_trg_ekip_uye_kontrol();


-- 2) KURAL 15: Bir arac zamani cakisan iki farkli gorevde ayni anda kullanilamaz.
CREATE OR REPLACE FUNCTION fn_trg_gorev_arac_cakisma()
RETURNS TRIGGER AS $$
DECLARE
    v_yeni_bitis TIMESTAMP;
BEGIN
    v_yeni_bitis := COALESCE(NEW.kullanim_bitis, 'infinity'::TIMESTAMP);

    IF EXISTS (
        SELECT 1
        FROM gorev_arac ga
        WHERE ga.arac_id = NEW.arac_id
          AND ga.gorev_arac_id <> COALESCE(NEW.gorev_arac_id, -1)
          AND ga.kullanim_baslangic < v_yeni_bitis
          AND COALESCE(ga.kullanim_bitis, 'infinity'::TIMESTAMP) > NEW.kullanim_baslangic
    ) THEN
        RAISE EXCEPTION 'Kural 15 ihlali: Bu arac secilen zaman araliginda baska bir gorevde kullanilmaktadir.';
    END IF;

    IF NEW.kullanim_bitis IS NULL THEN
        UPDATE arac SET durum = 'GOREVDE' WHERE arac_id = NEW.arac_id;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_gorev_arac_cakisma ON gorev_arac;
CREATE TRIGGER trg_gorev_arac_cakisma
BEFORE INSERT OR UPDATE ON gorev_arac
FOR EACH ROW
EXECUTE FUNCTION fn_trg_gorev_arac_cakisma();


-- 3) KURAL 16: Gorev tamamlandiginda tamamlanma_zamani otomatik kaydedilir ve araclar MUSAIT olur.
CREATE OR REPLACE FUNCTION fn_trg_gorev_tamamla()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.durum = 'TAMAMLANDI' AND OLD.durum IS DISTINCT FROM 'TAMAMLANDI' THEN
        NEW.tamamlanma_zamani := COALESCE(NEW.tamamlanma_zamani, CURRENT_TIMESTAMP);

        UPDATE gorev_arac
        SET kullanim_bitis = NEW.tamamlanma_zamani
        WHERE gorev_id = NEW.gorev_id
          AND kullanim_bitis IS NULL;

        UPDATE arac a
        SET durum = 'MUSAIT'
        WHERE a.arac_id IN (
            SELECT ga.arac_id FROM gorev_arac ga WHERE ga.gorev_id = NEW.gorev_id
        )
        AND NOT EXISTS (
            SELECT 1 FROM gorev_arac ga2
            WHERE ga2.arac_id = a.arac_id
              AND ga2.gorev_id <> NEW.gorev_id
              AND ga2.kullanim_bitis IS NULL
        );

        IF NEW.talep_id IS NOT NULL THEN
            UPDATE yardim_talebi
            SET durum = 'TAMAMLANDI'
            WHERE talep_id = NEW.talep_id AND durum <> 'TAMAMLANDI';
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_gorev_tamamla ON gorev;
CREATE TRIGGER trg_gorev_tamamla
BEFORE UPDATE ON gorev
FOR EACH ROW
EXECUTE FUNCTION fn_trg_gorev_tamamla();


-- 4) KURAL 18 & 22: Sevkiyat kalemi eklendiginde depo stogu otomatik azalir; stok yetersizse hata verir.
CREATE OR REPLACE FUNCTION fn_trg_sevkiyat_stok_dus()
RETURNS TRIGGER AS $$
DECLARE
    v_depo_id INT;
    v_stok_id INT;
    v_mevcut INT;
    v_fark INT;
BEGIN
    SELECT depo_id INTO v_depo_id
    FROM sevkiyat
    WHERE sevkiyat_id = NEW.sevkiyat_id;

    SELECT depo_stok_id, miktar INTO v_stok_id, v_mevcut
    FROM depo_stok
    WHERE depo_id = v_depo_id AND malzeme_id = NEW.malzeme_id
    FOR UPDATE;

    IF TG_OP = 'INSERT' THEN
        v_fark := NEW.miktar;
    ELSE
        v_fark := NEW.miktar - OLD.miktar;
    END IF;

    IF v_stok_id IS NULL OR v_mevcut < v_fark THEN
        RAISE EXCEPTION 'Kural 22 ihlali: Depoda yeterli stok bulunmamaktadir (Mevcut: %, Istenen fark: %).',
            COALESCE(v_mevcut, 0), v_fark;
    END IF;

    UPDATE depo_stok
    SET miktar = miktar - v_fark
    WHERE depo_stok_id = v_stok_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sevkiyat_stok_dus ON sevkiyat_kalem;
CREATE TRIGGER trg_sevkiyat_stok_dus
BEFORE INSERT OR UPDATE ON sevkiyat_kalem
FOR EACH ROW
EXECUTE FUNCTION fn_trg_sevkiyat_stok_dus();


-- 5) KURAL 23: Malzeme stogu kritik sinirin altina dustugunde otomatik STOK_UYARI kaydi olusturulur.
CREATE OR REPLACE FUNCTION fn_trg_kritik_stok_uyari()
RETURNS TRIGGER AS $$
DECLARE
    v_kritik INT;
BEGIN
    SELECT kritik_stok_siniri INTO v_kritik
    FROM malzeme
    WHERE malzeme_id = NEW.malzeme_id;

    IF NEW.miktar < v_kritik THEN
        INSERT INTO stok_uyari (uyari_zamani, mevcut_miktar, kritik_sinir, durum, depo_stok_id)
        VALUES (CURRENT_TIMESTAMP, NEW.miktar, v_kritik, 'AKTIF', NEW.depo_stok_id);
    ELSE
        UPDATE stok_uyari
        SET durum = 'COZULDU'
        WHERE depo_stok_id = NEW.depo_stok_id
          AND durum = 'AKTIF';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_kritik_stok_uyari ON depo_stok;
CREATE TRIGGER trg_kritik_stok_uyari
AFTER INSERT OR UPDATE OF miktar ON depo_stok
FOR EACH ROW
EXECUTE FUNCTION fn_trg_kritik_stok_uyari();


-- 6) KURAL 26 & 27: Afetzede ayni anda tek aktif barinma kaydina sahip olabilir ve kapasite asilamaz.
CREATE OR REPLACE FUNCTION fn_trg_barinma_kontrol()
RETURNS TRIGGER AS $$
DECLARE
    v_kapasite INT;
    v_aktif_sayi INT;
BEGIN
    IF NEW.cikis_tarihi IS NULL THEN
        IF EXISTS (
            SELECT 1 FROM barinma_kaydi
            WHERE kisi_id = NEW.kisi_id
              AND cikis_tarihi IS NULL
              AND kayit_id <> COALESCE(NEW.kayit_id, -1)
        ) THEN
            RAISE EXCEPTION 'Kural 26 ihlali: Afetzede ayni anda yalnizca bir barinma alaninda aktif kayda sahip olabilir.';
        END IF;

        SELECT kapasite INTO v_kapasite
        FROM barinma_alani
        WHERE barinma_id = NEW.barinma_id
        FOR UPDATE;

        SELECT COUNT(*) INTO v_aktif_sayi
        FROM barinma_kaydi
        WHERE barinma_id = NEW.barinma_id
          AND cikis_tarihi IS NULL
          AND kayit_id <> COALESCE(NEW.kayit_id, -1);

        IF v_aktif_sayi >= v_kapasite THEN
            RAISE EXCEPTION 'Kural 27 ihlali: Barinma alani kapasitesi dolu (% / %).', v_aktif_sayi, v_kapasite;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_barinma_kontrol ON barinma_kaydi;
CREATE TRIGGER trg_barinma_kontrol
BEFORE INSERT OR UPDATE ON barinma_kaydi
FOR EACH ROW
EXECUTE FUNCTION fn_trg_barinma_kontrol();


-- ============================================================================
-- FILE: 03_procedures_functions.sql
-- ============================================================================
-- ============================================================================
-- 03_procedures_functions.sql : Uygulamada Kullanilan 5 Adet Sakli Yordam / Fonksiyon
-- (Tetikleyiciler icin tanimlananlar haric en az 4 adet sarti fazlasiyla saglanir)
-- ============================================================================

-- 1) KURAL 27: Barinma alanlarinin aktif kisi sayisi ve doluluk oranini hesaplar.
CREATE OR REPLACE FUNCTION fn_barinma_doluluk_listele(p_mahalle_id INT DEFAULT NULL)
RETURNS TABLE (
    barinma_id INT,
    alan_adi VARCHAR,
    alan_tipi VARCHAR,
    mahalle_adi VARCHAR,
    ilce_adi VARCHAR,
    kapasite INT,
    aktif_kisi BIGINT,
    bos_kapasite BIGINT,
    doluluk_orani NUMERIC(5,2),
    durum VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        ba.barinma_id::INT,
        ba.alan_adi::VARCHAR,
        ba.alan_tipi::VARCHAR,
        m.mahalle_adi::VARCHAR,
        ic.ilce_adi::VARCHAR,
        ba.kapasite::INT,
        COUNT(bk.kayit_id)::BIGINT AS aktif_kisi,
        (ba.kapasite - COUNT(bk.kayit_id))::BIGINT AS bos_kapasite,
        ROUND((COUNT(bk.kayit_id)::NUMERIC / ba.kapasite) * 100, 2)::NUMERIC(5,2) AS doluluk_orani,
        ba.durum::VARCHAR
    FROM barinma_alani ba
    JOIN mahalle m ON m.mahalle_id = ba.mahalle_id
    JOIN ilce ic ON ic.ilce_id = m.ilce_id
    LEFT JOIN barinma_kaydi bk
        ON bk.barinma_id = ba.barinma_id AND bk.cikis_tarihi IS NULL
    WHERE p_mahalle_id IS NULL OR ba.mahalle_id = p_mahalle_id
    GROUP BY ba.barinma_id, ba.alan_adi, ba.alan_tipi, m.mahalle_adi, ic.ilce_id, ic.ilce_adi, ba.kapasite, ba.durum
    ORDER BY 9 DESC, ba.barinma_id;
END;
$$ LANGUAGE plpgsql;


-- 2) Genel Arama Fonksiyonu: Kisi, Yardim Talebi, Gorev ve Stok kayitlarinda metin aramasi yapar.
CREATE OR REPLACE FUNCTION fn_genel_arama(p_arama TEXT)
RETURNS TABLE (
    modul VARCHAR,
    kayit_id INT,
    baslik VARCHAR,
    detay TEXT,
    durum VARCHAR,
    tarih TIMESTAMP
) AS $$
DECLARE
    v_q TEXT := '%' || COALESCE(TRIM(p_arama), '') || '%';
BEGIN
    RETURN QUERY
    SELECT
        sub.modul::VARCHAR,
        sub.kayit_id::INT,
        sub.baslik::VARCHAR,
        sub.detay::TEXT,
        sub.durum::VARCHAR,
        sub.tarih::TIMESTAMP
    FROM (
        SELECT
            'KISI'::TEXT AS modul,
            k.kisi_id::INT AS kayit_id,
            (k.ad || ' ' || k.soyad)::TEXT AS baslik,
            ('TC: ' || k.tc_no || ' | Tel: ' || k.telefon || ' | Mahalle: ' || m.mahalle_adi)::TEXT AS detay,
            TRIM(BOTH ', ' FROM
                CASE WHEN p.kisi_id IS NOT NULL THEN 'Personel, ' ELSE '' END ||
                CASE WHEN g.kisi_id IS NOT NULL THEN 'Gonullu, ' ELSE '' END ||
                CASE WHEN a.kisi_id IS NOT NULL THEN 'Afetzede' ELSE '' END
            )::TEXT AS durum,
            COALESCE(a.kayit_tarihi, CURRENT_TIMESTAMP)::TIMESTAMP AS tarih
        FROM kisi k
        JOIN mahalle m ON m.mahalle_id = k.mahalle_id
        LEFT JOIN personel p ON p.kisi_id = k.kisi_id
        LEFT JOIN gonullu g ON g.kisi_id = k.kisi_id
        LEFT JOIN afetzede a ON a.kisi_id = k.kisi_id
        WHERE k.ad ILIKE v_q OR k.soyad ILIKE v_q OR k.tc_no ILIKE v_q OR m.mahalle_adi ILIKE v_q

        UNION ALL

        SELECT
            'YARDIM_TALEBI'::TEXT,
            yt.talep_id::INT,
            (yt.talep_turu || ' (' || yt.aciliyet || ')')::TEXT,
            (k.ad || ' ' || k.soyad || ' - ' || m.mahalle_adi || ': ' || yt.aciklama)::TEXT,
            yt.durum::TEXT,
            yt.talep_zamani::TIMESTAMP
        FROM yardim_talebi yt
        JOIN kisi k ON k.kisi_id = yt.kisi_id
        JOIN mahalle m ON m.mahalle_id = yt.mahalle_id
        WHERE yt.talep_turu ILIKE v_q OR yt.aciklama ILIKE v_q OR m.mahalle_adi ILIKE v_q OR k.ad ILIKE v_q

        UNION ALL

        SELECT
            'GOREV'::TEXT,
            gr.gorev_id::INT,
            (gr.oncelik || ' - ' || e.ekip_adi)::TEXT,
            (ao.baslik || ' | ' || gr.gorev_aciklamasi)::TEXT,
            gr.durum::TEXT,
            gr.atanma_zamani::TIMESTAMP
        FROM gorev gr
        JOIN ekip e ON e.ekip_id = gr.ekip_id
        JOIN afet_olayi ao ON ao.afet_id = gr.afet_id
        WHERE gr.gorev_aciklamasi ILIKE v_q OR e.ekip_adi ILIKE v_q OR ao.baslik ILIKE v_q

        UNION ALL

        SELECT
            'DEPO_STOK'::TEXT,
            ds.depo_stok_id::INT,
            (d.depo_adi || ' - ' || mz.malzeme_adi)::TEXT,
            ('Miktar: ' || ds.miktar || ' ' || mz.birim || ' | Kritik Sinir: ' || mz.kritik_stok_siniri)::TEXT,
            (CASE WHEN ds.miktar < mz.kritik_stok_siniri THEN 'KRITIK' ELSE 'YETERLI' END)::TEXT,
            CURRENT_TIMESTAMP::TIMESTAMP
        FROM depo_stok ds
        JOIN depo d ON d.depo_id = ds.depo_id
        JOIN malzeme mz ON mz.malzeme_id = ds.malzeme_id
        WHERE d.depo_adi ILIKE v_q OR mz.malzeme_adi ILIKE v_q
    ) AS sub
    ORDER BY sub.tarih DESC, sub.kayit_id DESC;
END;
$$ LANGUAGE plpgsql;


-- 3) KURAL 11-14: Yeni gorev olusturur, talebe bagliysa talep durumunu gunceller, opsiyonel arac atar.
CREATE OR REPLACE PROCEDURE sp_gorev_olustur(
    p_aciklama TEXT,
    p_oncelik VARCHAR,
    p_ekip_id INT,
    p_afet_id INT,
    p_talep_id INT DEFAULT NULL,
    p_arac_id INT DEFAULT NULL
)
LANGUAGE plpgsql AS $$
DECLARE
    v_gorev_id INT;
BEGIN
    INSERT INTO gorev (gorev_aciklamasi, oncelik, durum, atanma_zamani, ekip_id, afet_id, talep_id)
    VALUES (p_aciklama, p_oncelik, 'DEVAM_EDIYOR', CURRENT_TIMESTAMP, p_ekip_id, p_afet_id, p_talep_id)
    RETURNING gorev_id INTO v_gorev_id;

    IF p_talep_id IS NOT NULL THEN
        UPDATE yardim_talebi
        SET durum = 'ISLEMDE'
        WHERE talep_id = p_talep_id AND durum = 'BEKLIYOR';
    END IF;

    IF p_arac_id IS NOT NULL THEN
        INSERT INTO gorev_arac (kullanim_baslangic, gorev_id, arac_id)
        VALUES (CURRENT_TIMESTAMP, v_gorev_id, p_arac_id);
    END IF;
END;
$$;


-- 4) KURAL 20-23: Sevkiyat olusturup kalem ekler (tetikleyicilerle stogu dusurur ve uyari uretir).
CREATE OR REPLACE PROCEDURE sp_sevkiyat_baslat_ve_kalem_ekle(
    p_depo_id INT,
    p_arac_id INT,
    p_hedef_mahalle_id INT,
    p_hedef_barinma_id INT,
    p_malzeme_id INT,
    p_miktar INT
)
LANGUAGE plpgsql AS $$
DECLARE
    v_sevk_id INT;
BEGIN
    INSERT INTO sevkiyat (cikis_zamani, durum, depo_id, arac_id, hedef_mahalle_id, hedef_barinma_id)
    VALUES (CURRENT_TIMESTAMP, 'YOLDA', p_depo_id, p_arac_id, p_hedef_mahalle_id, p_hedef_barinma_id)
    RETURNING sevkiyat_id INTO v_sevk_id;

    INSERT INTO sevkiyat_kalem (miktar, sevkiyat_id, malzeme_id)
    VALUES (p_miktar, v_sevk_id, p_malzeme_id);
END;
$$;


-- 5) KURAL 30-31: Durum raporu ekler ve etkilenen mahalle kontrolunu dogrular.
CREATE OR REPLACE PROCEDURE sp_durum_raporu_ekle(
    p_kisi_id INT,
    p_afet_id INT,
    p_mahalle_id INT,
    p_hasar_seviyesi VARCHAR,
    p_ozet TEXT
)
LANGUAGE plpgsql AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM afet_mahalle
        WHERE afet_id = p_afet_id AND mahalle_id = p_mahalle_id
    ) THEN
        RAISE EXCEPTION 'Kural 31 ihlali: Secilen mahalle bu afet olayindan etkilenen mahalleler arasinda degildir.';
    END IF;

    INSERT INTO durum_raporu (olusturulma_zamani, ozet, hasar_seviyesi, kisi_id, afet_id, mahalle_id)
    VALUES (CURRENT_TIMESTAMP, p_ozet, p_hasar_seviyesi, p_kisi_id, p_afet_id, p_mahalle_id);
END;
$$;


-- ============================================================================
-- FILE: 04_seed_data.sql
-- ============================================================================
-- ============================================================================
-- 04_seed_data.sql : 25 Tablo Icin Ornek Veriler (Sakarya / Marmara Senaryosu)
-- ============================================================================

-- 1. KONUM
INSERT INTO il (il_adi, plaka_kodu) VALUES
('Sakarya', '54'),
('Kocaeli', '41'),
('Duzce', '81');

INSERT INTO ilce (ilce_adi, il_id) VALUES
('Serdivan', 1),
('Adapazari', 1),
('Erenler', 1),
('Izmit', 2),
('Merkez', 3);

INSERT INTO mahalle (mahalle_adi, risk_seviyesi, ilce_id) VALUES
('Kemalpasa', 'YUKSEK', 1),
('Istiklal', 'ORTA', 1),
('Cumhuriyet', 'KRITIK', 2),
('Semerciler', 'YUKSEK', 2),
('Dilmen', 'ORTA', 3),
('Yahya Kaptan', 'DUSUK', 4);

-- 2. AFET TURLERI VE OLAYLARI
INSERT INTO afet_turu (tur_adi, aciklama) VALUES
('Deprem', 'Yerkabugu kirilmalarina bagli sismik afet'),
('Sel', 'Asiri yagis ve taskin kaynakli su baskini'),
('Heyelan', 'Yamaç egimi ve yagisa bagli toprak kaymasi');

INSERT INTO afet_olayi (baslik, buyukluk_siddet, baslangic_zamani, bitis_zamani, durum, afet_turu_id) VALUES
('Sakarya Merkez Depremi', 5.8, NOW() - INTERVAL '2 days', NULL, 'AKTIF', 1),
('Adapazari Taskin Olayi', 3.5, NOW() - INTERVAL '10 days', NOW() - INTERVAL '7 days', 'SONA_ERDI', 2);

INSERT INTO afet_mahalle (afet_id, mahalle_id) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(2, 5);

-- 3. KISILER VE KALITIM (Kisi -> Personel, Gonullu, Afetzede)
INSERT INTO kisi (tc_no, ad, soyad, telefon, kan_grubu, mahalle_id) VALUES
('11111111110', 'Ahmet', 'Yilmaz', '05321112233', 'A Rh+', 1),    -- 1: Personel
('22222222220', 'Ayse', 'Demir', '05332223344', '0 Rh+', 2),     -- 2: Personel + Gonullu (ortusen)
('33333333330', 'Mehmet', 'Kaya', '05343334455', 'B Rh+', 3),    -- 3: Gonullu + Afetzede (ortusen)
('44444444440', 'Fatma', 'Sahin', '05354445566', 'AB Rh+', 3),   -- 4: Sadece Afetzede
('55555555550', 'Mustafa', 'Celik', '05365556677', 'A Rh-', 4),  -- 5: Sadece Afetzede
('66666666660', 'Zeynep', 'Aydin', '05376667788', '0 Rh-', 1),   -- 6: Gonullu
('77777777770', 'Emre', 'Koc', '05387778899', 'B Rh-', 6);       -- 7: Hicbir role ait olmayan kisi

INSERT INTO personel (kisi_id, sicil_no, unvan, uzmanlik_alani) VALUES
(1, 'AFAD-5401', 'Koordinator', 'Arama Kurtarma'),
(2, 'AFAD-5402', 'Lojistik Uzmani', 'Depo ve Sevkiyat');

INSERT INTO gonullu (kisi_id, egitim_durumu, musaitlik_durumu) VALUES
(2, 'Ilk Yardim ve Afet Bilinci', 'MUSAIT'),
(3, 'Hafif Arama Kurtarma', 'GOREVDE'),
(6, 'Psikososyal Destek', 'MUSAIT');

INSERT INTO afetzede (kisi_id, hasar_durumu, ozel_ihtiyac, kayit_tarihi, afet_id) VALUES
(3, 'Az Hasarli', 'Yok', NOW() - INTERVAL '1 day', 1),
(4, 'Agir Hasarli', 'Bebek mamasi ve battaniye', NOW() - INTERVAL '1 day', 1),
(5, 'Orta Hasarli', 'Kronik ilac destegi', NOW() - INTERVAL '1 day', 1);

-- 4. DURUM RAPORLARI
INSERT INTO durum_raporu (olusturulma_zamani, ozet, hasar_seviyesi, kisi_id, afet_id, mahalle_id) VALUES
(NOW() - INTERVAL '1 day', 'Kemalpasa mahallesinde 3 binada orta hasar tespit edildi, elektrik kesik.', 'ORTA', 1, 1, 1),
(NOW() - INTERVAL '18 hours', 'Cumhuriyet mahallesinde toplanma alani kuruldu, gida ihtiyaci var.', 'AGIR', 2, 1, 3);

-- 5. EKIPLER VE UYELER
INSERT INTO ekip (ekip_adi, ekip_turu, aktif_mi) VALUES
('Sakarya AKUT-1', 'Arama Kurtarma', TRUE),
('Lojistik Destek Timi', 'Lojistik', TRUE);

INSERT INTO ekip_uye (rol, katilma_tarihi, ayrilma_tarihi, ekip_id, kisi_id) VALUES
('Ekip Lideri', CURRENT_DATE - 30, NULL, 1, 1),
('Saha Gonullusu', CURRENT_DATE - 10, NULL, 1, 3),
('Sevkiyat Sorumlusu', CURRENT_DATE - 20, NULL, 2, 2),
('Dagitim Gonullusu', CURRENT_DATE - 5, NULL, 2, 6);

-- 6. YARDIM TALEPLERI, ARACLAR VE GOREVLER
INSERT INTO yardim_talebi (talep_turu, aciliyet, durum, talep_zamani, aciklama, kisi_id, mahalle_id) VALUES
('Barinma ve Battaniye', 'ACIL', 'ISLEMDE', NOW() - INTERVAL '16 hours', '4 kisilik aile icin cadir ve battaniye talebi.', 4, 3),
('Gida ve Ilac', 'YUKSEK', 'BEKLIYOR', NOW() - INTERVAL '8 hours', 'Diyabet ilaci ve temiz icme suyu ihtiyaci.', 5, 4);

INSERT INTO arac (plaka, arac_tipi, kapasite, durum) VALUES
('54 AFD 001', 'Kurtarma Kamyonu', 3500, 'GOREVDE'),
('54 AFD 002', 'Panelvan Lojistik', 1500, 'MUSAIT'),
('54 AFD 003', 'Ambulans', 800, 'MUSAIT');

INSERT INTO gorev (gorev_aciklamasi, oncelik, durum, atanma_zamani, tamamlanma_zamani, ekip_id, afet_id, talep_id) VALUES
('Cumhuriyet mahallesine cadir kurulumu ve hasar tespiti', 'ACIL', 'DEVAM_EDIYOR', NOW() - INTERVAL '15 hours', NULL, 1, 1, 1),
('Kemalpasa ana arter guvenlik taramasi', 'ORTA', 'TAMAMLANDI', NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 day', 1, 1, NULL);

INSERT INTO gorev_arac (kullanim_baslangic, kullanim_bitis, gorev_id, arac_id) VALUES
(NOW() - INTERVAL '15 hours', NULL, 1, 1),
(NOW() - INTERVAL '2 days', NOW() - INTERVAL '1 day', 2, 2);

-- 7. BARINMA ALANLARI VE KAYITLARI
INSERT INTO barinma_alani (alan_adi, alan_tipi, kapasite, durum, mahalle_id) VALUES
('Serdivan Spor Salonu', 'Kapali Salon', 150, 'AKTIF', 1),
('Adapazari Millet Bahcesi Cadir Kent', 'Cadir Kent', 300, 'AKTIF', 3);

INSERT INTO barinma_kaydi (giris_tarihi, cikis_tarihi, kisi_id, barinma_id) VALUES
(NOW() - INTERVAL '20 hours', NULL, 4, 2),
(NOW() - INTERVAL '19 hours', NULL, 5, 1);

-- 8. DEPO, MALZEME, STOK, UYARI VE SEVKIYATLAR
INSERT INTO depo (depo_adi, adres, kapasite, mahalle_id) VALUES
('Serdivan Ana Afet Deposu', 'Istiklal Mah. Baglar Cad. No:12', 50000, 2),
('Adapazari Bolge Deposu', 'Cumhuriyet Mah. Ataturk Blv. No:45', 35000, 3);

INSERT INTO malzeme (malzeme_adi, birim, son_kullanma_tarihi, kritik_stok_siniri) VALUES
('Icme Suyu (5L)', 'Adet', CURRENT_DATE + 365, 200),
('Termal Battaniye', 'Adet', NULL, 100),
('Aile Tipi Cadir', 'Adet', NULL, 30),
('Gida Kolisi', 'Koli', CURRENT_DATE + 180, 80);

INSERT INTO depo_stok (miktar, depo_id, malzeme_id) VALUES
(500, 1, 1),
(180, 1, 2),
(45, 1, 3),
(120, 2, 4);

-- Ornek sevkiyat ve kalem ekleme (tetikleyici stogu dusurur; cadir 45 -> 25 duser ve kritik sinir < 30 oldugundan STOK_UYARI otomatik olusur!)
INSERT INTO sevkiyat (cikis_zamani, varis_zamani, durum, depo_id, arac_id, hedef_mahalle_id, hedef_barinma_id) VALUES
(NOW() - INTERVAL '4 hours', NULL, 'YOLDA', 1, 2, 3, 2);

INSERT INTO sevkiyat_kalem (miktar, sevkiyat_id, malzeme_id) VALUES
(20, 1, 3),
(100, 1, 1);


