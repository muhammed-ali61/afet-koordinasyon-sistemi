namespace AfetKoordinasyonApp;

public partial class MainForm
{
    // --- TAB 2: KISILER & KALITIM ---
    private readonly TextBox _txtKisiAra = UiHelpers.CreateTextBox(200, "Ad, soyad veya TC...");
    private readonly ComboBox _cmbKisiRolFiltre = UiHelpers.CreateComboBox(130);
    private readonly DataGridView _gridKisiler = UiHelpers.CreateGrid();

    private readonly TextBox _txtTc = UiHelpers.CreateTextBox(120, "11 haneli TC");
    private readonly TextBox _txtAd = UiHelpers.CreateTextBox(120, "Ad");
    private readonly TextBox _txtSoyad = UiHelpers.CreateTextBox(120, "Soyad");
    private readonly TextBox _txtTel = UiHelpers.CreateTextBox(120, "05xx...");
    private readonly ComboBox _cmbKan = UiHelpers.CreateComboBox(90);
    private readonly ComboBox _cmbKisiMahalle = UiHelpers.CreateComboBox(160);

    private readonly CheckBox _chkPersonel = new() { Text = "Personel", AutoSize = true, Margin = new Padding(4, 7, 6, 4), Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
    private readonly TextBox _txtSicil = UiHelpers.CreateTextBox(110, "Sicil No");
    private readonly TextBox _txtUnvan = UiHelpers.CreateTextBox(120, "Unvan");
    private readonly TextBox _txtUzmanlik = UiHelpers.CreateTextBox(130, "Uzmanlik");

    private readonly CheckBox _chkGonullu = new() { Text = "Gonullu", AutoSize = true, Margin = new Padding(4, 7, 6, 4), Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
    private readonly TextBox _txtEgitim = UiHelpers.CreateTextBox(150, "Egitim durumu");
    private readonly ComboBox _cmbMusaitlik = UiHelpers.CreateComboBox(110);

    private readonly CheckBox _chkAfetzede = new() { Text = "Afetzede", AutoSize = true, Margin = new Padding(4, 7, 6, 4), Font = new Font("Segoe UI", 9.5f, FontStyle.Bold) };
    private readonly TextBox _txtHasar = UiHelpers.CreateTextBox(120, "Hasar durumu");
    private readonly TextBox _txtOzelIhtiyac = UiHelpers.CreateTextBox(150, "Ozel ihtiyac");
    private readonly ComboBox _cmbAfetzedeAfet = UiHelpers.CreateComboBox(180);

    // --- TAB 3: TALEPLER & DURUM RAPORLARI ---
    private readonly DataGridView _gridTalepler = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbTalepAfetzede = UiHelpers.CreateComboBox(180);
    private readonly ComboBox _cmbTalepMahalle = UiHelpers.CreateComboBox(150);
    private readonly TextBox _txtTalepTuru = UiHelpers.CreateTextBox(140, "Gida, Barinma...");
    private readonly ComboBox _cmbTalepAciliyet = UiHelpers.CreateComboBox(100);
    private readonly ComboBox _cmbTalepDurum = UiHelpers.CreateComboBox(120);
    private readonly TextBox _txtTalepAciklama = UiHelpers.CreateTextBox(220, "Talep aciklamasi");

    private readonly DataGridView _gridRaporlar = UiHelpers.CreateGrid();
    private readonly ComboBox _cmbRaporPersonel = UiHelpers.CreateComboBox(180);
    private readonly ComboBox _cmbRaporAfet = UiHelpers.CreateComboBox(180);
    private readonly ComboBox _cmbRaporMahalle = UiHelpers.CreateComboBox(150);
    private readonly ComboBox _cmbRaporHasar = UiHelpers.CreateComboBox(100);
    private readonly TextBox _txtRaporOzet = UiHelpers.CreateTextBox(260, "Saha durum ozeti");

    private TabPage BuildTabKisiler()
    {
        var page = new TabPage("Kisiler & Kalitim") { BackColor = Color.White, Padding = new Padding(10) };

        var searchBar = new FlowLayoutPanel { Dock = DockStyle.Top, Height = 46, BackColor = UiHelpers.SoftBg, Padding = new Padding(6) };
        _cmbKisiRolFiltre.Items.AddRange(new object[] { "Tumu", "Personel", "Gonullu", "Afetzede", "Rolsuz" });
        _cmbKisiRolFiltre.SelectedIndex = 0;
        var btnAra = UiHelpers.CreateButton("Ara / Filtrele", UiHelpers.AccentBlue);
        btnAra.Click += (_, _) => UiHelpers.SafeRun(LoadKisilerGrid);
        _cmbKisiRolFiltre.SelectedIndexChanged += (_, _) => UiHelpers.SafeRun(LoadKisilerGrid);

        searchBar.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Kisi Ara:"), _txtKisiAra,
            UiHelpers.CreateFieldLabel("Rol:"), _cmbKisiRolFiltre,
            btnAra
        });

        var formBox = UiHelpers.CreateGroupBox("Kisi Bilgileri ve Rolleri", DockStyle.Bottom, 215);
        var rowsPanel = new FlowLayoutPanel
        {
            Dock = DockStyle.Fill,
            FlowDirection = FlowDirection.TopDown,
            WrapContents = false,
            AutoScroll = true,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        _cmbKan.Items.AddRange(new object[] { "A Rh+", "A Rh-", "B Rh+", "B Rh-", "AB Rh+", "AB Rh-", "0 Rh+", "0 Rh-" });
        _cmbKan.SelectedIndex = 0;
        _cmbMusaitlik.Items.AddRange(new object[] { "MUSAIT", "GOREVDE", "IZINLI" });
        _cmbMusaitlik.SelectedIndex = 0;

        var row1 = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        row1.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("TC:"), _txtTc,
            UiHelpers.CreateFieldLabel("Ad:"), _txtAd,
            UiHelpers.CreateFieldLabel("Soyad:"), _txtSoyad,
            UiHelpers.CreateFieldLabel("Telefon:"), _txtTel,
            UiHelpers.CreateFieldLabel("Kan Grubu:"), _cmbKan,
            UiHelpers.CreateFieldLabel("Mahalle:"), _cmbKisiMahalle
        });

