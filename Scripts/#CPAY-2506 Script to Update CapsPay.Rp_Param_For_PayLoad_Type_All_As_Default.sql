UPDATE
    CapsPay.Rp_Param
SET
    Source_Sql = 'SELECT sourceDisplayValue,sourceReportValue FROM 
		(SELECT ''All'' AS sourceDisplayValue, 1 AS sourceReportValue
		UNION SELECT ''I9'', 2
		UNION SELECT ''W4'', 3
		UNION SELECT ''W9'', 4
		UNION SELECT ''DD'', 5		) tmp
		ORDER BY tmp.sourceReportValue'
WHERE
    Param_Name = 'pPayLoadType'
    AND Param_Prompt = 'Payload Type';

UPDATE
    CapsPay.Rp_Param
SET
    Default_Sql = 'SELECT sourceDisplayValue,sourceReportValue FROM (SELECT ''All'' AS sourceDisplayValue, 1 AS sourceReportValue) tmp ORDER BY tmp.sourceReportValue'
WHERE
    Param_Name = 'pPayLoadType'
    AND Param_Prompt = 'Payload Type';

