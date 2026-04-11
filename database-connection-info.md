# Database Connection Information

## Available Database Environments

### STAGE Environment (Currently Configured)
- **Server**: EL-CP2-SQL-STG
- **Instance**: Capspay
- **Database**: Caps_Pay_Payroll_STAGE
- **Port**: 1433 (default SQL Server port)

### Connection Accounts

#### Admin Account (jdbc/capspayAdmin)
- **Username**: jndi1
- **Password**: c@ps2015

#### Report Account (jdbc/capspayReport)
- **Username**: jndi2
- **Password**: c@ps2015

#### Submit Report Account (jdbc/capspaySubmitReport)
- **Username**: jndi3
- **Password**: c@ps2015

### Other Environments (Available but not currently active)

#### DEV Environment
- **Server**: EL-CP2-SQL-DEV
- **Instance**: Capspay
- **Database**: Caps_Pay_Payroll_Dev_Redesign

#### TEST Environment
- **Server**: EL-CP2-SQL-TEST
- **Instance**: Capspay
- **Database**: Caps_Pay_Payroll_TEST

## Connection Strings

### JDBC Connection String (JTDS Driver)
```
jdbc:jtds:sqlserver://EL-CP2-SQL-STG;instance=Capspay;DatabaseName=Caps_Pay_Payroll_STAGE
```

### Standard SQL Server Connection String
```
Server=EL-CP2-SQL-STG\Capspay;Database=Caps_Pay_Payroll_STAGE;User Id=jndi1;Password=c@ps2015;
```

## IntelliJ IDEA Database Connection Setup

1. Open the Database tool window (View → Tool Windows → Database)
2. Click the "+" button and select "Data Source" → "Microsoft SQL Server"
3. Enter the following details:
   - **Host**: EL-CP2-SQL-STG\Capspay
   - **Database**: Caps_Pay_Payroll_STAGE
   - **User**: jndi1
   - **Password**: c@ps2015
   - **Authentication**: SQL Server Authentication
4. Click "Test Connection" to verify
5. Click "OK" to save

## SQL Server Management Studio (SSMS) Connection

1. Open SQL Server Management Studio
2. In the "Connect to Server" dialog:
   - **Server type**: Database Engine
   - **Server name**: EL-CP2-SQL-STG\Capspay
   - **Authentication**: SQL Server Authentication
   - **Login**: jndi1
   - **Password**: c@ps2015
3. Click "Connect"

## Azure Data Studio Connection

1. Open Azure Data Studio
2. Click "New Connection"
3. Enter the following details:
   - **Server**: EL-CP2-SQL-STG\Capspay
   - **Authentication type**: SQL Login
   - **User name**: jndi1
   - **Password**: c@ps2015
   - **Database**: Caps_Pay_Payroll_STAGE
4. Click "Connect"

