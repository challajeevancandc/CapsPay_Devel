package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;

public interface PreInvoiceAuditDao {
	
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus);
	
	public Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId);
	
	public Integer unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode);
	
	public Integer finalizeInvoiceGroup(Long invoiceGroupId, Integer updateUser,Integer procedureReturnCode);
	
	public List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId);
	
	public List<NoteDto> getInvoiceNotes(Long invoiceGroupId);
	
	public Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchStatus, String invoiceGroupStatus);

}
