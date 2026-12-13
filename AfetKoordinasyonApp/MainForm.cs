using Npgsql;

namespace AfetKoordinasyonApp;

public partial class MainForm : Form
{
    private readonly TabControl _tabs = new() { Dock = DockStyle.Fill, Font = new Font("Segoe UI", 10f) };
    private readonly Label _statusLabel = new() { Text = "Hazir", AutoSize = true, ForeColor = Color.White };

    // Tab 1: Genel Arama & KPI
    private readonly Label _kpiAfet = new();
    private readonly Label _kpiTalep = new();
    private readonly Label _kpiGorev = new();
    private readonly Label _kpiUyari = new();
    private readonly TextBox _txtGenelArama = UiHelpers.CreateTextBox(320, "Ad, TC, mahalle, talep, gorev veya malzeme ara...");
    private readonly DataGridView _gridGenelArama = UiHelpers.CreateGrid();

    // Tab 7: Baglanti Ayarlari
    private readonly TextBox _txtHost = UiHelpers.CreateTextBox(200);
    private readonly TextBox _txtPort = UiHelpers.CreateTextBox(100);
    private readonly TextBox _txtDb = UiHelpers.CreateTextBox(200);
    private readonly TextBox _txtUser = UiHelpers.CreateTextBox(200);
    private readonly TextBox _txtPass = UiHelpers.CreateTextBox(200);

    public MainForm()
    {
        Text = "Afet ve Acil Durum Koordinasyon Sistemi";
        Size = new Size(1400, 860);
        MinimumSize = new Size(1200, 740);
        StartPosition = FormStartPosition.CenterScreen;
        BackColor = Color.White;

        BuildHeader();
        BuildTabs();
        BuildStatusBar();

        Shown += (_, _) => InitialConnectAndLoad();
        FormClosing += (_, e) =>
        {
            e.Cancel = false;
            try { NpgsqlConnection.ClearAllPools(); } catch { }
        };
        FormClosed += (_, _) =>
        {
            Application.ExitThread();
            Environment.Exit(0);
        };
    }

    private void BuildHeader()
    {
        var header = new Panel
        {
            Dock = DockStyle.Top,
            Height = 58,
            BackColor = UiHelpers.HeaderDark,
            Padding = new Padding(16, 10, 16, 10)
        };

        var title = new Label
        {
            Text = "AFET VE ACIL DURUM KOORDINASYON SISTEMI",
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 13f, FontStyle.Bold),
            AutoSize = true,
            Location = new Point(16, 8)
        };

        var subtitle = new Label
        {
            Text = "Afet Yonetimi, Saha Operasyonlari ve Lojistik Takip Paneli",
            ForeColor = Color.FromArgb(148, 163, 184),
            Font = new Font("Segoe UI", 9f),
            AutoSize = true,
            Location = new Point(18, 33)
        };

        var btnRefreshAll = UiHelpers.CreateButton("Tum Verileri Yenile", UiHelpers.AccentBlue, 155);
        btnRefreshAll.Anchor = AnchorStyles.Top | AnchorStyles.Right;
        btnRefreshAll.Location = new Point(header.Width - btnRefreshAll.Width - 20, 13);
        btnRefreshAll.Click += (_, _) => RefreshAllData();

