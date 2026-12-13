-- ============================================================================
-- 04b_ek_test_verileri.sql
-- Uygulamanin 6 sekmesine ek test verileri ve sakli yordam/tetikleyici
-- cagrilarini dogrudan ekler.
-- ============================================================================

DO $$
DECLARE
    v_mah_kemalpasa INT;
    v_mah_cumhuriyet INT;
    v_mah_semerciler INT;
    v_afet_id INT;
    v_kemal_id INT;
    v_elif_id INT;
    v_ahmet_id INT;
    v_fatma_id INT;
    v_mehmet_id INT;
    v_talep_id INT;
    v_ekip_akut INT;
    v_ekip_lojistik INT;
    v_arac_amb INT;
    v_arac_pan INT;
    v_barinma_salon INT;
    v_depo_serdivan INT;
    v_malz_battaniye INT;
BEGIN
    SELECT mahalle_id INTO v_mah_kemalpasa FROM mahalle WHERE mahalle_adi = 'Kemalpasa' LIMIT 1;
    SELECT mahalle_id INTO v_mah_cumhuriyet FROM mahalle WHERE mahalle_adi = 'Cumhuriyet' LIMIT 1;
    SELECT mahalle_id INTO v_mah_semerciler FROM mahalle WHERE mahalle_adi = 'Semerciler' LIMIT 1;
    SELECT afet_id INTO v_afet_id FROM afet_olayi WHERE baslik = 'Sakarya Merkez Depremi' LIMIT 1;

    -- 1) KISILER & KALITIM: Kemal Ozturk (Personel + Gonullu) & Elif Arslan (Afetzede)
    INSERT INTO kisi (tc_no, ad, soyad, telefon, kan_grubu, mahalle_id)
    VALUES ('88888888880', 'Kemal', 'Ozturk', '05398889900', 'A Rh+', v_mah_kemalpasa)
    ON CONFLICT (tc_no) DO NOTHING;

    SELECT kisi_id INTO v_kemal_id FROM kisi WHERE tc_no = '88888888880';

    INSERT INTO personel (kisi_id, sicil_no, unvan, uzmanlik_alani)
    VALUES (v_kemal_id, 'AFAD-5403', 'Saha Muhendisi', 'Yapi Hasar')
    ON CONFLICT (kisi_id) DO NOTHING;

    INSERT INTO gonullu (kisi_id, egitim_durumu, musaitlik_durumu)
    VALUES (v_kemal_id, 'Ilk Yardim ve Enkaz', 'MUSAIT')
    ON CONFLICT (kisi_id) DO NOTHING;

    INSERT INTO kisi (tc_no, ad, soyad, telefon, kan_grubu, mahalle_id)
    VALUES ('99999999990', 'Elif', 'Arslan', '05319990011', '0 Rh+', v_mah_semerciler)
    ON CONFLICT (tc_no) DO NOTHING;

    SELECT kisi_id INTO v_elif_id FROM kisi WHERE tc_no = '99999999990';

    INSERT INTO afetzede (kisi_id, hasar_durumu, ozel_ihtiyac, afet_id)
    VALUES (v_elif_id, 'Orta Hasarli', 'Sicak yemek ve cadir', v_afet_id)
    ON CONFLICT (kisi_id) DO NOTHING;

    -- 2) TALEPLER & DURUM RAPORLARI
    SELECT kisi_id INTO v_ahmet_id FROM kisi WHERE tc_no = '11111111110';
    SELECT kisi_id INTO v_fatma_id FROM kisi WHERE tc_no = '44444444440';
    SELECT kisi_id INTO v_mehmet_id FROM kisi WHERE tc_no = '33333333330';

    INSERT INTO yardim_talebi (talep_turu, aciliyet, durum, aciklama, kisi_id, mahalle_id)
    VALUES ('Isitici ve Gida', 'ACIL', 'BEKLIYOR', 'Cadir icinde isitici ve sicak yemek ihtiyaci.', v_fatma_id, v_mah_cumhuriyet)
    RETURNING talep_id INTO v_talep_id;

    CALL sp_durum_raporu_ekle(
        v_ahmet_id,
        v_afet_id,
        v_mah_semerciler,
        'AGIR',
        'Semerciler mahallesinde 2 bina bosaltildi, gida dagitimi basladi.'
    );

    -- 3) EKIP & GOREV (sp_gorev_olustur + ekip_uye)
    SELECT ekip_id INTO v_ekip_akut FROM ekip WHERE ekip_adi = 'Sakarya AKUT-1' LIMIT 1;
    SELECT ekip_id INTO v_ekip_lojistik FROM ekip WHERE ekip_adi = 'Lojistik Destek Timi' LIMIT 1;
    SELECT arac_id INTO v_arac_amb FROM arac WHERE plaka = '54 AFD 003' LIMIT 1;
    SELECT arac_id INTO v_arac_pan FROM arac WHERE plaka = '54 AFD 002' LIMIT 1;

    CALL sp_gorev_olustur(
        'Cumhuriyet mahallesine acil saglik ve isitici sevki',
        'ACIL',
        v_ekip_akut,
        v_afet_id,
        v_talep_id,
        v_arac_amb
    );

    INSERT INTO ekip_uye (rol, ekip_id, kisi_id)
    VALUES ('Hasar Tespit Sorumlusu', v_ekip_lojistik, v_kemal_id);

    -- 4) BARINMA KAYDI (Mehmet Kaya -> Serdivan Spor Salonu)
    SELECT barinma_id INTO v_barinma_salon FROM barinma_alani WHERE alan_adi = 'Serdivan Spor Salonu' LIMIT 1;

    IF NOT EXISTS (SELECT 1 FROM barinma_kaydi WHERE kisi_id = v_mehmet_id AND cikis_tarihi IS NULL) THEN
        INSERT INTO barinma_kaydi (kisi_id, barinma_id)
        VALUES (v_mehmet_id, v_barinma_salon);
    END IF;

    -- 5) DEPO, STOK & SEVKIYAT (90 Battaniye gonderilir -> 180'den 90'a duser, kritik sinir <100 oldugu icin STOK_UYARI olusur)
    SELECT depo_id INTO v_depo_serdivan FROM depo WHERE depo_adi = 'Serdivan Ana Afet Deposu' LIMIT 1;
    SELECT malzeme_id INTO v_malz_battaniye FROM malzeme WHERE malzeme_adi = 'Termal Battaniye' LIMIT 1;

    CALL sp_sevkiyat_baslat_ve_kalem_ekle(
        v_depo_serdivan,
        v_arac_pan,
        v_mah_kemalpasa,
        v_barinma_salon,
        v_malz_battaniye,
        90
    );
END $$;
