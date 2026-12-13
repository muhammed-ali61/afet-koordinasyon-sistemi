namespace AfetKoordinasyonApp;

public partial class MainForm
{
    // --- TAB 4: EKIP & GOREV ---
    private readonly DataGridView _gridGorevler = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbGorevEkip = UiHelpers.CreateComboBox(160);
    private readonly ComboBox _cmbGorevAfet = UiHelpers.CreateComboBox(175);
    private readonly ComboBox _cmbGorevTalep = UiHelpers.CreateComboBox(190);
    private readonly ComboBox _cmbGorevArac = UiHelpers.CreateComboBox(170);
    private readonly ComboBox _cmbGorevOncelik = UiHelpers.CreateComboBox(100);
    private readonly TextBox _txtGorevAciklama = UiHelpers.CreateTextBox(220, "Gorev aciklamasi");

    private readonly DataGridView _gridEkipUyeler = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbUyeEkip = UiHelpers.CreateComboBox(165);
    private readonly ComboBox _cmbUyeKisi = UiHelpers.CreateComboBox(215);
    private readonly TextBox _txtUyeRol = UiHelpers.CreateTextBox(150, "Saha Gorevlisi");

    // --- TAB 5: BARINMA & DOLULUK ---
    private readonly ComboBox _cmbBarinmaMahalleFiltre = UiHelpers.CreateComboBox(170);
    private readonly DataGridView _gridBarinmaDoluluk = UiHelpers.CreateGrid();
    private readonly DataGridView _gridBarinmaKayit = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbKayitAfetzede = UiHelpers.CreateComboBox(215);
    private readonly ComboBox _cmbKayitBarinma = UiHelpers.CreateComboBox(225);

    // --- TAB 6: DEPO, UYARI & SEVKIYAT ---
    private readonly DataGridView _gridDepoStok = UiHelpers.CreateGrid();
    private readonly TextBox _txtYeniStokMiktar = UiHelpers.CreateTextBox(100, "Miktar");
    private readonly DataGridView _gridStokUyari = UiHelpers.CreateGrid();
    private readonly DataGridView _gridSevkiyat = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbSevkDepo = UiHelpers.CreateComboBox(175);
    private readonly ComboBox _cmbSevkArac = UiHelpers.CreateComboBox(155);
    private readonly ComboBox _cmbSevkMahalle = UiHelpers.CreateComboBox(150);
    private readonly ComboBox _cmbSevkBarinma = UiHelpers.CreateComboBox(180);
    private readonly ComboBox _cmbSevkMalzeme = UiHelpers.CreateComboBox(165);
    private readonly TextBox _txtSevkMiktar = UiHelpers.CreateTextBox(90, "Miktar");

    private TabPage BuildTabEkipGorev()
    {
        var page = new TabPage("Ekip & Gorev") { BackColor = Color.White, Padding = new Padding(8) };
        var split = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal, SplitterDistance = 350 };

        var gorevBox = UiHelpers.CreateGroupBox("Gorevler");
        var gorevForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 86,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        _cmbGorevOncelik.Items.AddRange(new object[] { "DUSUK", "ORTA", "YUKSEK", "ACIL" });
        _cmbGorevOncelik.SelectedIndex = 2;

        var btnGorevAc = UiHelpers.CreateButton("Gorev Olustur", UiHelpers.AccentGreen);
        var btnGorevTamamla = UiHelpers.CreateButton("Gorevi Tamamla", UiHelpers.AccentAmber);
        var btnGorevSil = UiHelpers.CreateButton("Gorevi Sil", UiHelpers.AccentRed);

