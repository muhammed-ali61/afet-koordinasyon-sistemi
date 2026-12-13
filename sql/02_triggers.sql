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
