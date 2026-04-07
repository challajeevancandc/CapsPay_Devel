"""
CapsPay Database Schema Extractor
Purpose: Connect to CapsPay database and extract comprehensive schema information
Output: JSON/CSV files for training/documentation purposes
"""

import pyodbc
import pandas as pd
import json
from datetime import datetime
import os

# Database Configuration (from test suite)
DB_CONFIG = {
    'driver': 'ODBC Driver 17 for SQL Server',
    'server': 'cpas-db-qa1.dev.aws.castandcrew.com',
    'database': 'Caps_Pay_Payroll_Test',
    'trusted_connection': 'yes',
    'trust_server_certificate': 'yes'
}

def get_connection():
    """Create database connection"""
    conn_str = (
        f"DRIVER={{{DB_CONFIG['driver']}}};"
        f"SERVER={DB_CONFIG['server']};"
        f"DATABASE={DB_CONFIG['database']};"
        f"Trusted_Connection={DB_CONFIG['trusted_connection']};"
        f"TrustServerCertificate={DB_CONFIG['trust_server_certificate']};"
    )
    return pyodbc.connect(conn_str)

def extract_table_list(conn):
    """Extract list of all CapsPay tables"""
    query = """
    SELECT 
        TABLE_SCHEMA,
        TABLE_NAME,
        TABLE_TYPE
    FROM INFORMATION_SCHEMA.TABLES
    WHERE TABLE_SCHEMA = 'CapsPay'
        AND TABLE_TYPE = 'BASE TABLE'
    ORDER BY TABLE_NAME
    """
    df = pd.read_sql(query, conn)
    print(f"Found {len(df)} tables in CapsPay schema")
    return df

def extract_columns(conn):
    """Extract all columns with data types"""
    query = """
    SELECT 
        t.TABLE_SCHEMA,
        t.TABLE_NAME,
        c.COLUMN_NAME,
        c.ORDINAL_POSITION,
        c.DATA_TYPE,
        c.CHARACTER_MAXIMUM_LENGTH,
        c.NUMERIC_PRECISION,
        c.NUMERIC_SCALE,
        c.IS_NULLABLE,
        c.COLUMN_DEFAULT,
        CASE 
            WHEN pk.COLUMN_NAME IS NOT NULL THEN 'YES'
            ELSE 'NO'
        END AS IS_PRIMARY_KEY
    FROM INFORMATION_SCHEMA.TABLES t
    INNER JOIN INFORMATION_SCHEMA.COLUMNS c 
        ON t.TABLE_SCHEMA = c.TABLE_SCHEMA 
        AND t.TABLE_NAME = c.TABLE_NAME
    LEFT JOIN (
        SELECT ku.TABLE_SCHEMA, ku.TABLE_NAME, ku.COLUMN_NAME
        FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
        INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE ku
            ON tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
            AND tc.CONSTRAINT_NAME = ku.CONSTRAINT_NAME
            AND tc.TABLE_SCHEMA = ku.TABLE_SCHEMA
            AND tc.TABLE_NAME = ku.TABLE_NAME
    ) pk ON c.TABLE_SCHEMA = pk.TABLE_SCHEMA 
        AND c.TABLE_NAME = pk.TABLE_NAME 
        AND c.COLUMN_NAME = pk.COLUMN_NAME
    WHERE t.TABLE_SCHEMA = 'CapsPay'
        AND t.TABLE_TYPE = 'BASE TABLE'
    ORDER BY t.TABLE_NAME, c.ORDINAL_POSITION
    """
    df = pd.read_sql(query, conn)
    print(f"Extracted {len(df)} columns from all tables")
    return df

