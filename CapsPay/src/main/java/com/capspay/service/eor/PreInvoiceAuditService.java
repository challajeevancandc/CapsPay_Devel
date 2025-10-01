package com.capspay.service.eor;

import java.util.Date;
import java.util.List;

import com.capspay.dto.batch.PreInvoiceAuditUploadRequestDto;
import com.capspay.dto.common.NoteDto;
import com.capspay.dto.batch.DocumentUploadResponseDto;
import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.dto.eor.NetCalcDetailsDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.InvoiceGroupTotals;

public interface PreInvoiceAuditService {
	
	List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer showAutoMode, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType, String status) throws Exception;
	
	Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId) throws Exception;
	
	PreInvoiceAuditDto unconsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode, String process, boolean isAdmin) throws Exception;
	
	List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId) throws Exception;
	
	List<NoteDto> getInvoiceNotes(Long invoiceGroupId) throws Exception;
	
	void updateTimecardGrossDefaults(Long batchId) throws Exception;

	PreInvoiceAuditDto performGtnProcess(Long batchId, Integer updatedUser, int isPensionAdjustment) throws Exception;

	PreInvoiceAuditDto performRerunGtnProcess(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, String batchList, String invoiceList) throws Exception;

	PreInvoiceAuditDto performConsolidateGtnProcess(String batchIds, String invoiceDate, Integer isOneInvoicePerBatch,
			Integer updateUser) throws Exception;

	PreInvoiceAuditDto finalizeInvoiceGroup(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser,
			String payDate) throws Exception;
	
	int getPositiveTimecardsByBatch(Long batchId) throws Exception;


	PreInvoiceAuditDto performGtnProcessToQueue(Long batchId, Integer updateUser, 
			int isPensionAdjustment)
			throws Exception;

	void runAfterGtnProcessFromConsumer(GtnBatchInfoDto batchInfo, PreInvoiceAuditDto result, Integer updateUser)
			throws Exception;

	void runInvoiceFromQueue(Integer clientId, Long invoiceGroupId, Integer eorId, Integer updateUser, String payDate, PreInvoiceAuditDto preInvoiceAuditDto)
			throws Exception;

	PreInvoiceAuditDto performRerunGtnProcessFromQueue(Integer clientId, Long invoiceGroupId, Integer eorId,
			Integer updateUser, String payDate, String batchList, String invoiceList) throws Exception;
	public void updateInvoiceGroup(String invoiceGroupIds , Date date,String approvalStatus, Integer userId, Boolean isAutoMode)throws Exception;

	void updateInvoiceGroupAutoSave(List<PreInvoiceAuditDto> invoiceGroups) throws Exception;

	PreInvoiceAuditDto ProcressPensionBatch(Long batchId, Integer updateUser) throws Exception;
	
	//PreInvoiceAuditDto checkNetCalcError(PreInvoiceAuditDto preInvoiceAuditDto);
	
	public List<InvoiceGroupTotals> saveInvoiceGroupTotals(List<InvoiceGroupTotals> invoiceGroupTotalsList)throws Exception;

	InvoiceGroup saveOrUpdateInvoiceGroup(InvoiceGroup invoiceGroup) throws Exception;

    List<InvoiceGroupStatusDto> checkForFinalizeAndApprovalStatus(List<PreInvoiceAuditDto> invoiceGroupList);

	List<InvoiceGroupStatusDto> checkForPrintCheckStatus(String invoiceGroupIds) throws Exception;

    DocumentUploadResponseDto uploadPreInvoiceAuditDocument(PreInvoiceAuditUploadRequestDto preInvoiceAuditUploadRequestDto) throws Exception;
}
