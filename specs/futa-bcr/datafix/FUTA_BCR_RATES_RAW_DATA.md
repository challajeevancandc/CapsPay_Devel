# FUTA BCR Rates - Raw Data Export

**Export Date:** April 16, 2026  
**Source Table:** `CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing`  
**Format:** JSON

---

## Current Active Rates (2026)

### Query Used
```sql
SELECT Futa_Credit_Reduction_BCR_Billing_Id,
       State,
       Year,
       Rate,
       Effective_Date,
       Is_Deleted,
       Update_Count,
       Created_On,
       Created_By,
       Updated_On,
       Updated_By,
       Valid_From,
       Valid_To 
FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing
FOR JSON PATH, ROOT('FutaCreditReductionRecords');
```

### Current Rates JSON
```json
{
  "FutaCreditReductionRecords": [
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 114,
      "State": "CA",
      "Year": 2025,
      "Rate": 0.037000,
      "Effective_Date": "2025-05-28",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-05-28T07:15:00.827",
      "Created_By": 31,
      "Valid_From": "2025-05-28T14:15:00.7742272",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 115,
      "State": "NY",
      "Year": 2025,
      "Rate": 0.011000,
      "Effective_Date": "2025-05-28",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-05-28T07:15:08.317",
      "Created_By": 31,
      "Valid_From": "2025-05-28T14:15:08.3083701",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 116,
      "State": "CT",
      "Year": 2025,
      "Rate": 0.008000,
      "Effective_Date": "2025-05-28",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-05-28T07:15:16.037",
      "Created_By": 31,
      "Valid_From": "2025-05-28T14:15:16.0338177",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 117,
      "State": "CA",
      "Year": 2025,
      "Rate": 0.000000,
      "Effective_Date": "2025-12-16",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-12-15T12:03:00.210",
      "Created_By": 31,
      "Valid_From": "2025-12-15T20:03:00.1693631",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 118,
      "State": "CT",
      "Year": 2025,
      "Rate": 0.000000,
      "Effective_Date": "2025-12-16",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-12-15T12:03:05.687",
      "Created_By": 31,
      "Valid_From": "2025-12-15T20:03:05.6840293",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 119,
      "State": "NY",
      "Year": 2025,
      "Rate": 0.000000,
      "Effective_Date": "2025-12-16",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2025-12-15T12:03:10.380",
      "Created_By": 31,
      "Valid_From": "2025-12-15T20:03:10.3692188",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.038000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 6,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:50:00.243",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:50:00.2264205",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    }
  ]
}
```

---

## Complete History for Record #120 (CA 2026)

### Query Used
```sql
SELECT Futa_Credit_Reduction_BCR_Billing_Id,
       State,
       Year,
       Rate,
       Effective_Date,
       Is_Deleted,
       Update_Count,
       Created_On,
       Created_By,
       Updated_On,
       Updated_By,
       Valid_From,
       Valid_To 
FROM CapsPay.Pr_Futa_Credit_Reduction_BCR_Billing
FOR SYSTEM_TIME ALL
WHERE Futa_Credit_Reduction_BCR_Billing_Id = 120
ORDER BY Valid_From
FOR JSON PATH, ROOT('FutaCreditReductionRecords');
```

### Complete Temporal History JSON
```json
{
  "FutaCreditReductionRecords": [
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.037000,
      "Effective_Date": "2026-01-18",
      "Is_Deleted": false,
      "Update_Count": 0,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Valid_From": "2026-01-18T05:33:17.2166647",
      "Valid_To": "2026-03-23T08:22:49.6871772"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.038000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 1,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-23T01:22:49.733",
      "Updated_By": 55229,
      "Valid_From": "2026-03-23T08:22:49.6871772",
      "Valid_To": "2026-03-31T18:35:42.7218372"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.037000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 2,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:35:42.783",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:35:42.7218372",
      "Valid_To": "2026-03-31T18:37:34.1880808"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.037000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 3,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:37:34.200",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:37:34.1880808",
      "Valid_To": "2026-03-31T18:41:54.7904159"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.037000,
      "Effective_Date": "2026-03-01",
      "Is_Deleted": false,
      "Update_Count": 4,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:41:54.807",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:41:54.7904159",
      "Valid_To": "2026-03-31T18:42:31.3895330"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.037000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 5,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:42:31.407",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:42:31.3895330",
      "Valid_To": "2026-03-31T18:50:00.2264205"
    },
    {
      "Futa_Credit_Reduction_BCR_Billing_Id": 120,
      "State": "CA",
      "Year": 2026,
      "Rate": 0.038000,
      "Effective_Date": "2026-01-01",
      "Is_Deleted": false,
      "Update_Count": 6,
      "Created_On": "2026-01-17T21:33:17.253",
      "Created_By": 31,
      "Updated_On": "2026-03-31T11:50:00.243",
      "Updated_By": 58409,
      "Valid_From": "2026-03-31T18:50:00.2264205",
      "Valid_To": "9999-12-31T23:59:59.9999999"
    }
  ]
}
```

---

## Field Definitions

| Field Name | Data Type | Description |
|------------|-----------|-------------|
| `Futa_Credit_Reduction_BCR_Billing_Id` | INT | Primary key, unique identifier for each rate record |
| `State` | VARCHAR(2) | State code (CA, NY, CT) |
| `Year` | INT | Tax year (2025, 2026) |
| `Rate` | DECIMAL(18,6) | Tax rate as decimal (e.g., 0.038000 = 3.8%) |
| `Effective_Date` | DATE | Date when rate becomes effective |
| `Is_Deleted` | BIT | Soft delete flag (false = active, true = deleted) |
| `Update_Count` | INT | Number of times record has been updated |
| `Created_On` | DATETIME2 | Timestamp when record was created |
| `Created_By` | INT | User ID who created the record |
| `Updated_On` | DATETIME2 | Timestamp of last update (null if never updated) |
| `Updated_By` | INT | User ID who last updated (null if never updated) |
| `Valid_From` | DATETIME2 | Start of temporal validity period (system-versioned) |
| `Valid_To` | DATETIME2 | End of temporal validity period (9999-12-31 = current) |

---

## Rate Conversion Reference

| Decimal Value | Percentage | Basis Points |
|---------------|------------|--------------|
| 0.000000 | 0.0% | 0 bps |
| 0.008000 | 0.8% | 80 bps |
| 0.011000 | 1.1% | 110 bps |
| 0.037000 | 3.7% | 370 bps |
| 0.038000 | 3.8% | 380 bps |

---

## Related Documents

- **Rate Summary:** `FUTA_BCR_RATES_SUMMARY.md` - Current rates with analysis
- **Change History:** `FUTA_BCR_CA_2026_HISTORY.md` - Detailed temporal history
- **Specification:** `CPY-4767_futa-bcr_cost_records_insert_spec.md` - Technical specs
- **Test Cases:** `futa_bcr_cost_records_tests_performance_by_year.robot` - Automated tests

---

*Data Export: April 16, 2026*  
*Document Version: 1.0*

