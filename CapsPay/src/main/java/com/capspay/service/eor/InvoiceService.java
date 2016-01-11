package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.eor.PreInvoiceAuditDto;

public interface InvoiceService {
	
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception;
	
	public Integer unFinalizeInvoice(Integer invoiceGroupId , Integer userId, Integer procedureReturnCode, Integer isExecutivePay) throws Exception;
	
	public Integer updateInvoiceGroupOnHold(String invoiceGroups, Integer isOnHold) throws Exception;
	
	public Integer getInvoiceListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit);
	
}
