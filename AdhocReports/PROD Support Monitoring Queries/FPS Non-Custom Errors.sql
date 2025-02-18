SET NOCOUNT ON;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;
GO


SELECT
    CASE
        WHEN pinp.Payroll_Input_Type = 'CreateBatch'
            THEN
            1.1
        WHEN pinp.Payroll_Input_Type = 'UpdateBatch'
            THEN
            1.2
        WHEN pinp.Payroll_Input_Type = 'DeleteBatch'
            THEN
            1.3
        WHEN pinp.Payroll_Input_Type = 'SaveTimecard'
            THEN
            2.1
        WHEN pinp.Payroll_Input_Type = 'MoveTimecard'
            THEN
            2.2
        WHEN pinp.Payroll_Input_Type = 'updateTimecard'
            THEN
            2.3
        WHEN pinp.Payroll_Input_Type = 'DeleteTimecard'
            THEN
            2.4
        WHEN pinp.Payroll_Input_Type = 'ComputeTimecard'
            THEN
            2.5
        WHEN pinp.Payroll_Input_Type = 'CreateProject'
            THEN
            3.1
        WHEN pinp.Payroll_Input_Type = 'UpdateProject'
            THEN
            3.2
        WHEN pinp.Payroll_Input_Type = 'DeleteProject'
            THEN
            3.3
        WHEN pinp.Payroll_Input_Type = 'CreateProjectLocation'
            THEN
            4.1
        WHEN pinp.Payroll_Input_Type = 'ProjectCoordinator'
            THEN
            5.1
        WHEN pinp.Payroll_Input_Type = 'DraftEmployee'
            THEN
            6.1
        WHEN pinp.Payroll_Input_Type = 'updateBatchStatusByBatchId'
            THEN
            7.1
        ELSE
            99
    END      AS SNO,
    pinp.Payroll_Input_Type,
    CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END      AS errorType,
    COUNT(*) AS errorsCount
FROM
    CapsPay.Payroll_Input pinp
WHERE
    pinp.Payroll_Input_Source = 'capspayone'
    AND pinp.Is_Deleted = 0
    AND pinp.Exception IS NOT NULL
	AND CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END!='Custom Validation'
GROUP BY
    pinp.Payroll_Input_Type,
    CASE
        WHEN pinp.Payroll_Input_Type = 'CreateBatch'
            THEN
            1.1
        WHEN pinp.Payroll_Input_Type = 'UpdateBatch'
            THEN
            1.2
        WHEN pinp.Payroll_Input_Type = 'DeleteBatch'
            THEN
            1.3
        WHEN pinp.Payroll_Input_Type = 'SaveTimecard'
            THEN
            2.1
        WHEN pinp.Payroll_Input_Type = 'MoveTimecard'
            THEN
            2.2
        WHEN pinp.Payroll_Input_Type = 'updateTimecard'
            THEN
            2.3
        WHEN pinp.Payroll_Input_Type = 'DeleteTimecard'
            THEN
            2.4
        WHEN pinp.Payroll_Input_Type = 'ComputeTimecard'
            THEN
            2.5
        WHEN pinp.Payroll_Input_Type = 'CreateProject'
            THEN
            3.1
        WHEN pinp.Payroll_Input_Type = 'UpdateProject'
            THEN
            3.2
        WHEN pinp.Payroll_Input_Type = 'DeleteProject'
            THEN
            3.3
        WHEN pinp.Payroll_Input_Type = 'CreateProjectLocation'
            THEN
            4.1
        WHEN pinp.Payroll_Input_Type = 'ProjectCoordinator'
            THEN
            5.1
        WHEN pinp.Payroll_Input_Type = 'DraftEmployee'
            THEN
            6.1
        WHEN pinp.Payroll_Input_Type = 'updateBatchStatusByBatchId'
            THEN
            7.1
        ELSE
            99
    END,
    CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END
ORDER BY
    SNO,
    errorType;

GO

SELECT
    CASE
        WHEN pinp.Payroll_Input_Type = 'CreateBatch'
            THEN
            1.1
        WHEN pinp.Payroll_Input_Type = 'UpdateBatch'
            THEN
            1.2
        WHEN pinp.Payroll_Input_Type = 'DeleteBatch'
            THEN
            1.3
        WHEN pinp.Payroll_Input_Type = 'SaveTimecard'
            THEN
            2.1
        WHEN pinp.Payroll_Input_Type = 'MoveTimecard'
            THEN
            2.2
        WHEN pinp.Payroll_Input_Type = 'updateTimecard'
            THEN
            2.3
        WHEN pinp.Payroll_Input_Type = 'DeleteTimecard'
            THEN
            2.4
        WHEN pinp.Payroll_Input_Type = 'ComputeTimecard'
            THEN
            2.5
        WHEN pinp.Payroll_Input_Type = 'CreateProject'
            THEN
            3.1
        WHEN pinp.Payroll_Input_Type = 'UpdateProject'
            THEN
            3.2
        WHEN pinp.Payroll_Input_Type = 'DeleteProject'
            THEN
            3.3
        WHEN pinp.Payroll_Input_Type = 'CreateProjectLocation'
            THEN
            4.1
        WHEN pinp.Payroll_Input_Type = 'ProjectCoordinator'
            THEN
            5.1
        WHEN pinp.Payroll_Input_Type = 'DraftEmployee'
            THEN
            6.1
        WHEN pinp.Payroll_Input_Type = 'updateBatchStatusByBatchId'
            THEN
            7.1
        ELSE
            99
    END      AS SNO,
    pinp.Payroll_Input_Type,
    CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END      AS errorType,
	pinp.Payroll_Input,
	pinp.Exception,
    COUNT(*) AS errorsCount