def extract_foreign_keys(conn):
    """Extract foreign key relationships"""
    query = """
    SELECT 
        fk.name AS FK_Name,
        OBJECT_SCHEMA_NAME(fk.parent_object_id) AS Schema_Name,
        OBJECT_NAME(fk.parent_object_id) AS Table_Name,
        COL_NAME(fkc.parent_object_id, fkc.parent_column_id) AS Column_Name,
        OBJECT_SCHEMA_NAME(fk.referenced_object_id) AS Referenced_Schema,
        OBJECT_NAME(fk.referenced_object_id) AS Referenced_Table,
        COL_NAME(fkc.referenced_object_id, fkc.referenced_column_id) AS Referenced_Column
    FROM sys.foreign_keys AS fk
    INNER JOIN sys.foreign_key_columns AS fkc 
        ON fk.object_id = fkc.constraint_object_id
    WHERE OBJECT_SCHEMA_NAME(fk.parent_object_id) = 'CapsPay'
    ORDER BY Table_Name, FK_Name
    """
    df = pd.read_sql(query, conn)
    print(f"Found {len(df)} foreign key relationships")
    return df

def extract_table_stats(conn):
    """Extract table statistics (row counts, sizes)"""
    query = """
    SELECT 
        s.name AS SchemaName,
        t.name AS TableName,
        p.rows AS [RowCount],
        SUM(a.total_pages) * 8 AS TotalSpaceKB,
        SUM(a.used_pages) * 8 AS UsedSpaceKB
    FROM sys.tables t
    INNER JOIN sys.schemas s ON t.schema_id = s.schema_id
    INNER JOIN sys.indexes i ON t.object_id = i.object_id
    INNER JOIN sys.partitions p ON i.object_id = p.object_id AND i.index_id = p.index_id
    INNER JOIN sys.allocation_units a ON p.partition_id = a.container_id
    WHERE s.name = 'CapsPay'
        AND t.is_ms_shipped = 0
        AND i.object_id > 255
    GROUP BY s.name, t.name, p.rows
    ORDER BY p.rows DESC
    """
    df = pd.read_sql(query, conn)
    print(f"Extracted statistics for {len(df)} tables")
    return df

def extract_indexes(conn):
    """Extract index information"""
    query = """
    SELECT 
        SCHEMA_NAME(t.schema_id) AS SchemaName,
        t.name AS TableName,
        i.name AS IndexName,
        i.type_desc AS IndexType,
        i.is_unique AS IsUnique,
        i.is_primary_key AS IsPrimaryKey
    FROM sys.tables t
    INNER JOIN sys.indexes i ON t.object_id = i.object_id
    WHERE SCHEMA_NAME(t.schema_id) = 'CapsPay'
        AND i.type > 0
    ORDER BY TableName, IndexName
    """
    df = pd.read_sql(query, conn)
    print(f"Found {len(df)} indexes")
    return df

def extract_reference_data(conn):
    """Extract reference data from key tables"""
    # Tax Types - use wildcard to get all columns
    tax_types_query = """
    SELECT TOP 100 *
    FROM CapsPay.Pr_Tax_Type
    WHERE Is_Deleted = 0
    ORDER BY Tax_Type_Id
    """
    tax_types_df = pd.read_sql(tax_types_query, conn)
    print(f"Extracted {len(tax_types_df)} tax types")
    
    # EOR counts
    eor_query = """
    SELECT Eor_Id, COUNT(*) AS Employee_Count
    FROM CapsPay.Eo_Eor_Employee
    WHERE Is_Deleted = 0
    GROUP BY Eor_Id
    ORDER BY Eor_Id
    """
    eor_df = pd.read_sql(eor_query, conn)
    print(f"Extracted {len(eor_df)} EOR categories")
    
    return {
        'tax_types': tax_types_df,
        'eor_summary': eor_df
    }

