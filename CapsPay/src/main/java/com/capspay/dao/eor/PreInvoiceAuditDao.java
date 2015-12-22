package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.PreInvoiceAuditDto;

public interface PreInvoiceAuditDao {
	
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit);
	
	

}
