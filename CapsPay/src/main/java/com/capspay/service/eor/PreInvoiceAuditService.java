package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;

public interface PreInvoiceAuditService {
	
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus) throws Exception;
	
	public Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception;
	
	public PreInvoiceAuditDto updateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode, String process) throws Exception;
	
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception;
	
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception;
	
	public Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus);
}
