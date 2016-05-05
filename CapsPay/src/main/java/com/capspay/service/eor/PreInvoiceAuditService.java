package com.capspay.service.eor;

import java.util.List;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;

public interface PreInvoiceAuditService {
	
	List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) throws Exception;
	
	Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception;
	
	PreInvoiceAuditDto updateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode, String process) throws Exception;
	
	List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception;
	
	List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception;
	
	Integer getPreInvoiceAuditListCount(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status);

	void updateTimecardGrossDefaults(Long batchId) throws Exception;

	PreInvoiceAuditDto performGtnProcess(Long batchId, Integer updatedUser) throws Exception;

	PreInvoiceAuditDto performRerunGtnProcess(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate) throws Exception;

	PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch,
			Integer updateUser) throws Exception;

	GtnBatchInfoDto createInvoiceGroup(Long batchId, Integer updateUser, String payDate) throws Exception;

	PreInvoiceAuditDto finalizeInvoiceGroup(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser,
			String payDate) throws Exception;
}