def create_schema_model(tables_df, columns_df, fk_df, stats_df):
    """Create a comprehensive schema model for training"""
    schema_model = {
        'metadata': {
            'database': DB_CONFIG['database'],
            'server': DB_CONFIG['server'],
            'extraction_date': datetime.now().isoformat(),
            'total_tables': len(tables_df),
            'total_columns': len(columns_df),
            'total_relationships': len(fk_df)
        },
        'tables': {}
    }
    
    # Build table models
    for _, table_row in tables_df.iterrows():
        table_name = table_row['TABLE_NAME']
        
        # Get columns for this table
        table_columns = columns_df[columns_df['TABLE_NAME'] == table_name]
        
        # Get stats for this table
        table_stats = stats_df[stats_df['TableName'] == table_name]
        
        # Get foreign keys for this table
        table_fks = fk_df[fk_df['Table_Name'] == table_name]
        
        schema_model['tables'][table_name] = {
            'schema': table_row['TABLE_SCHEMA'],
            'columns': table_columns.to_dict('records'),
            'statistics': table_stats.to_dict('records')[0] if not table_stats.empty else {},
            'foreign_keys': table_fks.to_dict('records'),
            'primary_keys': table_columns[table_columns['IS_PRIMARY_KEY'] == 'YES']['COLUMN_NAME'].tolist()
        }
    
    return schema_model

def main():
    """Main execution function"""
    print("=" * 70)
    print("CapsPay Database Schema Extraction")
    print("=" * 70)
    print()
    
    # Create output directory
    output_dir = 'D:/newcaps/specs/database-tables/extracted_schema'
    os.makedirs(output_dir, exist_ok=True)
    
    try:
        # Connect to database
        print("Connecting to database...")
        conn = get_connection()
        print(f"Connected to {DB_CONFIG['database']}")
        print()
        
        # Extract data
        print("Extracting schema information...")
        print()
        
        tables_df = extract_table_list(conn)
        columns_df = extract_columns(conn)
        fk_df = extract_foreign_keys(conn)
        stats_df = extract_table_stats(conn)
        indexes_df = extract_indexes(conn)
        ref_data = extract_reference_data(conn)
        
        print()
        print("=" * 70)
        print("Saving Results...")
        print("=" * 70)
        print()
        
        # Save as CSV
        tables_df.to_csv(f'{output_dir}/tables.csv', index=False)
        print(f"Saved: tables.csv ({len(tables_df)} records)")
        
        columns_df.to_csv(f'{output_dir}/columns.csv', index=False)
        print(f"Saved: columns.csv ({len(columns_df)} records)")
        
        fk_df.to_csv(f'{output_dir}/foreign_keys.csv', index=False)
        print(f"Saved: foreign_keys.csv ({len(fk_df)} records)")
        
        stats_df.to_csv(f'{output_dir}/table_statistics.csv', index=False)
        print(f"Saved: table_statistics.csv ({len(stats_df)} records)")
        
        indexes_df.to_csv(f'{output_dir}/indexes.csv', index=False)
        print(f"Saved: indexes.csv ({len(indexes_df)} records)")
        
        ref_data['tax_types'].to_csv(f'{output_dir}/tax_types.csv', index=False)
        print(f"Saved: tax_types.csv ({len(ref_data['tax_types'])} records)")
        
        ref_data['eor_summary'].to_csv(f'{output_dir}/eor_summary.csv', index=False)
        print(f"Saved: eor_summary.csv ({len(ref_data['eor_summary'])} records)")
        
        # Create comprehensive model
        schema_model = create_schema_model(tables_df, columns_df, fk_df, stats_df)
        
        # Save as JSON for training
        with open(f'{output_dir}/complete_schema_model.json', 'w', encoding='utf-8') as f:
            json.dump(schema_model, f, indent=2, default=str)
        print(f"Saved: complete_schema_model.json")
        
        print()
        print("=" * 70)
        print("Extraction Complete!")
        print("=" * 70)
        print()
        print(f"Output Location: {output_dir}")
        print()
        print("Summary:")
        print(f"   Tables: {len(tables_df)}")
        print(f"   Columns: {len(columns_df)}")
        print(f"   Foreign Keys: {len(fk_df)}")
        print(f"   Indexes: {len(indexes_df)}")
        print()
        
        # Close connection
        conn.close()
        print("Database connection closed")
        
    except Exception as e:
        print(f"Error: {str(e)}")
        import traceback
        traceback.print_exc()
        
if __name__ == "__main__":
    main()

