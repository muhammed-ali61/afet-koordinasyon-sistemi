-- ============================================================================
-- 01b_defaults_and_checks.sql
-- Mevcut 25 tabloya tum DEFAULT degerlerini, CHECK kisitlarini ve
-- Kural 26 kismi benzersiz indeksini tek seferde ekler.
-- ============================================================================

-- 1. MAHALLE
ALTER TABLE mahalle ALTER COLUMN risk_seviyesi SET DEFAULT 'ORTA';
ALTER TABLE mahalle DROP CONSTRAINT IF EXISTS chk_mahalle_risk;
ALTER TABLE mahalle ADD CONSTRAINT chk_mahalle_risk
    CHECK (risk_seviyesi IN ('DUSUK', 'ORTA', 'YUKSEK', 'KRITIK'));

-- 2. AFET_OLAYI
ALTER TABLE afet_olayi ALTER COLUMN baslangic_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE afet_olayi ALTER COLUMN durum SET DEFAULT 'AKTIF';
ALTER TABLE afet_olayi DROP CONSTRAINT IF EXISTS chk_afet_buyukluk;
ALTER TABLE afet_olayi ADD CONSTRAINT chk_afet_buyukluk
    CHECK (buyukluk_siddet >= 0);
ALTER TABLE afet_olayi DROP CONSTRAINT IF EXISTS chk_afet_durum;
ALTER TABLE afet_olayi ADD CONSTRAINT chk_afet_durum
    CHECK (durum IN ('AKTIF', 'KONTROL_ALTINDA', 'SONA_ERDI'));
ALTER TABLE afet_olayi DROP CONSTRAINT IF EXISTS chk_afet_tarih;
ALTER TABLE afet_olayi ADD CONSTRAINT chk_afet_tarih
    CHECK (bitis_zamani IS NULL OR bitis_zamani >= baslangic_zamani);

-- 3. KISI
ALTER TABLE kisi DROP CONSTRAINT IF EXISTS chk_kisi_tc;
ALTER TABLE kisi ADD CONSTRAINT chk_kisi_tc
    CHECK (tc_no ~ '^[0-9]{11}$');

-- 4. GONULLU
ALTER TABLE gonullu ALTER COLUMN musaitlik_durumu SET DEFAULT 'MUSAIT';
ALTER TABLE gonullu DROP CONSTRAINT IF EXISTS chk_gonullu_musaitlik;
ALTER TABLE gonullu ADD CONSTRAINT chk_gonullu_musaitlik
    CHECK (musaitlik_durumu IN ('MUSAIT', 'GOREVDE', 'IZINLI'));

-- 5. AFETZEDE
ALTER TABLE afetzede ALTER COLUMN kayit_tarihi SET DEFAULT CURRENT_TIMESTAMP;

-- 6. DURUM_RAPORU
ALTER TABLE durum_raporu ALTER COLUMN olusturulma_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE durum_raporu DROP CONSTRAINT IF EXISTS chk_rapor_hasar;
ALTER TABLE durum_raporu ADD CONSTRAINT chk_rapor_hasar
    CHECK (hasar_seviyesi IN ('AZ', 'ORTA', 'AGIR', 'YIKIK'));

-- 7. EKIP
ALTER TABLE ekip ALTER COLUMN aktif_mi SET DEFAULT TRUE;

-- 8. EKIP_UYE
ALTER TABLE ekip_uye ALTER COLUMN katilma_tarihi SET DEFAULT CURRENT_DATE;
ALTER TABLE ekip_uye DROP CONSTRAINT IF EXISTS chk_ekip_uye_tarih;
ALTER TABLE ekip_uye ADD CONSTRAINT chk_ekip_uye_tarih
    CHECK (ayrilma_tarihi IS NULL OR ayrilma_tarihi >= katilma_tarihi);

-- 9. YARDIM_TALEBI
ALTER TABLE yardim_talebi ALTER COLUMN aciliyet SET DEFAULT 'ORTA';
ALTER TABLE yardim_talebi ALTER COLUMN durum SET DEFAULT 'BEKLIYOR';
ALTER TABLE yardim_talebi ALTER COLUMN talep_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE yardim_talebi DROP CONSTRAINT IF EXISTS chk_talep_aciliyet;
ALTER TABLE yardim_talebi ADD CONSTRAINT chk_talep_aciliyet
    CHECK (aciliyet IN ('DUSUK', 'ORTA', 'YUKSEK', 'ACIL'));
ALTER TABLE yardim_talebi DROP CONSTRAINT IF EXISTS chk_talep_durum;
ALTER TABLE yardim_talebi ADD CONSTRAINT chk_talep_durum
    CHECK (durum IN ('BEKLIYOR', 'ISLEMDE', 'TAMAMLANDI', 'IPTAL'));

-- 10. GOREV
ALTER TABLE gorev ALTER COLUMN oncelik SET DEFAULT 'ORTA';
ALTER TABLE gorev ALTER COLUMN durum SET DEFAULT 'BEKLIYOR';
ALTER TABLE gorev ALTER COLUMN atanma_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE gorev DROP CONSTRAINT IF EXISTS chk_gorev_oncelik;
ALTER TABLE gorev ADD CONSTRAINT chk_gorev_oncelik
    CHECK (oncelik IN ('DUSUK', 'ORTA', 'YUKSEK', 'ACIL'));
