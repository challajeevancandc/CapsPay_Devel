package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.PreInvoiceAuditDto;

public interface PreInvoiceAuditService {
	
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception;

}