        btnGorevAc.Click += (_, _) =>
        {
            var ekipId = UiHelpers.RequireComboId(_cmbGorevEkip, "Ekip");
            var afetId = UiHelpers.RequireComboId(_cmbGorevAfet, "Afet");
            if (ekipId == null || afetId == null) return;
            var talepId = UiHelpers.SelectedComboId(_cmbGorevTalep);
            var aracId = UiHelpers.SelectedComboId(_cmbGorevArac);

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("CALL sp_gorev_olustur(@acik, @onc, @ekip, @afet, @talep, @arac)",
                    UiHelpers.Param("@acik", _txtGorevAciklama.Text.Trim()),
                    UiHelpers.Param("@onc", _cmbGorevOncelik.SelectedItem?.ToString()),
                    UiHelpers.Param("@ekip", ekipId.Value),
                    UiHelpers.Param("@afet", afetId.Value),
                    UiHelpers.Param("@talep", talepId),
                    UiHelpers.Param("@arac", aracId)),
                "Gorev olusturuldu."))
            {
                RefreshAllData();
            }
        };

        btnGorevTamamla.Click += (_, _) =>
        {
            var gId = UiHelpers.SelectedRowId(_gridGorevler, "gorev_id");
            if (gId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE gorev SET durum = 'TAMAMLANDI' WHERE gorev_id = @id",
                    UiHelpers.Param("@id", gId.Value)),
                "Gorev tamamlandi ve atanan araclar tekrar musait duruma gecti."))
            {
                RefreshAllData();
            }
        };

        btnGorevSil.Click += (_, _) =>
        {
            var gId = UiHelpers.SelectedRowId(_gridGorevler, "gorev_id");
            if (gId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM gorev WHERE gorev_id = @id", UiHelpers.Param("@id", gId.Value)),
                "Gorev silindi."))
            {
                RefreshAllData();
            }
        };

        gorevForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Ekip:"), _cmbGorevEkip,
            UiHelpers.CreateFieldLabel("Afet:"), _cmbGorevAfet,
            UiHelpers.CreateFieldLabel("Talep:"), _cmbGorevTalep,
            UiHelpers.CreateFieldLabel("Arac:"), _cmbGorevArac,
            UiHelpers.CreateFieldLabel("Oncelik:"), _cmbGorevOncelik,
            UiHelpers.CreateFieldLabel("Aciklama:"), _txtGorevAciklama,
            btnGorevAc, btnGorevTamamla, btnGorevSil
        });

        gorevBox.Controls.Add(_gridGorevler);
        gorevBox.Controls.Add(gorevForm);
        _gridGorevler.BringToFront();
        split.Panel1.Controls.Add(gorevBox);

        var uyeBox = UiHelpers.CreateGroupBox("Ekip Uyeleri");
        var uyeForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 48,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        var btnUyeEkle = UiHelpers.CreateButton("Ekibe Uye Ekle", UiHelpers.AccentGreen);
        var btnUyeSil = UiHelpers.CreateButton("Uyeyi Cikar", UiHelpers.AccentRed);

        btnUyeEkle.Click += (_, _) =>
        {
            var ekipId = UiHelpers.RequireComboId(_cmbUyeEkip, "Ekip");
            var kisiId = UiHelpers.RequireComboId(_cmbUyeKisi, "Kisi");
            if (ekipId == null || kisiId == null) return;

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO ekip_uye (rol, ekip_id, kisi_id) VALUES (@rol, @ekip, @kisi)",
                    UiHelpers.Param("@rol", string.IsNullOrWhiteSpace(_txtUyeRol.Text) ? "Gorevli" : _txtUyeRol.Text.Trim()),
                    UiHelpers.Param("@ekip", ekipId.Value),
                    UiHelpers.Param("@kisi", kisiId.Value)),
                "Uye ekibe eklendi."))
            {
                RefreshAllData();
            }
        };

        btnUyeSil.Click += (_, _) =>
        {
            var euId = UiHelpers.SelectedRowId(_gridEkipUyeler, "ekip_uye_id");
            if (euId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM ekip_uye WHERE ekip_uye_id = @id", UiHelpers.Param("@id", euId.Value)),
                "Ekip uyesi silindi."))
            {
                RefreshAllData();
            }
        };

        uyeForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Ekip:"), _cmbUyeEkip,
            UiHelpers.CreateFieldLabel("Kisi:"), _cmbUyeKisi,
            UiHelpers.CreateFieldLabel("Rol:"), _txtUyeRol,
            btnUyeEkle, btnUyeSil
        });

        uyeBox.Controls.Add(_gridEkipUyeler);
        uyeBox.Controls.Add(uyeForm);
        _gridEkipUyeler.BringToFront();
        split.Panel2.Controls.Add(uyeBox);

        page.Controls.Add(split);
        return page;
    }

    private void LoadEkipGorevTab()
    {
        UiHelpers.FillCombo(_cmbGorevEkip, "SELECT ekip_id, ekip_adi FROM ekip WHERE aktif_mi = TRUE ORDER BY ekip_adi");
        UiHelpers.FillCombo(_cmbGorevAfet, "SELECT afet_id, baslik FROM afet_olayi ORDER BY afet_id DESC");
        UiHelpers.FillCombo(_cmbGorevTalep, "SELECT talep_id, '#' || talep_id || ' - ' || talep_turu || ' (' || durum || ')' FROM yardim_talebi ORDER BY talep_id DESC", true, "Talepsiz (Serbest)");
        UiHelpers.FillCombo(_cmbGorevArac, "SELECT arac_id, plaka || ' - ' || arac_tipi || ' [' || durum || ']' FROM arac ORDER BY plaka", true, "Aracsiz");

        UiHelpers.FillCombo(_cmbUyeEkip, "SELECT ekip_id, ekip_adi FROM ekip ORDER BY ekip_adi");
        UiHelpers.FillCombo(_cmbUyeKisi, @"
            SELECT k.kisi_id, k.ad || ' ' || k.soyad ||
                CASE
                    WHEN p.kisi_id IS NOT NULL THEN ' [Personel]'
                    WHEN g.kisi_id IS NOT NULL THEN ' [Gonullu]'
                    WHEN a.kisi_id IS NOT NULL THEN ' [Sadece Afetzede]'
                    ELSE ' [Rolsuz]'
                END
            FROM kisi k
            LEFT JOIN personel p ON p.kisi_id = k.kisi_id
            LEFT JOIN gonullu g ON g.kisi_id = k.kisi_id
            LEFT JOIN afetzede a ON a.kisi_id = k.kisi_id
            ORDER BY k.kisi_id");

        _gridGorevler.DataSource = DatabaseHelper.QueryTable(@"
            SELECT gr.gorev_id, gr.gorev_aciklamasi, gr.oncelik, gr.durum,
                   e.ekip_adi, ao.baslik AS afet_olayi, gr.talep_id,
                   STRING_AGG(ar.plaka || ' (' || ar.durum || ')', ', ') AS atanan_araclar,
                   gr.atanma_zamani, gr.tamamlanma_zamani
            FROM gorev gr
            JOIN ekip e ON e.ekip_id = gr.ekip_id
            JOIN afet_olayi ao ON ao.afet_id = gr.afet_id
            LEFT JOIN gorev_arac ga ON ga.gorev_id = gr.gorev_id
            LEFT JOIN arac ar ON ar.arac_id = ga.arac_id
            GROUP BY gr.gorev_id, gr.gorev_aciklamasi, gr.oncelik, gr.durum, e.ekip_adi, ao.baslik, gr.talep_id, gr.atanma_zamani, gr.tamamlanma_zamani
            ORDER BY gr.gorev_id DESC");

        _gridEkipUyeler.DataSource = DatabaseHelper.QueryTable(@"
            SELECT eu.ekip_uye_id, e.ekip_adi, k.ad || ' ' || k.soyad AS uye_adi,
                   eu.rol, eu.katilma_tarihi, eu.ayrilma_tarihi
            FROM ekip_uye eu
            JOIN ekip e ON e.ekip_id = eu.ekip_id
            JOIN kisi k ON k.kisi_id = eu.kisi_id
            ORDER BY eu.ekip_uye_id DESC");
    }

    // --- TAB 5: BARINMA & DOLULUK ---
    private TabPage BuildTabBarinma()
    {
        var page = new TabPage("Barinma & Doluluk") { BackColor = Color.White, Padding = new Padding(8) };
        var split = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal, SplitterDistance = 290 };

        var dolulukBox = UiHelpers.CreateGroupBox("Barinma Alanlari Doluluk Durumu");
        var filterBar = new FlowLayoutPanel
        {
            Dock = DockStyle.Top,
            Height = 44,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };
        var btnFiltre = UiHelpers.CreateButton("Mahalleye Gore Filtrele", UiHelpers.AccentBlue);
        btnFiltre.Click += (_, _) => UiHelpers.SafeRun(LoadBarinmaDolulukGrid);
        filterBar.Controls.AddRange(new Control[] { UiHelpers.CreateFieldLabel("Mahalle:"), _cmbBarinmaMahalleFiltre, btnFiltre });

        dolulukBox.Controls.Add(_gridBarinmaDoluluk);
        dolulukBox.Controls.Add(filterBar);
        _gridBarinmaDoluluk.BringToFront();
        split.Panel1.Controls.Add(dolulukBox);

        var kayitBox = UiHelpers.CreateGroupBox("Barinma Kayitlari");
        var kayitForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 48,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        var btnYerlestir = UiHelpers.CreateButton("Barinmaya Yerlestir", UiHelpers.AccentGreen);
        var btnCikisYap = UiHelpers.CreateButton("Cikis Yap", UiHelpers.AccentAmber);
        var btnKayitSil = UiHelpers.CreateButton("Kaydi Sil", UiHelpers.AccentRed);

        btnYerlestir.Click += (_, _) =>
        {
            var kisiId = UiHelpers.RequireComboId(_cmbKayitAfetzede, "Afetzede");
            var barId = UiHelpers.RequireComboId(_cmbKayitBarinma, "Barinma Alani");
            if (kisiId == null || barId == null) return;

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("INSERT INTO barinma_kaydi (kisi_id, barinma_id) VALUES (@k, @b)",
                    UiHelpers.Param("@k", kisiId.Value),
                    UiHelpers.Param("@b", barId.Value)),
                "Afetzede barinma alanina yerlestirildi."))
            {
                RefreshAllData();
            }
        };

        btnCikisYap.Click += (_, _) =>
        {
            var kId = UiHelpers.SelectedRowId(_gridBarinmaKayit, "kayit_id");
            if (kId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE barinma_kaydi SET cikis_tarihi = CURRENT_TIMESTAMP WHERE kayit_id = @id AND cikis_tarihi IS NULL",
                    UiHelpers.Param("@id", kId.Value)),
                "Barinma cikis tarihi kaydedildi."))
            {
                RefreshAllData();
            }
        };

        btnKayitSil.Click += (_, _) =>
        {
            var kId = UiHelpers.SelectedRowId(_gridBarinmaKayit, "kayit_id");
            if (kId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM barinma_kaydi WHERE kayit_id = @id", UiHelpers.Param("@id", kId.Value)),
                "Barinma kaydi silindi."))
            {
                RefreshAllData();
            }
        };

        kayitForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Afetzede:"), _cmbKayitAfetzede,
            UiHelpers.CreateFieldLabel("Barinma Alani:"), _cmbKayitBarinma,
            btnYerlestir, btnCikisYap, btnKayitSil
        });

        kayitBox.Controls.Add(_gridBarinmaKayit);
        kayitBox.Controls.Add(kayitForm);
        _gridBarinmaKayit.BringToFront();
        split.Panel2.Controls.Add(kayitBox);

        page.Controls.Add(split);
        return page;
    }

    private void LoadBarinmaTab()
    {
        UiHelpers.FillCombo(_cmbBarinmaMahalleFiltre, "SELECT mahalle_id, mahalle_adi FROM mahalle ORDER BY mahalle_adi", true, "Tum Mahalleler");
        UiHelpers.FillCombo(_cmbKayitAfetzede, "SELECT a.kisi_id, k.ad || ' ' || k.soyad || ' (' || k.tc_no || ')' FROM afetzede a JOIN kisi k ON k.kisi_id = a.kisi_id ORDER BY k.ad");
        UiHelpers.FillCombo(_cmbKayitBarinma, "SELECT barinma_id, alan_adi || ' (Kap: ' || kapasite || ')' FROM barinma_alani ORDER BY alan_adi");

        LoadBarinmaDolulukGrid();
        _gridBarinmaKayit.DataSource = DatabaseHelper.QueryTable(@"
            SELECT bk.kayit_id, k.ad || ' ' || k.soyad AS afetzede, ba.alan_adi,
                   bk.giris_tarihi, bk.cikis_tarihi,
                   CASE WHEN bk.cikis_tarihi IS NULL THEN 'AKTIF KALIYOR' ELSE 'CIKIS YAPTI' END AS durum
            FROM barinma_kaydi bk
            JOIN kisi k ON k.kisi_id = bk.kisi_id
            JOIN barinma_alani ba ON ba.barinma_id = bk.barinma_id
            ORDER BY bk.kayit_id DESC");
    }

    private void LoadBarinmaDolulukGrid()
    {
        var mahId = UiHelpers.SelectedComboId(_cmbBarinmaMahalleFiltre);
        _gridBarinmaDoluluk.DataSource = DatabaseHelper.QueryTable(
            "SELECT * FROM fn_barinma_doluluk_listele(@m)",
            UiHelpers.Param("@m", mahId));
    }

    // --- TAB 6: DEPO, UYARI & SEVKIYAT ---
    private TabPage BuildTabDepoSevkiyat()
    {
        var page = new TabPage("Depo, Stok & Sevkiyat") { BackColor = Color.White, Padding = new Padding(8) };
        var mainSplit = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal, SplitterDistance = 320 };

        var topSplit = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Vertical, SplitterDistance = 760 };

        var stokBox = UiHelpers.CreateGroupBox("Depo Stoklari");
        var stokForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 46,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };
        var btnStokGuncelle = UiHelpers.CreateButton("Stok Miktarini Guncelle", UiHelpers.AccentAmber);
        btnStokGuncelle.Click += (_, _) =>
        {
            var stokId = UiHelpers.SelectedRowId(_gridDepoStok, "depo_stok_id");
            if (stokId == null || !int.TryParse(_txtYeniStokMiktar.Text.Trim(), out var miktar))
            {
                MessageBox.Show("Tablodan stok secip gecerli miktar giriniz.", "Uyari", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE depo_stok SET miktar = @m WHERE depo_stok_id = @id",
                    UiHelpers.Param("@m", miktar),
                    UiHelpers.Param("@id", stokId.Value)),
                "Stok miktari guncellendi."))
            {
                RefreshAllData();
            }
        };
        _gridDepoStok.SelectionChanged += (_, _) =>
        {
            if (_gridDepoStok.CurrentRow != null && _gridDepoStok.Columns.Contains("miktar"))
                _txtYeniStokMiktar.Text = _gridDepoStok.CurrentRow.Cells["miktar"].Value?.ToString() ?? "";
        };

        stokForm.Controls.AddRange(new Control[] { UiHelpers.CreateFieldLabel("Yeni Miktar:"), _txtYeniStokMiktar, btnStokGuncelle });
        stokBox.Controls.Add(_gridDepoStok);
        stokBox.Controls.Add(stokForm);
        _gridDepoStok.BringToFront();
        topSplit.Panel1.Controls.Add(stokBox);

        var uyariBox = UiHelpers.CreateGroupBox("Kritik Stok Uyarilari");
        var uyariForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 46,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };
        var btnUyariCoz = UiHelpers.CreateButton("Secili Uyariyi Cozuldu Yap", UiHelpers.AccentGreen);
        btnUyariCoz.Click += (_, _) =>
        {
            var uId = UiHelpers.SelectedRowId(_gridStokUyari, "uyari_id");
            if (uId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE stok_uyari SET durum = 'COZULDU' WHERE uyari_id = @id",
                    UiHelpers.Param("@id", uId.Value)),
                "Uyari COZULDU olarak isaretlendi."))
            {
                RefreshAllData();
            }
        };
        uyariForm.Controls.Add(btnUyariCoz);
        uyariBox.Controls.Add(_gridStokUyari);
        uyariBox.Controls.Add(uyariForm);
        _gridStokUyari.BringToFront();
        topSplit.Panel2.Controls.Add(uyariBox);

        mainSplit.Panel1.Controls.Add(topSplit);

        var sevkBox = UiHelpers.CreateGroupBox("Sevkiyatlar");
        var sevkForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 86,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        var btnSevkBaslat = UiHelpers.CreateButton("Sevkiyat ve Kalem Ekle", UiHelpers.AccentGreen);
        var btnSevkTeslim = UiHelpers.CreateButton("Teslim Edildi", UiHelpers.AccentBlue);
        var btnSevkSil = UiHelpers.CreateButton("Sevkiyat Sil", UiHelpers.AccentRed);

        btnSevkBaslat.Click += (_, _) =>
        {
            var depoId = UiHelpers.RequireComboId(_cmbSevkDepo, "Depo");
            var aracId = UiHelpers.RequireComboId(_cmbSevkArac, "Arac");
            var mahId = UiHelpers.RequireComboId(_cmbSevkMahalle, "Hedef Mahalle");
            var malzId = UiHelpers.RequireComboId(_cmbSevkMalzeme, "Malzeme");
            if (depoId == null || aracId == null || mahId == null || malzId == null) return;

            if (!int.TryParse(_txtSevkMiktar.Text.Trim(), out var miktar) || miktar <= 0)
            {
                MessageBox.Show("Gecerli pozitif sevkiyat miktari giriniz.", "Uyari", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            var barinmaId = UiHelpers.SelectedComboId(_cmbSevkBarinma);

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("CALL sp_sevkiyat_baslat_ve_kalem_ekle(@depo, @arac, @mah, @bar, @malz, @mik)",
                    UiHelpers.Param("@depo", depoId.Value),
                    UiHelpers.Param("@arac", aracId.Value),
                    UiHelpers.Param("@mah", mahId.Value),
                    UiHelpers.Param("@bar", barinmaId),
                    UiHelpers.Param("@malz", malzId.Value),
                    UiHelpers.Param("@mik", miktar)),
                "Sevkiyat olusturuldu ve stok guncellendi."))
            {
                RefreshAllData();
            }
        };

        btnSevkTeslim.Click += (_, _) =>
        {
            var sId = UiHelpers.SelectedRowId(_gridSevkiyat, "sevkiyat_id");
            if (sId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE sevkiyat SET durum = 'TESLIM_EDILDI', varis_zamani = CURRENT_TIMESTAMP WHERE sevkiyat_id = @id",
                    UiHelpers.Param("@id", sId.Value)),
                "Sevkiyat teslim edildi olarak guncellendi."))
            {
                RefreshAllData();
            }
        };

        btnSevkSil.Click += (_, _) =>
        {
            var sId = UiHelpers.SelectedRowId(_gridSevkiyat, "sevkiyat_id");
            if (sId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM sevkiyat WHERE sevkiyat_id = @id", UiHelpers.Param("@id", sId.Value)),
                "Sevkiyat kaydi silindi."))
            {
                RefreshAllData();
            }
        };

        sevkForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Depo:"), _cmbSevkDepo,
            UiHelpers.CreateFieldLabel("Arac:"), _cmbSevkArac,
            UiHelpers.CreateFieldLabel("Hedef Mahalle:"), _cmbSevkMahalle,
            UiHelpers.CreateFieldLabel("Hedef Barinma:"), _cmbSevkBarinma,
            UiHelpers.CreateFieldLabel("Malzeme:"), _cmbSevkMalzeme,
            UiHelpers.CreateFieldLabel("Miktar:"), _txtSevkMiktar,
            btnSevkBaslat, btnSevkTeslim, btnSevkSil
        });

        sevkBox.Controls.Add(_gridSevkiyat);
        sevkBox.Controls.Add(sevkForm);
        _gridSevkiyat.BringToFront();
        mainSplit.Panel2.Controls.Add(sevkBox);

        page.Controls.Add(mainSplit);
        return page;
    }

    private void LoadDepoSevkiyatTab()
    {
        UiHelpers.FillCombo(_cmbSevkDepo, "SELECT depo_id, depo_adi FROM depo ORDER BY depo_adi");
        UiHelpers.FillCombo(_cmbSevkArac, "SELECT arac_id, plaka || ' [' || durum || ']' FROM arac ORDER BY plaka");
        UiHelpers.FillCombo(_cmbSevkMahalle, "SELECT mahalle_id, mahalle_adi FROM mahalle ORDER BY mahalle_adi");
        UiHelpers.FillCombo(_cmbSevkBarinma, "SELECT barinma_id, alan_adi FROM barinma_alani ORDER BY alan_adi", true, "Yok (Sadece Mahalle)");
        UiHelpers.FillCombo(_cmbSevkMalzeme, "SELECT malzeme_id, malzeme_adi || ' (' || birim || ')' FROM malzeme ORDER BY malzeme_adi");

        _gridDepoStok.DataSource = DatabaseHelper.QueryTable(@"
            SELECT ds.depo_stok_id, d.depo_adi, mz.malzeme_adi, ds.miktar, mz.birim, mz.kritik_stok_siniri,
                   CASE WHEN ds.miktar < mz.kritik_stok_siniri THEN 'KRITIK ALTI' ELSE 'NORMAL' END AS stok_durumu
            FROM depo_stok ds
            JOIN depo d ON d.depo_id = ds.depo_id
            JOIN malzeme mz ON mz.malzeme_id = ds.malzeme_id
            ORDER BY ds.depo_stok_id");

        _gridStokUyari.DataSource = DatabaseHelper.QueryTable(@"
            SELECT su.uyari_id, d.depo_adi, mz.malzeme_adi, su.mevcut_miktar, su.kritik_sinir, su.durum, su.uyari_zamani
            FROM stok_uyari su
            JOIN depo_stok ds ON ds.depo_stok_id = su.depo_stok_id
            JOIN depo d ON d.depo_id = ds.depo_id
            JOIN malzeme mz ON mz.malzeme_id = ds.malzeme_id
            ORDER BY su.uyari_id DESC");

        _gridSevkiyat.DataSource = DatabaseHelper.QueryTable(@"
            SELECT s.sevkiyat_id, d.depo_adi AS cikis_deposu, a.plaka AS arac,
                   m.mahalle_adi AS hedef_mahalle, COALESCE(ba.alan_adi, '-') AS hedef_barinma,
                   STRING_AGG(mz.malzeme_adi || ' x' || sk.miktar, ', ') AS kalemler,
                   s.durum, s.cikis_zamani, s.varis_zamani
            FROM sevkiyat s
            JOIN depo d ON d.depo_id = s.depo_id
            JOIN arac a ON a.arac_id = s.arac_id
            JOIN mahalle m ON m.mahalle_id = s.hedef_mahalle_id
            LEFT JOIN barinma_alani ba ON ba.barinma_id = s.hedef_barinma_id
            LEFT JOIN sevkiyat_kalem sk ON sk.sevkiyat_id = s.sevkiyat_id
            LEFT JOIN malzeme mz ON mz.malzeme_id = sk.malzeme_id
            GROUP BY s.sevkiyat_id, d.depo_adi, a.plaka, m.mahalle_adi, ba.alan_adi, s.durum, s.cikis_zamani, s.varis_zamani
            ORDER BY s.sevkiyat_id DESC");
    }
}
