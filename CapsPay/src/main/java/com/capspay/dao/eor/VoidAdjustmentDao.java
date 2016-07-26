package com.capspay.dao.eor;

import java.util.List;

import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;

public interface VoidAdjustmentDao {

	public List<VoidAdjustmentDto> getVoidAdjustmentList(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks, Integer startIndex, Integer pageSize);
	
	public String saveOrUpdateVoidAdjustment(Integer paySheetId, Long newBatchId, Integer userId, String adjustmentType, Integer targetEmployeeId);
	
	public String performReissueCheck(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,String negativeType, String adjustmentType, Integer isAdjustBilling, Integer adjustEor, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSsn, String voidType, String batchNotes, String customerNotes);
	
	public List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId);
	
	public Integer getVoidAdjustmentListTotalCount(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks);

	public String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isAdjustBilling, Integer adjustEor, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSsn, String voidType, String batchNotes, String customerNotes);
	
	public String performCreditDebitAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isAdjustBilling, Integer adjustEor, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSsn, String voidType, String batchNotes, String customerNotes);

	
}
