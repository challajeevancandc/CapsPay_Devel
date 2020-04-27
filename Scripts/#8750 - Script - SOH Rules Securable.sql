IF NOT EXISTS (SELECT 1
               FROM   CapsPay.Sys_Security_Securable
               WHERE  securable_name IN ('HgRuleSpreadOfHours', 'HgRuleSpreadOfHours_RO'))
  BEGIN
      INSERT INTO CapsPay.Sys_Security_Securable
                  (securable_name,
                   description,
                   is_deleted,
                   update_count,
                   updated_on,
                   updated_by)
      VALUES      ( 'HgRuleSpreadOfHours',-- Securable_Name - varchar(45)
                    'Spread Of Hours Rules',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    0 -- Updated_By - int
      ),
                  ( 'HgRuleSpreadOfHours_RO',-- Securable_Name - varchar(45)
                    'Spread Of Hours Rules **READ ONLY**',-- Description - varchar(255)
                    0,-- Is_Deleted - bit
                    0,-- Update_Count - int
                    GETDATE(),-- Updated_On - datetime
                    0 -- Updated_By - int
      )
  END;



--- URL table data insert
SET IDENTITY_INSERT [CapsPay].[API_URLs] ON

GO
IF NOT EXISTS (SELECT 1
               FROM   [CapsPay].[Api_Urls]
               WHERE  URL IN ('sohRulesAssignmentController/getSOHRuleAssignmentList', 'sohRulesAssignmentController/saveOrUpdateSOHRuleAssignment',
			   'sohRulesController/getSOHRuleList', 'sohRulesController/getSOHRuleEfectiveDateComboList', 'sohRulesController/getSOHRuleHeaderList', 'sohRulesController/saveOrUpdateSOHRule',
			   'sohRulesController/getSOHRulesComboList' ))
BEGIN
    INSERT INTO [CapsPay].[Api_Urls]
                ([api_url_id],
                 [url],
                 [description],
                 [is_deleted],
                 [created_on],
                 [created_by],
                 [updated_on],
                 [updated_by])
    VALUES      (622,
                 'sohRulesAssignmentController/getSOHRuleAssignmentList',
                 'SOH Rule Assignment List',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (623,
                 'sohRulesAssignmentController/saveOrUpdateSOHRuleAssignment',
                 'Save Or Update SOH Rule Assignment',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (624,
                 'sohRulesController/getSOHRuleList',
                 'Get SOH Rule List',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (625,
                 'sohRulesController/getSOHRuleEfectiveDateComboList',
                 'Get SOHRule EfectiveDate ComboList',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (626,
                 'sohRulesController/getSOHRuleHeaderList',
                 'Get SOH Rule Header List',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (627,
                 'sohRulesController/saveOrUpdateSOHRule',
                 'Save Or Update SOHRule',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169),
                (628,
                 'sohRulesController/getSOHRulesComboList',
                 'Get SOHRules ComboList',
                 0,
                 GETDATE(),
                 27169,
                 GETDATE(),
                 27169)
END;

GO

SET IDENTITY_INSERT [CapsPay].[API_URLs] OFF

GO

-- Mapping table data
BEGIN
    -- Read and Write user mapping
    INSERT INTO CapsPay.Sys_Security_Securable_Api_Url
                (api_url_id,
                 sys_security_securable_id,
                 is_deleted,
                 created_on,
                 created_by,
                 updated_on,
                 updated_by)
    VALUES      ( 622,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 623,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 624,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 625,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 626,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 627,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 628,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    )
END;

BEGIN
    -- Read user mapping
    INSERT INTO CapsPay.Sys_Security_Securable_Api_Url
                (api_url_id,
                 sys_security_securable_id,
                 is_deleted,
                 created_on,
                 created_by,
                 updated_on,
                 updated_by)
    VALUES      ( 622,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours_RO'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 624,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours_RO'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 625,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours_RO'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 626,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours_RO'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    ),
                ( 628,-- API_URL_Id - int
                  (SELECT security_securable_id
                   FROM   CapsPay.Sys_Security_Securable
                   WHERE  securable_name = 'HgRuleSpreadOfHours_RO'),-- Sys_Security_Securable_Id - int
                  0,-- Is_Deleted - bit
                  GETDATE(),-- Created_On - datetime
                  27169,-- Created_By - int
                  GETDATE(),-- Updated_On - datetime
                  27169 -- Updated_By - int
    )
END; 
