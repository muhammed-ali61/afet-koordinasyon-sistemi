# Afet ve Acil Koordinasyon Sistemi — 25 Tablo Tam Kurulum & Bağıntı Rehberi (pgAdmin 4)

> **Kullanım:** Tabloları `1 → 25` sırasıyla oluşturun.
> - **Metin Default'lar** pgAdmin'de tek tırnakla yazılır (`'AKTIF'`, `'MUSAIT'`).
> - **`ON UPDATE`** tüm `FK` ilişkilerinde **`CASCADE`**, **`ON DELETE`** ise aşağıda tablolarda belirtilen **`RESTRICT` / `CASCADE` / `SET NULL`** olarak seçilir.

---

## 1. `il`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `il_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `il_adi` | `VARCHAR(100)` | `NOT NULL` | — | — | — | — |
| `plaka_kodu` | `CHAR(2)` | `NOT NULL` | — | **UNIQUE** | — | — |

## 2. `ilce`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `ilce_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `ilce_adi` | `VARCHAR(100)` | `NOT NULL` | — | — | — | — |
| `il_id` | `INTEGER` | `NOT NULL` | — | **FK** | `il(il_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 3. `mahalle`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `mahalle_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `mahalle_adi` | `VARCHAR(120)` | `NOT NULL` | — | — | — | — |
| `risk_seviyesi` | `VARCHAR(30)` | `NOT NULL` | `'ORTA'` | `CHECK (risk_seviyesi IN ('DUSUK','ORTA','YUKSEK','KRITIK'))` | — | — |
| `ilce_id` | `INTEGER` | `NOT NULL` | — | **FK** | `ilce(ilce_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

---

## 4. `afet_turu`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `afet_turu_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `tur_adi` | `VARCHAR(80)` | `NOT NULL` | — | **UNIQUE** | — | — |
| `aciklama` | `TEXT` | `NULL` | — | — | — | — |