        var row2 = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        row2.Controls.AddRange(new Control[]
        {
            _chkPersonel,
            UiHelpers.CreateFieldLabel("Sicil No:"), _txtSicil,
            UiHelpers.CreateFieldLabel("Unvan:"), _txtUnvan,
            UiHelpers.CreateFieldLabel("Uzmanlik:"), _txtUzmanlik,
            _chkGonullu,
            UiHelpers.CreateFieldLabel("Egitim:"), _txtEgitim,
            UiHelpers.CreateFieldLabel("Musaitlik:"), _cmbMusaitlik
        });

        var row3 = new FlowLayoutPanel { AutoSize = true, WrapContents = false };
        var btnEkle = UiHelpers.CreateButton("Kisi Ekle", UiHelpers.AccentGreen);
        var btnGuncelle = UiHelpers.CreateButton("Secileni Guncelle", UiHelpers.AccentAmber);
        var btnSil = UiHelpers.CreateButton("Secileni Sil", UiHelpers.AccentRed);
        var btnTemizle = UiHelpers.CreateButton("Temizle", Color.FromArgb(100, 116, 139));

        btnEkle.Click += (_, _) => InsertKisi();
        btnGuncelle.Click += (_, _) => UpdateKisi();
        btnSil.Click += (_, _) => DeleteKisi();
        btnTemizle.Click += (_, _) => ClearKisiForm();

        row3.Controls.AddRange(new Control[]
        {
            _chkAfetzede,
            UiHelpers.CreateFieldLabel("Hasar:"), _txtHasar,
            UiHelpers.CreateFieldLabel("Ozel Ihtiyac:"), _txtOzelIhtiyac,
            UiHelpers.CreateFieldLabel("Afet:"), _cmbAfetzedeAfet,
            btnEkle, btnGuncelle, btnSil, btnTemizle
        });

        rowsPanel.Controls.AddRange(new Control[] { row1, row2, row3 });
        formBox.Controls.Add(rowsPanel);

        _gridKisiler.SelectionChanged += (_, _) => FillKisiFormFromGrid();

