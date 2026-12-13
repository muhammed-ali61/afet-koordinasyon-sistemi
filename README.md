# Afet ve Acil Durum Koordinasyon Sistemi (BSM 211)

**Yaklaşım:** Database-First (PostgreSQL + C# Windows Forms / .NET 9 + Npgsql)

## Klasör Yapısı
- `docs/afet_db_vb_diyagram.drawio` — Crow's Foot + Kalıtım (`O`) VB/ER Diyagramı (25 tablo)
- `docs/iliskisel-sema.md` — Metinsel İlişkisel Şema
- `sql/01_schema.sql` — 25 tablo, kalıtım, `UNIQUE`, `CHECK`, kısmi indeks ve yabancı anahtarlar
- `sql/01b_defaults_and_checks.sql` — Mevcut tablolara DEFAULT/CHECK ve kısmi indeks ekleme betiği
- `sql/02_triggers.sql` — 6 adet PostgreSQL tetikleyicisi (`Kural 10, 15, 16, 18, 22, 23, 26, 27`)
- `sql/03_procedures_functions.sql` — 5 adet saklı yordam / fonksiyon (tetikleyiciler hariç)
- `sql/04_seed_data.sql` — Örnek başlangıç verileri
- `sql/04b_ek_test_verileri.sql` — 6 uygulama sekmesi için ek test verileri
- `sql/install_all.sql` — Tek seferde çalıştırılabilen birleşik SQL kurulum dosyası
- `AfetKoordinasyonApp/` — C# Windows Forms uygulaması

---

## Adım Adım Kurulum ve Çalıştırma

### 1. PostgreSQL Veritabanını Oluşturma (pgAdmin 4)
1. **pgAdmin 4** uygulamasını açın ve PostgreSQL sunucunuza bağlanın.
2. Sol menüde **Databases** üzerine sağ tıklayın → **Create** → **Database...**
3. Database adı olarak **`afet_db`** yazın ve **Save** butonuna basın.
4. Oluşturduğunuz **`afet_db`** üzerine sağ tıklayın → **Query Tool** seçin.
5. Query Tool'daki dosya aç simgesinden `sql/install_all.sql` dosyasını açın ve **Execute (F5)** butonuna basın.
   - Bu işlem 25 tabloyu, 6 tetikleyiciyi, 5 saklı yordam/fonksiyonu ve örnek verileri oluşturur.

### 2. C# Windows Forms Uygulamasını Çalıştırma
1. Terminal (PowerShell) veya Visual Studio ile `AfetKoordinasyonApp` klasörüne gidin:
   ```powershell
   cd "C:\Users\Muhhammet Ali\.gemini\antigravity\scratch\afet-koordinasyon-sistemi\AfetKoordinasyonApp"
   dotnet run
   ```
   *(İsterseniz Visual Studio 2022+ ile `AfetKoordinasyonApp.csproj` dosyasını açıp **F5** ile de başlatabilirsiniz.)*
2. İlk açılışta **Bağlantı Ayarları** sekmesine giderek PostgreSQL kullanıcı şifrenizi girin ve **"Bağlantıyı Test Et & Kaydet"** butonuna tıklayın.
3. Ardından **Tüm Verileri Yenile** ile tüm sekmelerdeki verileri görüntüleyip Arama, Ekleme, Güncelleme, Silme, Tetikleyici ve Saklı Yordam senaryolarını test edebilirsiniz.
