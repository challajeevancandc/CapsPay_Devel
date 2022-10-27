DECLARE @sickruleid INT =
        (
            SELECT Rule_Id
            FROM CapsPay.Sick_Time_Accrual_Rule
            WHERE Rule_Name = 'PITTSBURGH SICK TIME'
                  AND Is_Deleted = 0
				  --AND Rule_Id=1
        );
IF NOT EXISTS(SELECT 1 FROM CapsPay.Sick_Time_City_Zip_Code_Mapping WHERE sick_rule_id=@sickruleid)
BEGIN
INSERT INTO CapsPay.Sick_Time_City_Zip_Code_Mapping
(
    [State],
    [City],
    [County],
    [zip_from],
    [zip_to],
    [effective_date],
    [is_deleted],
    [updated_on],
    [updated_by],
    [update_count],
    [sick_rule_id]
)
VALUES
('PA', 'PITTSBURGH', NULL, '15122', '15122', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15201', '15229', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15232', '15239', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15241', '15241', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15243', '15243', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15260', '15260', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15272', '15272', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15275', '15276', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15290', '15290', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid),
('PA', 'PITTSBURGH', NULL, '15295', '15295', '2020-03-15', 0, GETDATE(), 10347, 0, @sickruleid);
END
ELSE
BEGIN
PRINT 'Record already exist'
END