## 5. `afet_olayi`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `afet_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `baslik` | `VARCHAR(150)` | `NOT NULL` | — | — | — | — |
| `buyukluk_siddet` | `REAL` | `NULL` | — | `CHECK (buyukluk_siddet >= 0)` | — | — |
| `baslangic_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `bitis_zamani` | `TIMESTAMP` | `NULL` | — | `CHECK (bitis_zamani IS NULL OR bitis_zamani >= baslangic_zamani)` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'AKTIF'` | `CHECK (durum IN ('AKTIF','KONTROL_ALTINDA','SONA_ERDI'))` | — | — |
| `afet_turu_id` | `INTEGER` | `NOT NULL` | — | **FK** | `afet_turu(afet_turu_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 6. `afet_mahalle`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `afet_mahalle_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `afet_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `afet_olayi(afet_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
*(Tablo düzeyinde kısıt: `UNIQUE (afet_id, mahalle_id)`)*

---

## 7. `kisi`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kisi_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `tc_no` | `CHAR(11)` | `NOT NULL` | — | **UNIQUE**, `CHECK (tc_no ~ '^[0-9]{11}$')` | — | — |
| `ad` | `VARCHAR(80)` | `NOT NULL` | — | — | — | — |
| `soyad` | `VARCHAR(80)` | `NOT NULL` | — | — | — | — |
| `telefon` | `VARCHAR(20)` | `NOT NULL` | — | — | — | — |
| `kan_grubu` | `VARCHAR(10)` | `NULL` | — | — | — | — |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 8. `personel` *(Kalıtım Alt Türü)*
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **PK**, **FK** | `kisi(kisi_id)` (`1:1 Kalıtım`) | `CASCADE` / `CASCADE` |
| `sicil_no` | `VARCHAR(30)` | `NOT NULL` | — | **UNIQUE** | — | — |
| `unvan` | `VARCHAR(80)` | `NOT NULL` | — | — | — | — |
| `uzmanlik_alani` | `VARCHAR(100)` | `NOT NULL` | — | — | — | — |

## 9. `gonullu` *(Kalıtım Alt Türü)*
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **PK**, **FK** | `kisi(kisi_id)` (`1:1 Kalıtım`) | `CASCADE` / `CASCADE` |
| `egitim_durumu` | `VARCHAR(80)` | `NOT NULL` | — | — | — | — |
| `musaitlik_durumu` | `VARCHAR(30)` | `NOT NULL` | `'MUSAIT'` | `CHECK (musaitlik_durumu IN ('MUSAIT','GOREVDE','IZINLI'))` | — | — |

## 10. `afetzede` *(Kalıtım Alt Türü)*
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **PK**, **FK** | `kisi(kisi_id)` (`1:1 Kalıtım`) | `CASCADE` / `CASCADE` |
| `hasar_durumu` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `ozel_ihtiyac` | `VARCHAR(200)` | `NULL` | — | — | — | — |
| `kayit_tarihi` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `afet_id` | `INTEGER` | `NOT NULL` | — | **FK** | `afet_olayi(afet_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

---

## 11. `durum_raporu`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `rapor_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `olusturulma_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `ozet` | `TEXT` | `NOT NULL` | — | — | — | — |
| `hasar_seviyesi` | `VARCHAR(30)` | `NOT NULL` | — | `CHECK (hasar_seviyesi IN ('AZ','ORTA','AGIR','YIKIK'))` | — | — |
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **FK** | `personel(kisi_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `afet_id` | `INTEGER` | `NOT NULL` | — | **FK1 (Bileşik)** | `(afet_id, mahalle_id)` → | `CASCADE` / `RESTRICT` |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK1 (Bileşik)** | `afet_mahalle(afet_id, mahalle_id)` | `CASCADE` / `RESTRICT` |

---

## 12. `ekip`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `ekip_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `ekip_adi` | `VARCHAR(100)` | `NOT NULL` | — | — | — | — |
| `ekip_turu` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `aktif_mi` | `BOOLEAN` | `NOT NULL` | `TRUE` | — | — | — |

## 13. `ekip_uye`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `ekip_uye_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `rol` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `katilma_tarihi` | `DATE` | `NOT NULL` | `CURRENT_DATE` | — | — | — |
| `ayrilma_tarihi` | `DATE` | `NULL` | — | `CHECK (ayrilma_tarihi IS NULL OR ayrilma_tarihi >= katilma_tarihi)` | — | — |
| `ekip_id` | `INTEGER` | `NOT NULL` | — | **FK** | `ekip(ekip_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **FK** | `kisi(kisi_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 14. `yardim_talebi`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `talep_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `talep_turu` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `aciliyet` | `VARCHAR(20)` | `NOT NULL` | `'ORTA'` | `CHECK (aciliyet IN ('DUSUK','ORTA','YUKSEK','ACIL'))` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'BEKLIYOR'` | `CHECK (durum IN ('BEKLIYOR','ISLEMDE','TAMAMLANDI','IPTAL'))` | — | — |
| `talep_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `aciklama` | `TEXT` | `NOT NULL` | — | — | — | — |
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **FK** | `afetzede(kisi_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 15. `gorev`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `gorev_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `gorev_aciklamasi` | `TEXT` | `NOT NULL` | — | — | — | — |
| `oncelik` | `VARCHAR(20)` | `NOT NULL` | `'ORTA'` | `CHECK (oncelik IN ('DUSUK','ORTA','YUKSEK','ACIL'))` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'BEKLIYOR'` | `CHECK (durum IN ('BEKLIYOR','DEVAM_EDIYOR','TAMAMLANDI','IPTAL'))` | — | — |
| `atanma_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `tamamlanma_zamani` | `TIMESTAMP` | `NULL` | — | — | — | — |
| `ekip_id` | `INTEGER` | `NOT NULL` | — | **FK** | `ekip(ekip_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `afet_id` | `INTEGER` | `NOT NULL` | — | **FK** | `afet_olayi(afet_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `talep_id` | `INTEGER` | `NULL` | — | **FK (Opsiyonel)** | `yardim_talebi(talep_id)` (`0..1:N`) | `CASCADE` / `SET NULL` |

## 16. `arac`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `arac_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `plaka` | `VARCHAR(20)` | `NOT NULL` | — | **UNIQUE** | — | — |
| `arac_tipi` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `kapasite` | `REAL` | `NOT NULL` | — | `CHECK (kapasite > 0)` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'MUSAIT'` | `CHECK (durum IN ('MUSAIT','GOREVDE','BAKIMDA'))` | — | — |

## 17. `gorev_arac`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `gorev_arac_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `kullanim_baslangic` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `kullanim_bitis` | `TIMESTAMP` | `NULL` | — | `CHECK (kullanim_bitis IS NULL OR kullanim_bitis >= kullanim_baslangic)` | — | — |
| `gorev_id` | `INTEGER` | `NOT NULL` | — | **FK** | `gorev(gorev_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `arac_id` | `INTEGER` | `NOT NULL` | — | **FK** | `arac(arac_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

---

## 18. `barinma_alani`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `barinma_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `alan_adi` | `VARCHAR(120)` | `NOT NULL` | — | — | — | — |
| `alan_tipi` | `VARCHAR(60)` | `NOT NULL` | — | — | — | — |
| `kapasite` | `INTEGER` | `NOT NULL` | — | `CHECK (kapasite > 0)` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'AKTIF'` | `CHECK (durum IN ('AKTIF','DOLU','KAPALI'))` | — | — |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 19. `barinma_kaydi`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kayit_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `giris_tarihi` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `cikis_tarihi` | `TIMESTAMP` | `NULL` | — | `CHECK (cikis_tarihi IS NULL OR cikis_tarihi >= giris_tarihi)` | — | — |
| `kisi_id` | `INTEGER` | `NOT NULL` | — | **FK** | `afetzede(kisi_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `barinma_id` | `INTEGER` | `NOT NULL` | — | **FK** | `barinma_alani(barinma_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
*(Tablo sonrası Kısmi İndeks — Kural 26: `CREATE UNIQUE INDEX uq_aktif_barinma_kisi ON barinma_kaydi(kisi_id) WHERE cikis_tarihi IS NULL;`)*

---

## 20. `depo`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `depo_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `depo_adi` | `VARCHAR(120)` | `NOT NULL` | — | — | — | — |
| `adres` | `TEXT` | `NOT NULL` | — | — | — | — |
| `kapasite` | `REAL` | `NOT NULL` | — | `CHECK (kapasite > 0)` | — | — |
| `mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |

## 21. `malzeme`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `malzeme_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `malzeme_adi` | `VARCHAR(120)` | `NOT NULL` | — | — | — | — |
| `birim` | `VARCHAR(30)` | `NOT NULL` | — | — | — | — |
| `son_kullanma_tarihi` | `DATE` | `NULL` | — | — | — | — |
| `kritik_stok_siniri` | `INTEGER` | `NOT NULL` | `0` | `CHECK (kritik_stok_siniri >= 0)` | — | — |

## 22. `depo_stok`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `depo_stok_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `miktar` | `INTEGER` | `NOT NULL` | `0` | `CHECK (miktar >= 0)` | — | — |
| `depo_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `depo(depo_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `malzeme_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `malzeme(malzeme_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
*(Tablo düzeyinde kısıt: `UNIQUE (depo_id, malzeme_id)`)*

## 23. `stok_uyari`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `uyari_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `uyari_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `mevcut_miktar` | `INTEGER` | `NOT NULL` | — | — | — | — |
| `kritik_sinir` | `INTEGER` | `NOT NULL` | — | — | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'AKTIF'` | `CHECK (durum IN ('AKTIF','INCELENDI','COZULDU'))` | — | — |
| `depo_stok_id` | `INTEGER` | `NOT NULL` | — | **FK** | `depo_stok(depo_stok_id)` (`1:N`) | `CASCADE` / `CASCADE` |

## 24. `sevkiyat`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `sevkiyat_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `cikis_zamani` | `TIMESTAMP` | `NOT NULL` | `CURRENT_TIMESTAMP` | — | — | — |
| `varis_zamani` | `TIMESTAMP` | `NULL` | — | `CHECK (varis_zamani IS NULL OR varis_zamani >= cikis_zamani)` | — | — |
| `durum` | `VARCHAR(30)` | `NOT NULL` | `'HAZIRLANIYOR'` | `CHECK (durum IN ('HAZIRLANIYOR','YOLDA','TESLIM_EDILDI','IPTAL'))` | — | — |
| `depo_id` | `INTEGER` | `NOT NULL` | — | **FK** | `depo(depo_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `arac_id` | `INTEGER` | `NOT NULL` | — | **FK** | `arac(arac_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `hedef_mahalle_id` | `INTEGER` | `NOT NULL` | — | **FK** | `mahalle(mahalle_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
| `hedef_barinma_id` | `INTEGER` | `NULL` | — | **FK (Opsiyonel)** | `barinma_alani(barinma_id)` (`0..1:N`) | `CASCADE` / `RESTRICT` |

## 25. `sevkiyat_kalem`
| Sütun | Tip | Boş? | Default | PK / Kısıt | Bağıntı (FK) | ON UPDATE / ON DELETE |
|---|---|---|---|---|---|---|
| `kalem_id` | `SERIAL` | `NOT NULL` | *(Otomatik)* | **PK** | — | — |
| `miktar` | `INTEGER` | `NOT NULL` | — | `CHECK (miktar > 0)` | — | — |
| `sevkiyat_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `sevkiyat(sevkiyat_id)` (`1:N`) | `CASCADE` / `CASCADE` |
| `malzeme_id` | `INTEGER` | `NOT NULL` | — | **FK**, **UNIQUE (UQ1)** | `malzeme(malzeme_id)` (`1:N`) | `CASCADE` / `RESTRICT` |
*(Tablo düzeyinde kısıt: `UNIQUE (sevkiyat_id, malzeme_id)`)*
