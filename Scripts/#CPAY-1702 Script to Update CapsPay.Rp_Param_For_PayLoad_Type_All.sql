UPDATE
    CapsPay.Rp_Param
SET
    Source_Sql = 'SELECT sourceDisplayValue,sourceReportValue FROM 
		(SELECT ''I9'' AS sourceDisplayValue, 1 AS sourceReportValue
		UNION SELECT ''W4'', 2
		UNION SELECT ''W9'', 3
		UNION SELECT ''DD'', 4
		UNION SELECT ''All'', 5		) tmp
		ORDER BY tmp.sourceReportValue'
WHERE
    Param_Name = 'pPayLoadType'
    AND Param_Prompt = 'Payload Type';