        header.Controls.Add(title);
        header.Controls.Add(subtitle);
        header.Controls.Add(btnRefreshAll);
        Controls.Add(header);
    }

    private void BuildTabs()
    {
        _tabs.TabPages.Add(BuildTabGenelArama());
        _tabs.TabPages.Add(BuildTabKisiler());
        _tabs.TabPages.Add(BuildTabTalepRapor());
        _tabs.TabPages.Add(BuildTabEkipGorev());
        _tabs.TabPages.Add(BuildTabBarinma());
        _tabs.TabPages.Add(BuildTabDepoSevkiyat());
        _tabs.TabPages.Add(BuildTabAyarlar());

        Controls.Add(_tabs);
        _tabs.BringToFront();
    }

    private void BuildStatusBar()
    {
        var bar = new Panel
        {
            Dock = DockStyle.Bottom,
            Height = 28,
            BackColor = Color.FromArgb(51, 65, 85),
            Padding = new Padding(12, 5, 12, 4)
        };
        bar.Controls.Add(_statusLabel);
        Controls.Add(bar);
    }

    private TabPage BuildTabGenelArama()
    {
        var page = new TabPage("Genel Arama & Ozet") { BackColor = Color.White, Padding = new Padding(12) };

        var kpiPanel = new TableLayoutPanel
        {
            Dock = DockStyle.Top,
            Height = 96,
            ColumnCount = 4,
            RowCount = 1,
            Margin = new Padding(0, 0, 0, 10)
        };
        for (int i = 0; i < 4; i++)
            kpiPanel.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 25f));

        kpiPanel.Controls.Add(CreateKpiCard("Aktif Afet Olayi", _kpiAfet, UiHelpers.AccentRed), 0, 0);
        kpiPanel.Controls.Add(CreateKpiCard("Bekleyen / Islemde Talep", _kpiTalep, UiHelpers.AccentAmber), 1, 0);
        kpiPanel.Controls.Add(CreateKpiCard("Devam Eden Gorev", _kpiGorev, UiHelpers.AccentBlue), 2, 0);
        kpiPanel.Controls.Add(CreateKpiCard("Aktif Kritik Stok Uyarisi", _kpiUyari, Color.FromArgb(153, 27, 27)), 3, 0);

        var searchPanel = new FlowLayoutPanel
        {
            Dock = DockStyle.Top,
            Height = 48,
            BackColor = UiHelpers.SoftBg,
            Padding = new Padding(8, 6, 8, 4)
        };
        var lbl = UiHelpers.CreateFieldLabel("Genel Arama:");
        lbl.Font = new Font("Segoe UI", 9.5f, FontStyle.Bold);
        var btnAra = UiHelpers.CreateButton("Ara", UiHelpers.AccentBlue, 90);
        var btnTemizle = UiHelpers.CreateButton("Tumunu Goster", Color.FromArgb(100, 116, 139), 125);

        btnAra.Click += (_, _) => UiHelpers.SafeRun(LoadGenelArama);
        btnTemizle.Click += (_, _) => UiHelpers.SafeRun(() => { _txtGenelArama.Clear(); LoadGenelArama(); });
        _txtGenelArama.KeyDown += (_, e) =>
        {
            if (e.KeyCode == Keys.Enter)
            {
                e.SuppressKeyPress = true;
                UiHelpers.SafeRun(LoadGenelArama);
            }
        };

        searchPanel.Controls.AddRange(new Control[] { lbl, _txtGenelArama, btnAra, btnTemizle });

        page.Controls.Add(_gridGenelArama);
        page.Controls.Add(searchPanel);
        page.Controls.Add(kpiPanel);
        _gridGenelArama.BringToFront();
        return page;
    }

    private static Panel CreateKpiCard(string title, Label valueLabel, Color accent)
    {
        var card = new Panel
        {
            Dock = DockStyle.Fill,
            BackColor = UiHelpers.SoftBg,
            Margin = new Padding(6),
            Padding = new Padding(12, 10, 12, 10)
        };
        var strip = new Panel { Dock = DockStyle.Left, Width = 5, BackColor = accent };
        var lblTitle = new Label
        {
            Text = title,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            ForeColor = Color.FromArgb(71, 85, 105),
            AutoSize = true,
            Location = new Point(16, 10)
        };
        valueLabel.Text = "0";
        valueLabel.Font = new Font("Segoe UI", 22f, FontStyle.Bold);
        valueLabel.ForeColor = accent;
        valueLabel.AutoSize = true;
        valueLabel.Location = new Point(16, 34);

        card.Controls.Add(valueLabel);
        card.Controls.Add(lblTitle);
        card.Controls.Add(strip);
        return card;
    }

    private TabPage BuildTabAyarlar()
    {
        var page = new TabPage("Baglanti Ayarlari") { BackColor = Color.White, Padding = new Padding(20) };
        var box = UiHelpers.CreateGroupBox("PostgreSQL Baglanti Ayarlari", DockStyle.Top, 285);
        box.Width = 500;

        var layout = new TableLayoutPanel
        {
            Dock = DockStyle.Fill,
            ColumnCount = 2,
            RowCount = 6,
            Padding = new Padding(8),
            Font = new Font("Segoe UI", 9.5f, FontStyle.Regular)
        };
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Absolute, 140));
        layout.ColumnStyles.Add(new ColumnStyle(SizeType.Percent, 100));

        var cfg = DatabaseHelper.CurrentConfig;
        _txtHost.Text = cfg.Host;
        _txtPort.Text = cfg.Port.ToString();
        _txtDb.Text = cfg.Database;
        _txtUser.Text = cfg.Username;
        _txtPass.Text = cfg.Password;
        _txtPass.UseSystemPasswordChar = true;

        layout.Controls.Add(UiHelpers.CreateFieldLabel("Sunucu (Host):"), 0, 0);
        layout.Controls.Add(_txtHost, 1, 0);
        layout.Controls.Add(UiHelpers.CreateFieldLabel("Port:"), 0, 1);
        layout.Controls.Add(_txtPort, 1, 1);
        layout.Controls.Add(UiHelpers.CreateFieldLabel("Veritabani Adi:"), 0, 2);
        layout.Controls.Add(_txtDb, 1, 2);
        layout.Controls.Add(UiHelpers.CreateFieldLabel("Kullanici Adi:"), 0, 3);
        layout.Controls.Add(_txtUser, 1, 3);
        layout.Controls.Add(UiHelpers.CreateFieldLabel("Sifre:"), 0, 4);
        layout.Controls.Add(_txtPass, 1, 4);

        var btnTestSave = UiHelpers.CreateButton("Baglantiyi Test Et & Kaydet", UiHelpers.AccentGreen, 210);
        btnTestSave.Click += (_, _) =>
        {
            if (!int.TryParse(_txtPort.Text.Trim(), out var port))
            {
                MessageBox.Show("Gecerli bir port numarasi giriniz.", "Uyari", MessageBoxButtons.OK, MessageBoxIcon.Warning);
                return;
            }
            DatabaseHelper.SaveConfig(new DbConfig
            {
                Host = _txtHost.Text.Trim(),
                Port = port,
                Database = _txtDb.Text.Trim(),
                Username = _txtUser.Text.Trim(),
                Password = _txtPass.Text
            });

            if (DatabaseHelper.TestConnection(out var msg))
            {
                MessageBox.Show(msg, "Baglanti Basarili", MessageBoxButtons.OK, MessageBoxIcon.Information);
                RefreshAllData();
            }
            else
            {
                MessageBox.Show(msg, "Baglanti Hatasi", MessageBoxButtons.OK, MessageBoxIcon.Error);
            }
        };

        layout.Controls.Add(btnTestSave, 1, 5);
        box.Controls.Add(layout);
        page.Controls.Add(box);
        return page;
    }

    private void InitialConnectAndLoad()
    {
        if (DatabaseHelper.TestConnection(out _))
        {
            RefreshAllData();
        }
        else
        {
            _statusLabel.Text = "PostgreSQL baglantisi bekleniyor — 'Baglanti Ayarlari' sekmesinden sifreyi girip test edin.";
            _tabs.SelectedIndex = _tabs.TabCount - 1;
        }
    }

    private void RefreshAllData()
    {
        var errors = new List<string>();
        var steps = new (string Name, Action Run)[]
        {
            ("Ozet Kartlar", LoadKpis),
            ("Genel Arama", LoadGenelArama),
            ("Kisiler & Kalitim", LoadKisilerTab),
            ("Talepler & Raporlar", LoadTalepRaporTab),
            ("Ekip & Gorev", LoadEkipGorevTab),
            ("Barinma & Doluluk", LoadBarinmaTab),
            ("Depo, Stok & Sevkiyat", LoadDepoSevkiyatTab),
        };

        foreach (var (name, run) in steps)
        {
            try
            {
                run();
            }
            catch (Exception ex)
            {
                errors.Add($"• {name}: {DatabaseHelper.FormatError(ex)}");
            }
        }

        _statusLabel.Text = $"Bagli: {DatabaseHelper.CurrentConfig.Host}:{DatabaseHelper.CurrentConfig.Port}/{DatabaseHelper.CurrentConfig.Database} | Son yenileme: {DateTime.Now:HH:mm:ss}";

        if (errors.Count > 0)
        {
            MessageBox.Show(
                "Bazi sekmeler yuklenirken veritabani hatasi olustu:\n\n" + string.Join("\n\n", errors),
                "Sekme Yukleme Uyarisi",
                MessageBoxButtons.OK,
                MessageBoxIcon.Warning);
        }
    }

    private void LoadKpis()
    {
        _kpiAfet.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM afet_olayi WHERE durum = 'AKTIF'")?.ToString() ?? "0";
        _kpiTalep.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM yardim_talebi WHERE durum IN ('BEKLIYOR', 'ISLEMDE')")?.ToString() ?? "0";
        _kpiGorev.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM gorev WHERE durum IN ('BEKLIYOR', 'DEVAM_EDIYOR')")?.ToString() ?? "0";
        _kpiUyari.Text = DatabaseHelper.ExecuteScalar("SELECT COUNT(*) FROM stok_uyari WHERE durum = 'AKTIF'")?.ToString() ?? "0";
    }

    private void LoadGenelArama()
    {
        _gridGenelArama.DataSource = DatabaseHelper.QueryTable(
            "SELECT modul, kayit_id, baslik, detay, durum, tarih FROM fn_genel_arama(@q)",
            UiHelpers.Param("@q", _txtGenelArama.Text.Trim()));
    }
}
