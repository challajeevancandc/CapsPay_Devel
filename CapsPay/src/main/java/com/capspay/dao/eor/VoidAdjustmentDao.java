package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.VoidAdjustmentDto;

public interface VoidAdjustmentDao {

	public List<VoidAdjustmentDto> getVoidAdjustmentList(String ssn ,Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks);
}
