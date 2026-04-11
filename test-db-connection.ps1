# Simple Database Connection Test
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

$connectionString = "Server=$ServerInstance;Database=$Database;User Id=$Username;Password=$Password;TrustServerCertificate=True;Connection Timeout=30;"

try {
    $connection = New-Object System.Data.SqlClient.SqlConnection
    $connection.ConnectionString = $connectionString

    Write-Host "Attempting to connect..." -ForegroundColor Cyan
    $connection.Open()

    if ($connection.State -eq 'Open') {
        Write-Host "SUCCESS: Connection established!" -ForegroundColor Green
        Write-Host ""

        $command = $connection.CreateCommand()
        $command.CommandText = 'SELECT @@VERSION as Version, DB_NAME() as CurrentDatabase, SYSTEM_USER as CurrentUser'
        $reader = $command.ExecuteReader()

        if ($reader.Read()) {
            Write-Host "Database Information:" -ForegroundColor Cyan
            Write-Host "  Current Database: $($reader['CurrentDatabase'])" -ForegroundColor White
            Write-Host "  Current User: $($reader['CurrentUser'])" -ForegroundColor White
        }
        $reader.Close()

        $connection.Close()
        Write-Host ""
        Write-Host "Connection test completed successfully!" -ForegroundColor Green
    }
}
catch {
    Write-Host "FAILED: Connection failed!" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Troubleshooting tips:" -ForegroundColor Yellow
    Write-Host "  1. Verify the server name is correct and accessible" -ForegroundColor White
    Write-Host "  2. Check if SQL Server is running on the target server" -ForegroundColor White
    Write-Host "  3. Verify the username and password are correct" -ForegroundColor White
    Write-Host "  4. Check firewall allows SQL Server connections (port 1433)" -ForegroundColor White
    Write-Host "  5. Verify SQL Server Authentication is enabled" -ForegroundColor White
}
finally {
    if ($connection -and $connection.State -eq 'Open') {
        $connection.Close()
    }
}