FROM
    CapsPay.Payroll_Input pinp
WHERE
    pinp.Payroll_Input_Source = 'capspayone'
    AND pinp.Is_Deleted = 0
    AND pinp.Exception IS NOT NULL
	AND CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END!='Custom Validation'
GROUP BY
    pinp.Payroll_Input_Type,
    CASE
        WHEN pinp.Payroll_Input_Type = 'CreateBatch'
            THEN
            1.1
        WHEN pinp.Payroll_Input_Type = 'UpdateBatch'
            THEN
            1.2
        WHEN pinp.Payroll_Input_Type = 'DeleteBatch'
            THEN
            1.3
        WHEN pinp.Payroll_Input_Type = 'SaveTimecard'
            THEN
            2.1
        WHEN pinp.Payroll_Input_Type = 'MoveTimecard'
            THEN
            2.2
        WHEN pinp.Payroll_Input_Type = 'updateTimecard'
            THEN
            2.3
        WHEN pinp.Payroll_Input_Type = 'DeleteTimecard'
            THEN
            2.4
        WHEN pinp.Payroll_Input_Type = 'ComputeTimecard'
            THEN
            2.5
        WHEN pinp.Payroll_Input_Type = 'CreateProject'
            THEN
            3.1
        WHEN pinp.Payroll_Input_Type = 'UpdateProject'
            THEN
            3.2
        WHEN pinp.Payroll_Input_Type = 'DeleteProject'
            THEN
            3.3
        WHEN pinp.Payroll_Input_Type = 'CreateProjectLocation'
            THEN
            4.1
        WHEN pinp.Payroll_Input_Type = 'ProjectCoordinator'
            THEN
            5.1
        WHEN pinp.Payroll_Input_Type = 'DraftEmployee'
            THEN
            6.1
        WHEN pinp.Payroll_Input_Type = 'updateBatchStatusByBatchId'
            THEN
            7.1
        ELSE
            99
    END,
    CASE
        WHEN
            (
                pinp.Exception LIKE '%invalid project location%'
                OR pinp.Exception LIKE '%invalid project%'
                OR pinp.Exception LIKE '%work start date should only be%'
                OR pinp.Exception LIKE '%batch not found%'
                OR pinp.Exception LIKE '%batch is in use%'
                OR pinp.Exception LIKE '%The source batch does not contain all the timecards%'
                OR pinp.Exception LIKE '%You must enter a Crew Call Time on the Batch screen if there is NDB%'
                OR pinp.Exception LIKE '%Location is used in batch%'
                OR pinp.Exception LIKE '%of timecard is not matching%'
                OR pinp.Exception LIKE '%invalid ssn%'
                OR pinp.Exception LIKE '%invalid ''ssn''%'
                OR pinp.Exception LIKE '%''SSN'' should not contain%'
                OR pinp.Exception LIKE '%employeeTypeId is invalid/not existing%'
                OR pinp.Exception LIKE '%There are timecards with zero gross, please compute before submit batch to CAPS.%'
                OR pinp.Exception LIKE '%No timecard found under this batch, please save and compute timecard before submit to CAPS.%'
                OR pinp.Exception LIKE '%Job number cannot be duplicated%'
                OR pinp.Exception LIKE '%Client is Inactive%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Invalid User%'
                OR pinp.Exception LIKE '%Cannot delete project - it is in use%'
                OR pinp.Exception LIKE '%Invalid Client User%'
                OR pinp.Exception LIKE '%Only 4 Project Locations are allowed%'
                OR pinp.Exception LIKE '%is invalid or User is not authorised to create Project%'
                OR pinp.Exception LIKE '%Cannot create project%'
                OR pinp.Exception LIKE '%Location already exists%'
                OR pinp.Exception LIKE '%Zip cannot exceed 5 characters%'
                OR pinp.Exception LIKE '%Zip code cannot be duplicated. Please select another zip code%'
                OR pinp.Exception LIKE '%Job Number can not accept these special characters%'
                OR pinp.Exception LIKE '%Address Validation error:%'
            )
            THEN
            'Custom Validation'
        WHEN pinp.Exception LIKE '%was deadlocked on lock%'
            THEN
            'DeadLock'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%java.sql.DataTruncation%'
            THEN
            'Data Truncation'
        WHEN pinp.Exception LIKE '%Connection has already been closed%'
            THEN
            'Connection has already been closed'
        WHEN pinp.Exception LIKE '%failed on system-versioned table%'
            THEN
            'failed on system-versioned table'
		WHEN pinp.Exception LIKE '%UnexpectedRollbackException: Transaction silently rolled back%'
		THEN 'Transaction rollback'
        ELSE
            'Miscellaneous'
    END,pinp.Payroll_Input,
	pinp.Exception
ORDER BY
    SNO,
    errorType;

GO