ALTER TABLE gorev DROP CONSTRAINT IF EXISTS chk_gorev_durum;
ALTER TABLE gorev ADD CONSTRAINT chk_gorev_durum
    CHECK (durum IN ('BEKLIYOR', 'DEVAM_EDIYOR', 'TAMAMLANDI', 'IPTAL'));

-- 11. ARAC
ALTER TABLE arac ALTER COLUMN durum SET DEFAULT 'MUSAIT';
ALTER TABLE arac DROP CONSTRAINT IF EXISTS chk_arac_kapasite;
ALTER TABLE arac ADD CONSTRAINT chk_arac_kapasite
    CHECK (kapasite > 0);
ALTER TABLE arac DROP CONSTRAINT IF EXISTS chk_arac_durum;
ALTER TABLE arac ADD CONSTRAINT chk_arac_durum
    CHECK (durum IN ('MUSAIT', 'GOREVDE', 'BAKIMDA'));

-- 12. GOREV_ARAC
ALTER TABLE gorev_arac ALTER COLUMN kullanim_baslangic SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE gorev_arac DROP CONSTRAINT IF EXISTS chk_gorev_arac_tarih;
ALTER TABLE gorev_arac ADD CONSTRAINT chk_gorev_arac_tarih
    CHECK (kullanim_bitis IS NULL OR kullanim_bitis >= kullanim_baslangic);

-- 13. BARINMA_ALANI
ALTER TABLE barinma_alani ALTER COLUMN durum SET DEFAULT 'AKTIF';
ALTER TABLE barinma_alani DROP CONSTRAINT IF EXISTS chk_barinma_kapasite;
ALTER TABLE barinma_alani ADD CONSTRAINT chk_barinma_kapasite
    CHECK (kapasite > 0);
ALTER TABLE barinma_alani DROP CONSTRAINT IF EXISTS chk_barinma_durum;
ALTER TABLE barinma_alani ADD CONSTRAINT chk_barinma_durum
    CHECK (durum IN ('AKTIF', 'DOLU', 'KAPALI'));

-- 14. BARINMA_KAYDI (+ Kural 26 Kismi Indeks)
ALTER TABLE barinma_kaydi ALTER COLUMN giris_tarihi SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE barinma_kaydi DROP CONSTRAINT IF EXISTS chk_barinma_kaydi_tarih;
ALTER TABLE barinma_kaydi ADD CONSTRAINT chk_barinma_kaydi_tarih
    CHECK (cikis_tarihi IS NULL OR cikis_tarihi >= giris_tarihi);

CREATE UNIQUE INDEX IF NOT EXISTS uq_aktif_barinma_kisi
    ON barinma_kaydi(kisi_id)
    WHERE cikis_tarihi IS NULL;

-- 15. DEPO
ALTER TABLE depo DROP CONSTRAINT IF EXISTS chk_depo_kapasite;
ALTER TABLE depo ADD CONSTRAINT chk_depo_kapasite
    CHECK (kapasite > 0);

-- 16. MALZEME
ALTER TABLE malzeme ALTER COLUMN kritik_stok_siniri SET DEFAULT 0;
ALTER TABLE malzeme DROP CONSTRAINT IF EXISTS chk_malzeme_kritik;
ALTER TABLE malzeme ADD CONSTRAINT chk_malzeme_kritik
    CHECK (kritik_stok_siniri >= 0);

-- 17. DEPO_STOK
ALTER TABLE depo_stok ALTER COLUMN miktar SET DEFAULT 0;
ALTER TABLE depo_stok DROP CONSTRAINT IF EXISTS chk_depo_stok_miktar;
ALTER TABLE depo_stok ADD CONSTRAINT chk_depo_stok_miktar
    CHECK (miktar >= 0);

-- 18. STOK_UYARI
ALTER TABLE stok_uyari ALTER COLUMN uyari_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE stok_uyari ALTER COLUMN durum SET DEFAULT 'AKTIF';
ALTER TABLE stok_uyari DROP CONSTRAINT IF EXISTS chk_stok_uyari_durum;
ALTER TABLE stok_uyari ADD CONSTRAINT chk_stok_uyari_durum
    CHECK (durum IN ('AKTIF', 'INCELENDI', 'COZULDU'));

-- 19. SEVKIYAT
ALTER TABLE sevkiyat ALTER COLUMN cikis_zamani SET DEFAULT CURRENT_TIMESTAMP;
ALTER TABLE sevkiyat ALTER COLUMN durum SET DEFAULT 'HAZIRLANIYOR';
ALTER TABLE sevkiyat DROP CONSTRAINT IF EXISTS chk_sevkiyat_durum;
ALTER TABLE sevkiyat ADD CONSTRAINT chk_sevkiyat_durum
    CHECK (durum IN ('HAZIRLANIYOR', 'YOLDA', 'TESLIM_EDILDI', 'IPTAL'));
ALTER TABLE sevkiyat DROP CONSTRAINT IF EXISTS chk_sevkiyat_tarih;
ALTER TABLE sevkiyat ADD CONSTRAINT chk_sevkiyat_tarih
    CHECK (varis_zamani IS NULL OR varis_zamani >= cikis_zamani);

-- 20. SEVKIYAT_KALEM
ALTER TABLE sevkiyat_kalem DROP CONSTRAINT IF EXISTS chk_sevkiyat_kalem_miktar;
ALTER TABLE sevkiyat_kalem ADD CONSTRAINT chk_sevkiyat_kalem_miktar
    CHECK (miktar > 0);
