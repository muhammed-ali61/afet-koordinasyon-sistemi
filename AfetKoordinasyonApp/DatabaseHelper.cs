using System.Data;
using System.Text.Json;
using Npgsql;

namespace AfetKoordinasyonApp;

public sealed class DbConfig
{
    public string Host { get; set; } = "localhost";
    public int Port { get; set; } = 5432;
    public string Database { get; set; } = "afet_db";
    public string Username { get; set; } = "postgres";
    public string Password { get; set; } = "postgres";

    public string ToConnectionString()
    {
        var builder = new NpgsqlConnectionStringBuilder
        {
            Host = Host,
            Port = Port,
            Database = Database,
            Username = Username,
            Password = Password,
            Timeout = 2,
            IncludeErrorDetail = true
        };
        return builder.ConnectionString;
    }
}

public static class DatabaseHelper
{
    private static readonly string ConfigPath = Path.Combine(AppContext.BaseDirectory, "db_config.json");
    private static readonly JsonSerializerOptions JsonOptions = new() { WriteIndented = true };

    public static DbConfig CurrentConfig { get; private set; } = LoadConfig();

    public static DbConfig LoadConfig()
    {
        try
        {
            if (File.Exists(ConfigPath))
            {
                var json = File.ReadAllText(ConfigPath);
                var cfg = JsonSerializer.Deserialize<DbConfig>(json);
                if (cfg != null)
                {
                    CurrentConfig = cfg;
                    return cfg;
                }
            }
        }
        catch
        {
            // Varsayilan yapilandirmaya don
        }

        CurrentConfig = new DbConfig();
        return CurrentConfig;
    }

    public static void SaveConfig(DbConfig config)
    {
        CurrentConfig = config;
        var json = JsonSerializer.Serialize(config, JsonOptions);
        File.WriteAllText(ConfigPath, json);
    }

    public static bool TestConnection(out string message)
    {
        try
        {
            using var conn = new NpgsqlConnection(CurrentConfig.ToConnectionString());
            conn.Open();
            using var cmd = new NpgsqlCommand("SELECT version();", conn);
            var version = cmd.ExecuteScalar()?.ToString() ?? "PostgreSQL";
            message = $"Baglanti basarili!\n{version}";
            return true;
        }
        catch (Exception ex)
        {
            message = FormatError(ex);
            return false;
        }
    }

    public static DataTable QueryTable(string sql, params NpgsqlParameter[] parameters)
    {
        using var conn = new NpgsqlConnection(CurrentConfig.ToConnectionString());
        conn.Open();
        using var cmd = new NpgsqlCommand(sql, conn);
        if (parameters.Length > 0)
            cmd.Parameters.AddRange(parameters);

        using var adapter = new NpgsqlDataAdapter(cmd);
        var dt = new DataTable();
        adapter.Fill(dt);
        return dt;
    }

    public static int ExecuteNonQuery(string sql, params NpgsqlParameter[] parameters)
    {
        using var conn = new NpgsqlConnection(CurrentConfig.ToConnectionString());
        conn.Open();
        using var cmd = new NpgsqlCommand(sql, conn);
        if (parameters.Length > 0)
            cmd.Parameters.AddRange(parameters);
        return cmd.ExecuteNonQuery();
    }

    public static object? ExecuteScalar(string sql, params NpgsqlParameter[] parameters)
    {
        using var conn = new NpgsqlConnection(CurrentConfig.ToConnectionString());
        conn.Open();
        using var cmd = new NpgsqlCommand(sql, conn);
        if (parameters.Length > 0)
            cmd.Parameters.AddRange(parameters);
        return cmd.ExecuteScalar();
    }

    public static void ExecuteTransaction(Action<NpgsqlConnection, NpgsqlTransaction> action)
    {
        using var conn = new NpgsqlConnection(CurrentConfig.ToConnectionString());
        conn.Open();
        using var tx = conn.BeginTransaction();
        try
        {
            action(conn, tx);
            tx.Commit();
        }
        catch
        {
            tx.Rollback();
            throw;
        }
    }

    public static string FormatError(Exception ex)
    {
        if (ex is PostgresException pg)
        {
            return string.IsNullOrWhiteSpace(pg.Detail)
                ? pg.MessageText
                : $"{pg.MessageText}\nDetay: {pg.Detail}";
        }
        return ex.Message;
    }
}
