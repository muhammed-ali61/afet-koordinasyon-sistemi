using System.Data;
using Npgsql;

namespace AfetKoordinasyonApp;

public sealed record ComboItem(int Id, string Text)
{
    public override string ToString() => Text;
}

public static class UiHelpers
{
    public static readonly Color HeaderDark = Color.FromArgb(30, 41, 59);
    public static readonly Color AccentBlue = Color.FromArgb(37, 99, 235);
    public static readonly Color AccentGreen = Color.FromArgb(22, 163, 74);
    public static readonly Color AccentAmber = Color.FromArgb(217, 119, 6);
    public static readonly Color AccentRed = Color.FromArgb(220, 38, 38);
    public static readonly Color SoftBg = Color.FromArgb(248, 250, 252);

    public static DataGridView CreateGrid()
    {
        var grid = new DataGridView
        {
            Dock = DockStyle.Fill,
            ReadOnly = true,
            AllowUserToAddRows = false,
            AllowUserToDeleteRows = false,
            MultiSelect = false,
            SelectionMode = DataGridViewSelectionMode.FullRowSelect,
            AutoSizeColumnsMode = DataGridViewAutoSizeColumnsMode.Fill,
            BackgroundColor = Color.White,
            BorderStyle = BorderStyle.FixedSingle,
            RowHeadersVisible = false,
            EnableHeadersVisualStyles = false,
            Font = new Font("Segoe UI", 9.5f),
            RowTemplate = { Height = 28 }
        };
        grid.ColumnHeadersDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = HeaderDark,
            ForeColor = Color.White,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            Padding = new Padding(6, 4, 6, 4)
        };
        grid.ColumnHeadersHeight = 32;
        grid.AlternatingRowsDefaultCellStyle = new DataGridViewCellStyle
        {
            BackColor = Color.FromArgb(241, 245, 249)
        };
        return grid;
    }

    public static Button CreateButton(string text, Color backColor, int minWidth = 96)
    {
        var btn = new Button
        {
            Text = text,
            AutoSize = true,
            AutoSizeMode = AutoSizeMode.GrowAndShrink,
            MinimumSize = new Size(minWidth, 32),
            Padding = new Padding(12, 4, 12, 4),
            BackColor = backColor,
            ForeColor = Color.White,
            FlatStyle = FlatStyle.Flat,
            Font = new Font("Segoe UI", 9f, FontStyle.Bold),
            Cursor = Cursors.Hand,
            Margin = new Padding(6, 4, 4, 4)
        };
        btn.FlatAppearance.BorderSize = 0;
        return btn;
    }

    public static GroupBox CreateGroupBox(string title, DockStyle dock = DockStyle.Fill, int height = 0)
    {
        var gb = new GroupBox
        {
            Text = title.Replace("&", "&&"),
            Dock = dock,
            Font = new Font("Segoe UI", 9.5f, FontStyle.Bold),
            ForeColor = HeaderDark,
            BackColor = SoftBg,
            Padding = new Padding(8)
        };
        if (height > 0) gb.Height = height;
        return gb;
    }

    public static Label CreateFieldLabel(string text) => new()
    {
        Text = text,
        AutoSize = true,
        TextAlign = ContentAlignment.MiddleLeft,
        Font = new Font("Segoe UI", 9f, FontStyle.Regular),
        ForeColor = Color.FromArgb(51, 65, 85),
        Margin = new Padding(6, 8, 2, 4)
    };

    public static TextBox CreateTextBox(int width = 170, string placeholder = "") => new()
    {
        Width = width,
        Height = 26,
        Font = new Font("Segoe UI", 9.5f, FontStyle.Regular),
        PlaceholderText = placeholder,
        Margin = new Padding(2, 5, 8, 4)
    };

    public static ComboBox CreateComboBox(int width = 180) => new()
    {
        Width = width,
        DropDownStyle = ComboBoxStyle.DropDownList,
        Font = new Font("Segoe UI", 9.5f, FontStyle.Regular),
        Margin = new Padding(2, 5, 8, 4)
    };

    public static void FillCombo(ComboBox combo, string sql, bool includeAllOption = false, string allText = "Tumu")
    {
        var dt = DatabaseHelper.QueryTable(sql);
        var items = new List<ComboItem>();
        if (includeAllOption)
            items.Add(new ComboItem(-1, allText));

        foreach (DataRow row in dt.Rows)
            items.Add(new ComboItem(Convert.ToInt32(row[0]), row[1]?.ToString() ?? ""));

        combo.DataSource = items;
        if (items.Count > 0)
            combo.SelectedIndex = 0;
    }

    public static int? SelectedComboId(ComboBox combo)
    {
        if (combo.SelectedItem is ComboItem item && item.Id > 0)
            return item.Id;
        return null;
    }

    public static int? RequireComboId(ComboBox combo, string fieldName)
    {
        var id = SelectedComboId(combo);
        if (id == null)
            MessageBox.Show($"Lutfen gecerli bir '{fieldName}' seciniz. Liste bossa sag ustten 'Tum Verileri Yenile' butonuna basin.",
                "Secim Gerekli", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        return id;
    }

    public static int? SelectedRowId(DataGridView grid, string columnName)
    {
        if (grid.CurrentRow == null || !grid.Columns.Contains(columnName))
            return null;
        var val = grid.CurrentRow.Cells[columnName].Value;
        if (val == null || val == DBNull.Value)
            return null;
        return Convert.ToInt32(val);
    }

    public static bool SafeRun(Action action, string? successMessage = null)
    {
        try
        {
            action();
            if (!string.IsNullOrWhiteSpace(successMessage))
                MessageBox.Show(successMessage, "Bilgi", MessageBoxButtons.OK, MessageBoxIcon.Information);
            return true;
        }
        catch (Exception ex)
        {
            MessageBox.Show(DatabaseHelper.FormatError(ex), "Veritabani / Is Kurali Uyarisi",
                MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return false;
        }
    }

    public static NpgsqlParameter Param(string name, object? value) =>
        new(name, value ?? DBNull.Value);
}
