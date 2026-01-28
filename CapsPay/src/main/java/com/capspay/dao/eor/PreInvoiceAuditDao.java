package com.capspay.dao.eor;

import java.util.Date;
import java.util.List;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.eor.InvoiceGroupStatusDto;
import com.capspay.dto.eor.NetCalcDetailsDto;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.model.gtn.Invoice;
import com.capspay.model.gtn.InvoiceGroup;
import com.capspay.model.gtn.InvoiceGroupTotals;

public interface PreInvoiceAuditDao {

	List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber,
			Long batchId, Integer officeId, Integer showAutoMode, Integer clientId, Integer projectId, Integer loginUserId,
			String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit, String batchType,
			String status);

	Integer updateDueDateOfInvoiceGroup(String payDate, Integer updateUser, Long invoiceGroupId);

	Integer unConsolidateInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode);

	Integer finalizeInvoiceGroup(Long invoiceGroupId, Integer updateUser, Integer procedureReturnCode);

	List<TimeCardMessageDto> getMessagesOrWarnings(Long invoiceGroupId);

	List<NoteDto> getInvoiceNotes(Long invoiceGroupId);

	InvoiceGroup saveOrUpdateInvoiceGroup(InvoiceGroup invoiceGroup);

	Invoice saveOrUpdateInvoice(Invoice invoice);
	
	String getCapsInvoiceSequenceNumber();
	
	String getPaiInvoiceSequenceNumber();
	
	void updateTimecardGrossDefaults(Long batchId);
	
	void createPaySheetsByInvoiceGroup(Long invoiceGroupId, Integer updateUser, String payDate);
	
	void createPaySheetsW4StateByInvoiceGroup(Long invoiceGroupId, Integer updateUser, String payDate);

	int runPreGtnByInvoiceGroupId(Long invoiceGroupId, Integer updateUser, int isFinalized);

	PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto);
	
	PostGtnDto runSplitBillingByInvGroup(PostGtnDto postGtnDto);

	void updateTaxIdsByInvoiceGroup(Long invoiceGroupId, Integer updateUser);
	
	void updateTimecardsWithPaySheetByInvoiceGroup(Long invoiceGroupId, Integer updateUser) throws Exception;

	void deleteInvoiceMessage(Long invoiceGroupId);
	
	void createRecoupDeduction(Long invoiceGroupId, Integer updateUser) throws Exception;
	
	PreInvoiceAuditDto checkFinalizedOrNot(Long invoiceGroupId);

	List<PreInvoiceAuditDto> getInvoiceDataForReport(Long invoiceGroupId) throws Exception;
	
	Integer checkInvoiceGroupLocked(Long invoiceGroupId);
	
	public int updateInvoiceGroup(String invoiceGroupIds, Date checkPrintDate, String approvalStatus, Integer userId, Boolean isAutoMode) throws Exception;
	
	List<PreInvoiceAuditDto> getAutoChecksList(Long invoiceGroupId);

	PreInvoiceAuditDto getInvoiceGroupDetails(Long invoiceGroupId);
	
	Integer getInvoiceGroupFinalizeStatus(String invoiceGroupId);

	Integer getBankIdForOfficeLoc(Integer officeId, Integer eorId, Long invoiceGroupId);
	
	Integer updateInvoiceTotalByInvoiceGroup(Long invoiceGroupId) throws Exception;
	
	NetCalcDetailsDto getNetCalcDetails(Long invoiceGroupId, Integer userId);
	
	void updateNetCalcError(Long invoiceGrpId, int flag);
	
	void updateInvoiceTotalMismatch(Long invoiceGrpId, int flag);

	void netCalcErrorValidation(Long invoiceGroupId, Integer userId);
	
	public List<GtnInvoiceGroupTotalsDto> getInvoiceGroupTotalsByReport(Long invoiceGroupId, Integer updateUser);
	
	public List<InvoiceGroupTotals> saveInvoiceGroupTotals(List<InvoiceGroupTotals> invoiceGroupTotalsList)throws Exception;

	public Integer getInvoiceGroupFinalizeStatusByBatchId(Long batchId) throws Exception;

	List<InvoiceGroupStatusDto> checkForFinalizeAndApprovalStatus(String invoiceGroups);

	Long checkForErroredInvoiceGroup(Long invoiceGroupId) throws Exception;

	void updateYearEndDate(Long invoiceGrpId) throws Exception;
	
	void updateTimecardHeaderTotals(Long timecardHeaderId);

    void calculateChicagoSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn);

	void calculateWestHollywoodSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn);

	void calculateRegularSickTime(long invoiceGroupId, String rerunStartDate, String rerunEndDate, String Nssn);

	void calculateGeneralRegularSickTime(long invoiceGroupId, Date startDate, Date endDate, int eorEmployeeId);

	void calculateGeneralPoolSickTime(long invoiceGroupId, Date startDate, Date endDate, int eorEmployeeId);
}
