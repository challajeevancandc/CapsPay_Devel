package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.PreInvoiceAuditDto;

public interface InvoiceDao {

	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit);
	
	public Integer unFinalizeInvoice(Integer invoiceGroupId , Integer userId, Integer procedureReturnCode, Integer isExecutivePay);
}
