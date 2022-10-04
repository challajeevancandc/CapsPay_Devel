UPDATE
    CapsPay.Sys_Security_Securable
SET
    Securable_Name = 'EorEmployeeAllowFirstLastNameSSNLock',
    [Description] = 'Changing Eor Employee Firstname,Lastname and SSN Lock'
WHERE
    Securable_Name = 'EorEmployeeAllowFirstLastName';