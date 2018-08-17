DECLARE @V_Db_name VARCHAR(100)

SET @V_Db_name = DB_NAME();

IF(@V_Db_name = 'Caps_Pay_Payroll_Dev_Redesign')
  BEGIN
  PRINT 1
      UPDATE CapsPay.Cl_Project
      SET    contact_email = 'Capspay.tech@CastandCrew.com'
      WHERE  is_deleted = 0
	  PRINT 2
      UPDATE CapsPay.Cl_Client
      SET    client_coordinator_email = 'Capspay.tech@CastandCrew.com'
      WHERE  is_deleted = 0
	  PRINT 3
      UPDATE CapsPay.Sys_Security_User
      SET    email = NULL
      WHERE  is_deleted = 0
             AND user_id NOT IN ('pdevi', 'apuppala', 'svangara', 'pchollangi',
                                 'ckanchi', 'sasealu', 'vnooli', 'lparasa',
                                 'panasani', 'DPERERA', 'RTRAN', 'ALOBDELL',
                                 'SHOWARD', 'VDEROLA')
  END
ELSE IF (@V_Db_name = 'Caps_Pay_Payroll_TEST'
     OR @V_Db_name = 'Caps_Pay_Payroll_STAGE'
     OR @V_Db_name = 'Caps_Pay_Payroll_UAT')
  BEGIN
      UPDATE CapsPay.Cl_Project
      SET    contact_email = 'SystemTesters@capspayroll.com'
      WHERE  is_deleted = 0

      UPDATE CapsPay.Cl_Client
      SET    client_coordinator_email = 'SystemTesters@capspayroll.com'
      WHERE  is_deleted = 0

      -- add other users here
      UPDATE CapsPay.Sys_Security_User
      SET    email = NULL
      WHERE  is_deleted = 0
             AND user_id NOT IN ('pdevi', 'apuppala', 'svangara', 'pchollangi',
                                 'ckanchi', 'sasealu', 'vnooli', 'lparasa',
                                 'panasani', 'DPERERA', 'RTRAN', 'ALOBDELL',
                                 'SHOWARD', 'VDEROLA')
  END
