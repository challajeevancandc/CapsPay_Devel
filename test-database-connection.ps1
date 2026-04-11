# Test Database Connection Script
# This script tests connectivity to the CapsPay SQL Server database

param(
    [string]$ServerInstance = "EL-CP2-SQL-STG\Capspay",
    [string]$Database = "Caps_Pay_Payroll_STAGE",
    [string]$Username = "jndi1",
    [string]$Password = "c@ps2015"
)

Write-Host "Testing Database Connection..." -ForegroundColor Cyan
Write-Host "Server: $ServerInstance" -ForegroundColor Yellow
Write-Host "Database: $Database" -ForegroundColor Yellow
Write-Host "Username: $Username" -ForegroundColor Yellow
Write-Host ""

# Build connection string
$connectionString = "Server=$ServerInstance;Database=$Database;User Id=$Username;Password=$Password;TrustServerCertificate=True;Connection Timeout=30;"

try {
    # Create SQL connection
    $connection = New-Object System.Data.SqlClient.SqlConnection
    $connection.ConnectionString = $connectionString

    Write-Host "Attempting to connect..." -ForegroundColor Cyan
    $connection.Open()

    if ($connection.State -eq 'Open') {
        Write-Host "✓ Connection successful!" -ForegroundColor Green
        Write-Host ""

        # Get server version
        $command = $connection.CreateCommand()
        $command.CommandText = 'SELECT @@VERSION as Version, DB_NAME() as CurrentDatabase, SYSTEM_USER as CurrentUser'
        $reader = $command.ExecuteReader()

        if ($reader.Read()) {
            Write-Host "Database Information:" -ForegroundColor Cyan
            Write-Host "  Current Database: $($reader['CurrentDatabase'])" -ForegroundColor White
            Write-Host "  Current User: $($reader['CurrentUser'])" -ForegroundColor White
            Write-Host "  SQL Server Version:" -ForegroundColor White
            Write-Host "    $($reader['Version'])" -ForegroundColor Gray
        }
        $reader.Close()

        # Get database size
        $command.CommandText = @'
SELECT
    DB_NAME() as DatabaseName,
    SUM(size * 8.0 / 1024) as SizeMB
FROM sys.database_files
GROUP BY type_desc
'@
        $reader = $command.ExecuteReader()

        Write-Host ""
        Write-Host "Database Size:" -ForegroundColor Cyan
        $totalSize = 0
        while ($reader.Read()) {
            $sizeMB = [math]::Round($reader['SizeMB'], 2)
            $totalSize += $sizeMB
        }
        $reader.Close()
        Write-Host "  Total: $totalSize MB" -ForegroundColor White

        # List some tables
        $command.CommandText = @'
SELECT TOP 10
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME
'@
        $reader = $command.ExecuteReader()

        Write-Host ""
        Write-Host "Sample Tables (first 10):" -ForegroundColor Cyan
        while ($reader.Read()) {
            Write-Host "  [$($reader['TABLE_SCHEMA'])].[$($reader['TABLE_NAME'])]" -ForegroundColor White
        }
        $reader.Close()

        $connection.Close()
        Write-Host ""
        Write-Host "Connection test completed successfully!" -ForegroundColor Green
    }
}
catch {
    Write-Host "✗ Connection failed!" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting tips:" -ForegroundColor Yellow
    Write-Host "  1. Verify the server name is correct and accessible from your network" -ForegroundColor White
    Write-Host "  2. Check if SQL Server is running on the target server" -ForegroundColor White
    Write-Host "  3. Verify the username and password are correct" -ForegroundColor White
    Write-Host "  4. Check if your firewall allows SQL Server connections (port 1433)" -ForegroundColor White
    Write-Host "  5. Verify SQL Server Authentication is enabled on the server" -ForegroundColor White
}
finally {
    if ($connection.State -eq 'Open') {
        $connection.Close()
    }
}

