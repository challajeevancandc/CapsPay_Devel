SET QUOTED_IDENTIFIER ON
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [CapsPay].[rp_batch_audit_timecard] 

        @Createdon_Start DATE,
        @Createdon_End DATE,
        @Package_Tracking_Id VARCHAR(200),      
        @Child_Package_Tracking_Id VARCHAR(200)
AS
      BEGIN
      SET NOCOUNT ON;
      SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;


SELECT jsn.projectId,
       jsn.source,
       jsn.batchType,
       jsn.isInternalUse,
       jsn.updateUser,
       jsn.arrivalDate,
       jsn.isCopyCommand,
       jsn.payrollSource,
       jsn.arrivalTime,
       jsn.firstEarnedDate,
       jsn.lastEarnedDate,
       jsn.FILENAME,
       jsn.fileFormat,
       jsn.workSheetName,
       jsn.email,
       jsn.fileReferenceId,
       jsn.arrivalMethod,
       jsn.notes,
       jsn.errorMessage,
       jsn.warnings
FROM CapsPay.Payroll_Input pin
    CROSS APPLY
    OPENJSON(pin.Payroll_Input)
    WITH
    (
        projectId INT '$.projectId',
        source NVARCHAR(200) '$.source',
        batchType VARCHAR(100) '$.batchType',
        isInternalUse BIT '$.isInternalUse',
        updateUser INT '$.updateUser',
        arrivalDate DATE '$.arrivalDate',
        isCopyCommand BIT '$.isCopyCommand',
        payrollSource VARCHAR(100) '$.payrollSource',
        arrivalTime TIME '$.arrivalTime',
        createdUser INT '$.createdUser',
        firstEarnedDate DATE '$.firstEarnedDate',
        lastEarnedDate DATE '$.lastEarnedDate',
        FILENAME VARCHAR(100) '$.FILENAME',
        fileFormat VARCHAR(100) '$.fileFormat',
        workSheetName VARCHAR(100) '$.workSheetName',
        email VARCHAR(200) '$.email',
        fileReferenceId VARCHAR(100) '$.fileReferenceId',
        arrivalMethod NVARCHAR(100) '$.arrivalMethod',
        notes VARCHAR(200) '$.notes',
        errorMessage VARCHAR(200) '$.errorMessage',
        warnings VARCHAR(200) '$.warnings'
    ) jsn
  WHERE
                pin.Payroll_Input_Source = 'excelimports'
                AND pin.Payroll_Input_Type = 'createbatch'
                AND pin.Is_Deleted = 0
                AND
                    (
                        @Createdon_Start IS NULL
                        OR (pin.Created_On
                BETWEEN @Createdon_Start AND @Createdon_End
                           )
                    )
                AND
                    (
                        @Createdon_End IS NULL
                        OR (pin.Created_On
                BETWEEN @Createdon_Start AND @Createdon_End
                           )
                    )
                
                AND
                    (
                        @Package_Tracking_Id IS NULL
                        OR (pin.Package_Tracking_Id = @Package_Tracking_Id)
                    )
               
                AND
                    (
                        @Child_Package_Tracking_Id IS NULL
                        OR (pin.Child_Package_Tracking_Id = @Child_Package_Tracking_Id)
                    )
               
	   
   SELECT
                jsn.batchId,
                jsn.source,
                jsn.packageTrackingId,
                jsn.externalReferenceId,
                jsn.updateUser,
                jsn.employeeType,
                jsn.firstName,
                jsn.middleName,
                jsn.lastName,
                jsn.eorEmployeeId,
                jsn.ssn,
                jsn.last4SSN,
                jsn.clientAlternativeId,
                jsn.estimatedGross,
                jsn.taxFrequency,
                jsn.notes,
                jsn.taxId,
                jsn.payAmount,
                jsn.taxId,
                jsn.payAmount,
                wrn.*,
                err.*,
                tcd.*,
                tcderrors.*,
                tcdwrn.*
            FROM
                CapsPay.Payroll_Input pin
                CROSS APPLY
                OPENJSON(pin.Payroll_Input)
                    WITH
                        (
                            batchId INT '$.batchId',
                            source VARCHAR(100) '$.source',
                            packageTrackingId VARCHAR(100) '$.packageTrackingId',
                            externalReferenceId VARCHAR(100) '$.externalReferenceId',
                            updateUser INT '$.updateUser',
                            employeeType VARCHAR(100) '$.employeeType',
                            firstName VARCHAR(100) '$.firstName',
                            middleName VARCHAR(100) '$.middleName',
                            lastName VARCHAR(100) '$.lastName',
                            eorEmployeeId BIGINT '$.eorEmployeeId',
                            ssn VARCHAR(100) '$.ssn',
                            last4SSN INT '$.last4SSN',
                            clientAlternativeId INT '$.clientAlternativeId',
                            estimatedGross DECIMAL(18, 6) '$.estimatedGross',
                            taxFrequency CHAR '$.taxFrequency',
                            notes VARCHAR(100) '$.notes',
                            taxId INT '$.taxId',
                            payAmount DECIMAL(18, 6) '$.payAmount',
                            warnings NVARCHAR(MAX) '$.warnings' AS JSON,
                            errors NVARCHAR(MAX) '$.errors' AS JSON,
                            timecardDayItems NVARCHAR(MAX) '$.timecardDayItems' AS JSON
                        )             jsn
                OUTER APPLY
                OPENJSON(warnings)
                    WITH
                        (
                            message VARCHAR(200) '$.message',
                            type VARCHAR(50) '$.type',
                            fieldName VARCHAR(200) '$.fieldName',
                            isMappingError BIT '$.isMappingError',
                            isResolved BIT '$.isResolved',
                            sourceId BIGINT '$.sourceId',
                            importErrorId BIGINT '$.importErrorId',
                            isImportError BIT '$.isImportError',
                            severity CHAR '$.severity',
                            updateUser INT '$.updateUser'
                        ) wrn
                OUTER APPLY
                OPENJSON(errors)
                    WITH
                        (
                            message VARCHAR(200) '$.message',
                            type VARCHAR(50) '$.type',
                            fieldName VARCHAR(200) '$.fieldName',
                            isMappingError BIT '$.isMappingError',
                            isResolved BIT '$.isResolved',
                            sourceId BIGINT '$.sourceId',
                            importErrorId BIGINT '$.importErrorId',
                            isImportError BIT '$.isImportError',
                            severity CHAR '$.severity',
                            updateUser CHAR '$.updateUser'
                        ) err
                OUTER APPLY
                OPENJSON(timecardDayItems)
                    WITH
                        (
                            workStartDate DATE '$.workStartDate',
                            workEndDate VARCHAR(100) '$.workEndDate',
                            projectLocationCode VARCHAR(100) '$.projectLocationCode',
                            projectLocationZipCode INT '$.projectLocationZipCode',
                            projectLocationId INT '$.projectLocationId',
                            contractId INT '$.contractId',
                            contractUnionId INT '$.contractUnionId',
                            contractUnionScheduleId INT '$.contractUnionScheduleId',
                            contractUnionScheduleOccupationId INT '$.contractUnionScheduleOccupationId',
                            occupationCode VARCHAR(100) '$.occupationCode',
                            occupationDescription VARCHAR(200) '$.occupationDescription',
                            costCode VARCHAR(100) '$.costCode',
                            costCodeDescription VARCHAR(100) '$.costCodeDescription',
                            rate DECIMAL(18, 6) '$.rate',
                            payTypeUnits DECIMAL(18,6) '$.payTypeUnits',
                            payTypeId INT '$.payTypeId',
                            payTypeCode VARCHAR(100) '$.payTypeCode',
                            payTypeCodeDescription VARCHAR(200) '$.payTypeCodeDescription',
                            payType VARCHAR(50) '$.payType',
                            notes VARCHAR(200) '$.notes',
                            payAmount DECIMAL '$.payAmount',
                            warnings NVARCHAR(MAX) '$.warnings' AS JSON,
                            errors NVARCHAR(MAX) '$.errors' AS JSON
                        ) tcd
                OUTER APPLY
                OPENJSON(tcd.errors)
                    WITH
                        (
                            message VARCHAR(200) '$.message',
                            type VARCHAR(50) '$.type',
                            fieldName VARCHAR(200) '$.fieldName',
                            isMappingError BIT '$.isMappingError',
                            isResolved BIT '$.isResolved',
                            sourceId BIGINT '$.sourceId',
                            importErrorId BIGINT '$.importErrorId',
                            isImportError BIT '$.isImportError',
                            severity CHAR '$.severity',
                            updateUser INT '$.updateUser'
                        ) tcderrors
                OUTER APPLY
                OPENJSON(tcd.warnings)
                    WITH
                        (
                            message VARCHAR(200) '$.message',
                            type VARCHAR(50) '$.type',
                            fieldName VARCHAR(200) '$.fieldName',
                            isMappingError BIT '$.isMappingError',
                            isResolved BIT '$.isResolved',
                            sourceId BIGINT '$.sourceId',
                            importErrorId BIGINT '$.importErrorId',
                            isImportError BIT '$.isImportError',
                            severity CHAR '$.severity',
                            updateUser INT '$.updateUser'
                        ) tcdwrn
            WHERE
                pin.Payroll_Input_Source = 'excelimports'
                AND pin.Payroll_Input_Type = 'ImportHourTimecardAPI'
                AND pin.Is_Deleted = 0
                AND
                    (
                        @Createdon_Start IS NULL
                        OR (pin.Created_On
                BETWEEN @Createdon_Start AND @Createdon_End
                           )
                    )
                AND
                    (
                        @Createdon_End IS NULL
                        OR (pin.Created_On
                BETWEEN @Createdon_Start AND @Createdon_End
                           )
                    )
                
                AND
                    (
                        @Package_Tracking_Id IS NULL
                        OR (pin.Package_Tracking_Id = @Package_Tracking_Id)
                    )
               
                AND
                    (
                        @Child_Package_Tracking_Id IS NULL
                        OR (pin.Child_Package_Tracking_Id = @Child_Package_Tracking_Id)
                    )
               
           
        END;


GO