        page.Controls.Add(_gridKisiler);
        page.Controls.Add(formBox);
        page.Controls.Add(searchBar);
        _gridKisiler.BringToFront();
        return page;
    }

    private void LoadKisilerTab()
    {
        UiHelpers.FillCombo(_cmbKisiMahalle, "SELECT mahalle_id, mahalle_adi FROM mahalle ORDER BY mahalle_adi");
        UiHelpers.FillCombo(_cmbAfetzedeAfet, "SELECT afet_id, baslik FROM afet_olayi ORDER BY afet_id DESC");
        LoadKisilerGrid();
    }

    private void LoadKisilerGrid()
    {
        var rol = _cmbKisiRolFiltre.SelectedItem?.ToString() ?? "Tumu";
        var q = $"%{_txtKisiAra.Text.Trim()}%";
        var sql = @"
            SELECT k.kisi_id, k.tc_no, k.ad, k.soyad, k.telefon, k.kan_grubu,
                   m.mahalle_id, m.mahalle_adi,
                   p.sicil_no, p.unvan, p.uzmanlik_alani,
                   g.egitim_durumu, g.musaitlik_durumu,
                   a.hasar_durumu, a.ozel_ihtiyac, a.afet_id,
                   COALESCE(NULLIF(TRIM(BOTH ', ' FROM
                       CASE WHEN p.kisi_id IS NOT NULL THEN 'Personel, ' ELSE '' END ||
                       CASE WHEN g.kisi_id IS NOT NULL THEN 'Gonullu, ' ELSE '' END ||
                       CASE WHEN a.kisi_id IS NOT NULL THEN 'Afetzede' ELSE '' END
                   ), ''), 'Rolsuz') AS roller
            FROM kisi k
            JOIN mahalle m ON m.mahalle_id = k.mahalle_id
            LEFT JOIN personel p ON p.kisi_id = k.kisi_id
            LEFT JOIN gonullu g ON g.kisi_id = k.kisi_id
            LEFT JOIN afetzede a ON a.kisi_id = k.kisi_id
            WHERE (k.ad ILIKE @q OR k.soyad ILIKE @q OR k.tc_no ILIKE @q OR m.mahalle_adi ILIKE @q)
              AND (
                    @rol = 'Tumu'
                 OR (@rol = 'Personel' AND p.kisi_id IS NOT NULL)
                 OR (@rol = 'Gonullu' AND g.kisi_id IS NOT NULL)
                 OR (@rol = 'Afetzede' AND a.kisi_id IS NOT NULL)
                 OR (@rol = 'Rolsuz' AND p.kisi_id IS NULL AND g.kisi_id IS NULL AND a.kisi_id IS NULL)
              )
            ORDER BY k.kisi_id DESC";
        _gridKisiler.DataSource = DatabaseHelper.QueryTable(sql, UiHelpers.Param("@q", q), UiHelpers.Param("@rol", rol));
        if (_gridKisiler.Columns["mahalle_id"] is { } mahCol) mahCol.Visible = false;
        if (_gridKisiler.Columns["afet_id"] is { } afetCol) afetCol.Visible = false;
    }

    private void FillKisiFormFromGrid()
    {
        if (_gridKisiler.CurrentRow == null) return;
        var r = _gridKisiler.CurrentRow;
        _txtTc.Text = r.Cells["tc_no"].Value?.ToString() ?? "";
        _txtAd.Text = r.Cells["ad"].Value?.ToString() ?? "";
        _txtSoyad.Text = r.Cells["soyad"].Value?.ToString() ?? "";
        _txtTel.Text = r.Cells["telefon"].Value?.ToString() ?? "";
        _cmbKan.SelectedItem = r.Cells["kan_grubu"].Value?.ToString();

        var mahId = Convert.ToInt32(r.Cells["mahalle_id"].Value);
        SelectComboById(_cmbKisiMahalle, mahId);

        _chkPersonel.Checked = r.Cells["sicil_no"].Value != DBNull.Value;
        _txtSicil.Text = r.Cells["sicil_no"].Value?.ToString() ?? "";
        _txtUnvan.Text = r.Cells["unvan"].Value?.ToString() ?? "";
        _txtUzmanlik.Text = r.Cells["uzmanlik_alani"].Value?.ToString() ?? "";

        _chkGonullu.Checked = r.Cells["egitim_durumu"].Value != DBNull.Value;
        _txtEgitim.Text = r.Cells["egitim_durumu"].Value?.ToString() ?? "";
        if (r.Cells["musaitlik_durumu"].Value != DBNull.Value)
            _cmbMusaitlik.SelectedItem = r.Cells["musaitlik_durumu"].Value?.ToString();

        _chkAfetzede.Checked = r.Cells["hasar_durumu"].Value != DBNull.Value;
        _txtHasar.Text = r.Cells["hasar_durumu"].Value?.ToString() ?? "";
        _txtOzelIhtiyac.Text = r.Cells["ozel_ihtiyac"].Value?.ToString() ?? "";
        if (r.Cells["afet_id"].Value != DBNull.Value)
            SelectComboById(_cmbAfetzedeAfet, Convert.ToInt32(r.Cells["afet_id"].Value));
    }

    private void ClearKisiForm()
    {
        _txtTc.Clear(); _txtAd.Clear(); _txtSoyad.Clear(); _txtTel.Clear();
        _chkPersonel.Checked = false; _txtSicil.Clear(); _txtUnvan.Clear(); _txtUzmanlik.Clear();
        _chkGonullu.Checked = false; _txtEgitim.Clear();
        _chkAfetzede.Checked = false; _txtHasar.Clear(); _txtOzelIhtiyac.Clear();
    }

    private void InsertKisi()
    {
        var mahId = UiHelpers.RequireComboId(_cmbKisiMahalle, "Mahalle");
        if (mahId == null) return;

        if (UiHelpers.SafeRun(() =>
        {
            DatabaseHelper.ExecuteTransaction((conn, tx) =>
            {
                using var cmd = new Npgsql.NpgsqlCommand(@"
                    INSERT INTO kisi (tc_no, ad, soyad, telefon, kan_grubu, mahalle_id)
                    VALUES (@tc, @ad, @soyad, @tel, @kan, @mah) RETURNING kisi_id", conn, tx);
                cmd.Parameters.AddWithValue("@tc", _txtTc.Text.Trim());
                cmd.Parameters.AddWithValue("@ad", _txtAd.Text.Trim());
                cmd.Parameters.AddWithValue("@soyad", _txtSoyad.Text.Trim());
                cmd.Parameters.AddWithValue("@tel", _txtTel.Text.Trim());
                cmd.Parameters.AddWithValue("@kan", _cmbKan.SelectedItem?.ToString() ?? "0 Rh+");
                cmd.Parameters.AddWithValue("@mah", mahId.Value);
                var kisiId = Convert.ToInt32(cmd.ExecuteScalar());

                UpsertSubtypeRoles(conn, tx, kisiId);
            });
        }, "Kisi ve secilen roller basariyla eklendi."))
        {
            RefreshAllData();
        }
    }

    private void UpdateKisi()
    {
        var kisiId = UiHelpers.SelectedRowId(_gridKisiler, "kisi_id");
        var mahId = UiHelpers.RequireComboId(_cmbKisiMahalle, "Mahalle");
        if (kisiId == null || mahId == null) return;

        if (UiHelpers.SafeRun(() =>
        {
            DatabaseHelper.ExecuteTransaction((conn, tx) =>
            {
                using var cmd = new Npgsql.NpgsqlCommand(@"
                    UPDATE kisi SET tc_no=@tc, ad=@ad, soyad=@soyad, telefon=@tel, kan_grubu=@kan, mahalle_id=@mah
                    WHERE kisi_id=@id", conn, tx);
                cmd.Parameters.AddWithValue("@tc", _txtTc.Text.Trim());
                cmd.Parameters.AddWithValue("@ad", _txtAd.Text.Trim());
                cmd.Parameters.AddWithValue("@soyad", _txtSoyad.Text.Trim());
                cmd.Parameters.AddWithValue("@tel", _txtTel.Text.Trim());
                cmd.Parameters.AddWithValue("@kan", _cmbKan.SelectedItem?.ToString() ?? "0 Rh+");
                cmd.Parameters.AddWithValue("@mah", mahId.Value);
                cmd.Parameters.AddWithValue("@id", kisiId.Value);
                cmd.ExecuteNonQuery();

                UpsertSubtypeRoles(conn, tx, kisiId.Value);
            });
        }, "Kisi bilgileri ve rolleri guncellendi."))
        {
            RefreshAllData();
        }
    }

    private void UpsertSubtypeRoles(Npgsql.NpgsqlConnection conn, Npgsql.NpgsqlTransaction tx, int kisiId)
    {
        if (_chkPersonel.Checked)
        {
            using var pCmd = new Npgsql.NpgsqlCommand(@"
                INSERT INTO personel (kisi_id, sicil_no, unvan, uzmanlik_alani)
                VALUES (@id, @sicil, @unvan, @uzm)
                ON CONFLICT (kisi_id) DO UPDATE SET sicil_no=@sicil, unvan=@unvan, uzmanlik_alani=@uzm", conn, tx);
            pCmd.Parameters.AddWithValue("@id", kisiId);
            pCmd.Parameters.AddWithValue("@sicil", _txtSicil.Text.Trim());
            pCmd.Parameters.AddWithValue("@unvan", _txtUnvan.Text.Trim());
            pCmd.Parameters.AddWithValue("@uzm", _txtUzmanlik.Text.Trim());
            pCmd.ExecuteNonQuery();
        }
        else
        {
            using var dCmd = new Npgsql.NpgsqlCommand("DELETE FROM personel WHERE kisi_id=@id", conn, tx);
            dCmd.Parameters.AddWithValue("@id", kisiId);
            dCmd.ExecuteNonQuery();
        }

        if (_chkGonullu.Checked)
        {
            using var gCmd = new Npgsql.NpgsqlCommand(@"
                INSERT INTO gonullu (kisi_id, egitim_durumu, musaitlik_durumu)
                VALUES (@id, @eg, @mus)
                ON CONFLICT (kisi_id) DO UPDATE SET egitim_durumu=@eg, musaitlik_durumu=@mus", conn, tx);
            gCmd.Parameters.AddWithValue("@id", kisiId);
            gCmd.Parameters.AddWithValue("@eg", _txtEgitim.Text.Trim());
            gCmd.Parameters.AddWithValue("@mus", _cmbMusaitlik.SelectedItem?.ToString() ?? "MUSAIT");
            gCmd.ExecuteNonQuery();
        }
        else
        {
            using var dCmd = new Npgsql.NpgsqlCommand("DELETE FROM gonullu WHERE kisi_id=@id", conn, tx);
            dCmd.Parameters.AddWithValue("@id", kisiId);
            dCmd.ExecuteNonQuery();
        }

        if (_chkAfetzede.Checked)
        {
            var afetId = UiHelpers.RequireComboId(_cmbAfetzedeAfet, "Afet") ?? throw new Exception("Afet olayini seciniz.");
            using var aCmd = new Npgsql.NpgsqlCommand(@"
                INSERT INTO afetzede (kisi_id, hasar_durumu, ozel_ihtiyac, afet_id)
                VALUES (@id, @hasar, @ihtiyac, @afet)
                ON CONFLICT (kisi_id) DO UPDATE SET hasar_durumu=@hasar, ozel_ihtiyac=@ihtiyac, afet_id=@afet", conn, tx);
            aCmd.Parameters.AddWithValue("@id", kisiId);
            aCmd.Parameters.AddWithValue("@hasar", _txtHasar.Text.Trim());
            aCmd.Parameters.AddWithValue("@ihtiyac", _txtOzelIhtiyac.Text.Trim());
            aCmd.Parameters.AddWithValue("@afet", afetId);
            aCmd.ExecuteNonQuery();
        }
        else
        {
            using var dCmd = new Npgsql.NpgsqlCommand("DELETE FROM afetzede WHERE kisi_id=@id", conn, tx);
            dCmd.Parameters.AddWithValue("@id", kisiId);
            dCmd.ExecuteNonQuery();
        }
    }

    private void DeleteKisi()
    {
        var kisiId = UiHelpers.SelectedRowId(_gridKisiler, "kisi_id");
        if (kisiId == null) return;
        if (MessageBox.Show("Secili kisi silinsin mi?", "Silme Onayi", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes)
            return;

        if (UiHelpers.SafeRun(() =>
            DatabaseHelper.ExecuteNonQuery("DELETE FROM kisi WHERE kisi_id = @id", UiHelpers.Param("@id", kisiId.Value)),
            "Kisi silindi."))
        {
            RefreshAllData();
        }
    }

    // --- TAB 3: YARDIM TALEPLERI & DURUM RAPORLARI ---
    private TabPage BuildTabTalepRapor()
    {
        var page = new TabPage("Talepler & Durum Raporlari") { BackColor = Color.White, Padding = new Padding(8) };
        var split = new SplitContainer { Dock = DockStyle.Fill, Orientation = Orientation.Horizontal, SplitterDistance = 320 };

        var talepBox = UiHelpers.CreateGroupBox("Yardim Talepleri");
        var talepForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 86,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        _cmbTalepAciliyet.Items.AddRange(new object[] { "DUSUK", "ORTA", "YUKSEK", "ACIL" });
        _cmbTalepAciliyet.SelectedIndex = 2;
        _cmbTalepDurum.Items.AddRange(new object[] { "BEKLIYOR", "ISLEMDE", "TAMAMLANDI", "IPTAL" });
        _cmbTalepDurum.SelectedIndex = 0;

        var btnTalepEkle = UiHelpers.CreateButton("Talep Ekle", UiHelpers.AccentGreen);
        var btnTalepGuncelle = UiHelpers.CreateButton("Durumu Guncelle", UiHelpers.AccentAmber);
        var btnTalepSil = UiHelpers.CreateButton("Talep Sil", UiHelpers.AccentRed);

        btnTalepEkle.Click += (_, _) =>
        {
            var kisiId = UiHelpers.RequireComboId(_cmbTalepAfetzede, "Afetzede");
            var mahId = UiHelpers.RequireComboId(_cmbTalepMahalle, "Mahalle");
            if (kisiId == null || mahId == null) return;

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery(@"
                    INSERT INTO yardim_talebi (talep_turu, aciliyet, durum, aciklama, kisi_id, mahalle_id)
                    VALUES (@tur, @acil, 'BEKLIYOR', @acik, @kisi, @mah)",
                    UiHelpers.Param("@tur", _txtTalepTuru.Text.Trim()),
                    UiHelpers.Param("@acil", _cmbTalepAciliyet.SelectedItem?.ToString()),
                    UiHelpers.Param("@acik", _txtTalepAciklama.Text.Trim()),
                    UiHelpers.Param("@kisi", kisiId.Value),
                    UiHelpers.Param("@mah", mahId.Value)),
                "Yardim talebi eklendi."))
            {
                RefreshAllData();
            }
        };

        btnTalepGuncelle.Click += (_, _) =>
        {
            var talepId = UiHelpers.SelectedRowId(_gridTalepler, "talep_id");
            if (talepId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("UPDATE yardim_talebi SET durum=@d WHERE talep_id=@id",
                    UiHelpers.Param("@d", _cmbTalepDurum.SelectedItem?.ToString()),
                    UiHelpers.Param("@id", talepId.Value)),
                "Talep durumu guncellendi."))
            {
                RefreshAllData();
            }
        };

        btnTalepSil.Click += (_, _) =>
        {
            var talepId = UiHelpers.SelectedRowId(_gridTalepler, "talep_id");
            if (talepId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM yardim_talebi WHERE talep_id=@id", UiHelpers.Param("@id", talepId.Value)),
                "Yardim talebi silindi."))
            {
                RefreshAllData();
            }
        };

        talepForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Afetzede:"), _cmbTalepAfetzede,
            UiHelpers.CreateFieldLabel("Mahalle:"), _cmbTalepMahalle,
            UiHelpers.CreateFieldLabel("Talep Turu:"), _txtTalepTuru,
            UiHelpers.CreateFieldLabel("Aciliyet:"), _cmbTalepAciliyet,
            UiHelpers.CreateFieldLabel("Aciklama:"), _txtTalepAciklama,
            btnTalepEkle,
            UiHelpers.CreateFieldLabel("Yeni Durum:"), _cmbTalepDurum,
            btnTalepGuncelle, btnTalepSil
        });

        talepBox.Controls.Add(_gridTalepler);
        talepBox.Controls.Add(talepForm);
        _gridTalepler.BringToFront();
        split.Panel1.Controls.Add(talepBox);

        var raporBox = UiHelpers.CreateGroupBox("Durum Raporlari");
        var raporForm = new FlowLayoutPanel
        {
            Dock = DockStyle.Bottom,
            Height = 82,
            Padding = new Padding(4),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };

        _cmbRaporHasar.Items.AddRange(new object[] { "AZ", "ORTA", "AGIR", "YIKIK" });
        _cmbRaporHasar.SelectedIndex = 1;

        var btnRaporEkle = UiHelpers.CreateButton("Rapor Ekle", UiHelpers.AccentGreen);
        var btnRaporSil = UiHelpers.CreateButton("Rapor Sil", UiHelpers.AccentRed);

        btnRaporEkle.Click += (_, _) =>
        {
            var pId = UiHelpers.RequireComboId(_cmbRaporPersonel, "Personel");
            var aId = UiHelpers.RequireComboId(_cmbRaporAfet, "Afet");
            var mId = UiHelpers.RequireComboId(_cmbRaporMahalle, "Mahalle");
            if (pId == null || aId == null || mId == null) return;

            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("CALL sp_durum_raporu_ekle(@p, @a, @m, @h, @o)",
                    UiHelpers.Param("@p", pId.Value),
                    UiHelpers.Param("@a", aId.Value),
                    UiHelpers.Param("@m", mId.Value),
                    UiHelpers.Param("@h", _cmbRaporHasar.SelectedItem?.ToString()),
                    UiHelpers.Param("@o", _txtRaporOzet.Text.Trim())),
                "Durum raporu kaydedildi."))
            {
                RefreshAllData();
            }
        };

        btnRaporSil.Click += (_, _) =>
        {
            var rId = UiHelpers.SelectedRowId(_gridRaporlar, "rapor_id");
            if (rId == null) return;
            if (UiHelpers.SafeRun(() =>
                DatabaseHelper.ExecuteNonQuery("DELETE FROM durum_raporu WHERE rapor_id=@id", UiHelpers.Param("@id", rId.Value)),
                "Durum raporu silindi."))
            {
                RefreshAllData();
            }
        };

        raporForm.Controls.AddRange(new Control[]
        {
            UiHelpers.CreateFieldLabel("Personel:"), _cmbRaporPersonel,
            UiHelpers.CreateFieldLabel("Afet:"), _cmbRaporAfet,
            UiHelpers.CreateFieldLabel("Mahalle:"), _cmbRaporMahalle,
            UiHelpers.CreateFieldLabel("Hasar:"), _cmbRaporHasar,
            UiHelpers.CreateFieldLabel("Ozet:"), _txtRaporOzet,
            btnRaporEkle, btnRaporSil
        });

        raporBox.Controls.Add(_gridRaporlar);
        raporBox.Controls.Add(raporForm);
        _gridRaporlar.BringToFront();
        split.Panel2.Controls.Add(raporBox);

        page.Controls.Add(split);
        return page;
    }

    private void LoadTalepRaporTab()
    {
        UiHelpers.FillCombo(_cmbTalepAfetzede, @"
            SELECT a.kisi_id, k.ad || ' ' || k.soyad || ' (' || k.tc_no || ')'
            FROM afetzede a JOIN kisi k ON k.kisi_id = a.kisi_id ORDER BY k.ad");
        UiHelpers.FillCombo(_cmbTalepMahalle, "SELECT mahalle_id, mahalle_adi FROM mahalle ORDER BY mahalle_adi");

        UiHelpers.FillCombo(_cmbRaporPersonel, @"
            SELECT p.kisi_id, k.ad || ' ' || k.soyad || ' [' || p.sicil_no || ']'
            FROM personel p JOIN kisi k ON k.kisi_id = p.kisi_id ORDER BY k.ad");
        UiHelpers.FillCombo(_cmbRaporAfet, "SELECT afet_id, baslik FROM afet_olayi ORDER BY afet_id DESC");
        UiHelpers.FillCombo(_cmbRaporMahalle, "SELECT mahalle_id, mahalle_adi FROM mahalle ORDER BY mahalle_adi");

        _gridTalepler.DataSource = DatabaseHelper.QueryTable(@"
            SELECT yt.talep_id, yt.talep_turu, yt.aciliyet, yt.durum, yt.talep_zamani,
                   k.ad || ' ' || k.soyad AS afetzede, m.mahalle_adi, yt.aciklama
            FROM yardim_talebi yt
            JOIN kisi k ON k.kisi_id = yt.kisi_id
            JOIN mahalle m ON m.mahalle_id = yt.mahalle_id
            ORDER BY yt.talep_id DESC");

        _gridRaporlar.DataSource = DatabaseHelper.QueryTable(@"
            SELECT dr.rapor_id, dr.olusturulma_zamani, dr.hasar_seviyesi,
                   k.ad || ' ' || k.soyad AS hazirlayan_personel,
                   ao.baslik AS afet_olayi, m.mahalle_adi, dr.ozet
            FROM durum_raporu dr
            JOIN kisi k ON k.kisi_id = dr.kisi_id
            JOIN afet_olayi ao ON ao.afet_id = dr.afet_id
            JOIN mahalle m ON m.mahalle_id = dr.mahalle_id
            ORDER BY dr.rapor_id DESC");
    }

    private static void SelectComboById(ComboBox combo, int id)
    {
        for (int i = 0; i < combo.Items.Count; i++)
        {
            if (combo.Items[i] is ComboItem item && item.Id == id)
            {
                combo.SelectedIndex = i;
                return;
            }
        }
    }
}
