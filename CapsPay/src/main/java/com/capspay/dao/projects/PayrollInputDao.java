package com.capspay.dao.projects;

import com.capspay.model.projects.PayrollInput;

public interface PayrollInputDao {
	
	PayrollInput saveOrUpdatePayrollInput(PayrollInput payrollInput, Integer userId);
	
	PayrollInput getDetailsByTrackingId(String packageTrackingId);

}
