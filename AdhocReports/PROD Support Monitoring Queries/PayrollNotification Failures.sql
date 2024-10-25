Select *
From capspay.API_Log with (nolock)
where step='PayrollModificationsNotifierImpl'
and msg like 'Exception Message%'
Order by 1 desc



