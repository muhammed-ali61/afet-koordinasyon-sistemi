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
