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
