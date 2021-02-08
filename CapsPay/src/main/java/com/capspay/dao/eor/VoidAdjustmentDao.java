package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.dto.timecard.TimecardHeaderDto;

public interface VoidAdjustmentDao {

	public List<VoidAdjustmentDto> getVoidAdjustmentList(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks, Integer startIndex, Integer pageSize);
	
	public String performWageMove(String paySheetId, Integer userId, String adjustmentType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns);
	
	public String performWrongEmployee(Long batchId, String paySheetId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isForceGarnishmentsRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isNetReturned, String voidType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns, Integer isPensionAdjustment, String adjustmentReason);
	
	public String performReissueCheck(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, String adjustmentReason);
	
	public List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId);
	
	public Integer getVoidAdjustmentListTotalCount(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks);

	public String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, String adjustmentReason);
	
	public String performCreditDebitAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, Integer isDoNotReCalculateEmployerTaxes, Integer isDoNotReCalculateEmployeeTaxes, Integer isDoNotReCalculateWorkersComp, Integer isDoNotReCalculateHandlingFees, String adjustmentReason);
	
	public List<TimecardHeaderDto> getPositiveTimecardsByBatch(Long batchId);
	
	public String validatePensionAdjustments(Long batchId, Integer isPensionAdjustment);
	
}
