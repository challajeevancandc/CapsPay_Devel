package com.capspay.service.gtn;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.gtn.BankCheckNumberDto;
import com.capspay.dto.gtn.GtnBatchInfoDto;
import com.capspay.dto.gtn.GtnDeductionDto;
import com.capspay.dto.gtn.GtnEmployeePaymentDto;
import com.capspay.dto.gtn.GtnGarnishmentCreditDto;
import com.capspay.dto.gtn.GtnGarnishmentRecoupDto;
import com.capspay.dto.gtn.GtnInvoiceGroupTotalsDto;
import com.capspay.dto.gtn.GtnPaymentTaxDto;
import com.capspay.dto.gtn.GtnPsDeductionDto;
import com.capspay.dto.gtn.MtdLocalTaxLimitData;
import com.capspay.dto.gtn.PostGtnDto;
import com.capspay.dto.gtn.PrintJobDto;
import com.capspay.model.gtn.InvoiceGroupTotals;
import com.capspay.model.gtn.InvoiceMessage;

public interface GtnService {

	Object gtnBillingService = null;

	void updateTimecardsWithPaySheetId(Long invoiceGroupId, Integer updateUser, PreInvoiceAuditDto preInvoiceAuditDto) throws Exception;

	void deleteFeesTaxesByInvg(Long invoiceGroupId, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	Map<Integer, List<GtnDeductionDto>> calculateGtnDeductions(Long invoiceGroupId, Integer updateUser, String payDate, PreInvoiceAuditDto invGrpDetails) throws Exception;

	int runPreGtnByInvoiceGroupId(Long invoiceGroupId, Integer updateUser, int isFinalized, PreInvoiceAuditDto invGrpDetails);

	boolean calculatedWorkersComp(Integer eorId, Long invoiceGroupId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	void updateTaxIdsByInvoiceGroup(Long invoiceGroupId, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	PostGtnDto runPostGtnByInvoiceGroupId(PostGtnDto postGtnDto, PreInvoiceAuditDto invGrpDetails) throws Exception;

	void deleteInvoiceMessage(Long invoiceGroupId) throws Exception;

	GtnBatchInfoDto getBatchInfo(Long batchId)throws Exception;

	void createPaySheetsByInvoiceGroup(Long invoiceGroupId, Integer updateUser, String payDate) throws Exception;
	
	void createPaySheetsW4StateByInvoiceGroup(Long invoiceGroupId, Integer updateUser, String payDate) throws Exception;

	void updateInvoiceGroupStatus(Long invoiceGroupId, Integer updateUser, String payDate, String status, int isFinalized) throws Exception;

	boolean processFeeOnTaxes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean processFeesOnWComp(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean processFeeOnGross(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean processFeeOnFringes(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean processBatchLevelFee(Long invoiceGroupId, Integer clientId, Integer eorId, String payDate, Integer updateUser) throws Exception;

	GtnBatchInfoDto createInvoiceGroup(Long batchId, Integer updateUser, String payDate) throws Exception;

	GtnBatchInfoDto createInvoiceGroupForConsolidatedBatches(List<Long> batchIdList, String invoiceDate, Integer isOneInvoicePerBatch, Integer updateUser) throws Exception;

	void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) throws Exception;

	void saveEmployeeCheck(List<GtnEmployeePaymentDto> employeeChecks) throws Exception;

	void updatePaySheetNet(Long paySheetId, BigDecimal netAmount, int updateUser) throws Exception;

	PostGtnDto runProrateBillingProcess(PostGtnDto postGtnDto, PreInvoiceAuditDto invGrpDetails) throws Exception;

	void deleteEmployeeCheckPayments(Long invoiceGroupId) throws Exception;
	
	void saveOrUpdateMinorTrustFunds(Long invoiceGroupId, String payDate, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean calculatedEorTaxes(Integer eorId, Long invoiceGroupId, String payDate,
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	boolean calculatedBillingTaxes(Integer eorId, Long invoiceGroupId, String payDate,
			Map<Integer, List<GtnDeductionDto>> deductionList, Map<String, MtdLocalTaxLimitData> mtdLocalTaxLimitData, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;

	String reIssueChecks(Long invoiceGroupId, String payDate, Integer updateUser);

	Map<String, MtdLocalTaxLimitData> getMtdLocalTaxLimitList();

	void createNegativesForAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception;

	void processInvoiceGroupAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception;

	String getAdjustmentType(Long invoiceGroupId);

	void updatePaySheetZeroNetDeduction(Long paySheetId, BigDecimal amount) throws Exception;
	
	void updatePsEorTaxes(List<GtnPaymentTaxDto> modifiedTaxes);

	void processGarnishments(Long invoiceGroupId, List<GtnPsDeductionDto> employeeGarnishments) throws Exception;
	
	void processGarnishmentCredits(Long invoiceGroupId, List<GtnGarnishmentCreditDto> employeeGarnishmentCredits) throws Exception;

	void processVoidAdjustments(Long invoiceGroupId, Integer updateUser, String voidType, int isNetReturned);

	BankCheckNumberDto lockBankCheckNumber(PrintJobDto printJob);

	void saveInvoiceLog(Long invoiceGroupId, Integer updateUser, String processType, PreInvoiceAuditDto preInvoiceAuditDto);

	BankCheckNumberDto assignCheckNumbers(BankCheckNumberDto checkNumberDto) throws Exception;

	int unLockBankCheckNumber(BankCheckNumberDto checkNumberDto) throws Exception;

	int updateBankNextCheckNumber(BankCheckNumberDto checkNumberDto);

	void updateOffsettingDeductions(List<GtnGarnishmentRecoupDto> deductions);

	GtnBatchInfoDto getBatchInfoByBatchIds(List<Long> batchIds) throws Exception;

	void deletePsPaymentsByPaySheetId(Long paySheetId) throws Exception;
	
	void updateFirstPreInvoicedDateByInvoiceGroupId(Long invoiceGroupId) throws Exception;
	
	String processPensionAdjustments(Long invoiceGroupId, String payDate, Integer updateUser) throws Exception;
	
	String getPreviousInvoicePayDate(Long batchId) throws Exception;
	
	void createPositivesForCustomCreditDebitAdjustments(Long invoiceGroupId, Integer updateUser) throws Exception;
	
	int updateInvoiceGroupPayDate(final Long invoiceGroupId, final String payDate, Integer updateUser) throws Exception;
	
	void taxReliefInsert(Long invoiceGroupId, Integer updateUser) throws Exception;

	PreInvoiceAuditDto getInvoiceGroupDetails(Long invoiceGroupId);
	
	Integer updateInvoiceTotalByInvoiceGroup(Long invoiceGroupId, Integer updateUser, PreInvoiceAuditDto invGrpDetails) throws Exception;
	
	List<GtnInvoiceGroupTotalsDto> getInvoiceGroupTotalsByReport(Long invoiceGroupId, Integer updateUser) throws Exception;
	
	public List<InvoiceGroupTotals> saveInvoiceGroupTotalsService(List<GtnInvoiceGroupTotalsDto> invoiceGroupTotalsList)throws Exception;
	
	void calculateHandlingFeeByTimecard(Long invoiceGroupId) throws Exception;

	List<String> gtnCheckNetCalcError(Long invoiceGroupId, Long eorId);

	void saveInvoiceMessage(InvoiceMessage invoiceMessage);

    boolean checkForNetCalError(Long invoiceGroupId, Long eorId, Integer userId) throws Exception;
	void vacationAccrualCalculation(PostGtnDto postGtnDto, PreInvoiceAuditDto invGrpDetails);

	void updateTimecardHeaderTotals(Long timecardHeaderId)throws Exception;

	boolean calculateChicagoSickTime(Long invoiceGroupId, Integer updateBy, PreInvoiceAuditDto invGrpDetails);

	boolean calculateWestHollywoodSickTime(Long invoiceGroupId, Integer updateBy, PreInvoiceAuditDto invGrpDetails);

	boolean calculateRegularSickTime(Long invoiceGroupId, Integer updateBy, PreInvoiceAuditDto invGrpDetails);

	boolean calculateGeneralRegularSickTime(Long invoiceGroupId, Integer updateBy, PreInvoiceAuditDto invGrpDetails);

	boolean calculateGeneralPoolSickTime(Long invoiceGroupId, Integer updateBy, PreInvoiceAuditDto invGrpDetails);

	boolean calculateSFSickTime(long invoiceGroupId, int updateUser, PreInvoiceAuditDto invGrpDetails);
}
