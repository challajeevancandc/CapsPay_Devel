package com.capspay.service.eor.impl;

import java.math.BigDecimal;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.service.eor.VoidAdjustmentService;
import com.capspay.service.timecard.FringeService;
import com.capspay.service.timecard.HtgDeductionService;
import com.capspay.utils.ApplicationConstants;

@Transactional
@Service(value = "voidAdjustmentService")
public class VoidAdjustmentServiceImpl implements VoidAdjustmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentServiceImpl.class);
	
	@Autowired
	VoidAdjustmentDao voidAdjustmentDao;
	
	@Autowired
	HtgDeductionService htgDeductionService;
	
	@Autowired
	FringeService fringeService;

	@Override
	public List<VoidAdjustmentDto> getVoidAdjustmentList(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getVoidAdjustmentList");
		try {
			return this.voidAdjustmentDao.getVoidAdjustmentList(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks, startIndex, pageSize);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public Integer getVoidAdjustmentListTotalCount(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getVoidAdjustmentListTotalCount");
		try {
			return this.voidAdjustmentDao.getVoidAdjustmentListTotalCount(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public String performWageMove(String paySheetId, Integer userId, String adjustmentType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> performWageMove");
		try {
			return this.voidAdjustmentDao.performWageMove(paySheetId, userId, adjustmentType, batchNotes, customerNotes, targetEorEmployeeId, targetSns);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public String performWrongEmployee(Long batchId, String paySheetId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isForceGarnishmentsRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isNetReturned, String voidType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSsn, Integer isPensionAdjustment, String adjustmentReason) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> performWrongEmployee");
		try {
			return this.voidAdjustmentDao.performWrongEmployee(batchId, paySheetId, userId, 1, negativeType, adjustmentType, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4, isRefundOriginalFees, isForceMtfRefund, isForceGarnishmentsRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup, isNetReturned, voidType, batchNotes, customerNotes, targetEorEmployeeId, targetSsn, isPensionAdjustment, adjustmentReason);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getAdjustmentBatchList");
		try {
			return this.voidAdjustmentDao.getAdjustmentBatchList(projectId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setVoidAdjustmentDao(VoidAdjustmentDao voidAdjustmentDao) {
		this.voidAdjustmentDao = voidAdjustmentDao;
	}

	@Override
	public String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,
			String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode,
			Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund,
			Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue,
			Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment,
			Integer isDoNotReCalculateEmployerTaxes, Integer isDoNotReCalculateEmployeeTaxes, Integer isDoNotReCalculateWorkersComp, Integer isDoNotReCalculateHandlingFees, String adjustmentReason) throws Exception {
		if (customerNotes.equals(ApplicationConstants.EMPTY_STRING)) {
			customerNotes = null;
		}
		if (isCheckReissue == 1) {
			return voidAdjustmentDao.performReissueCheck(paySheetIds, batchId, userId, isNegativeOnly,
					negativeType, adjustmentType, isForceGarnishmentsRefund, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSns, voidType, batchNotes, customerNotes, isPensionAdjustment, adjustmentReason);
		} else if ("CUSTOMER_VOID".equalsIgnoreCase(adjustmentType)) {
			return voidAdjustmentDao.performVoidAdjustment(paySheetIds, batchId, userId, isNegativeOnly,
					negativeType, adjustmentType, isForceGarnishmentsRefund, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSns, voidType, batchNotes, customerNotes, isPensionAdjustment, adjustmentReason);
		} else if ("CREDIT_DEBIT".equalsIgnoreCase(adjustmentType) || "CUSTOM_CREDIT_DEBIT".equalsIgnoreCase(adjustmentType)) {
			return voidAdjustmentDao.performCreditDebitAdjustment(paySheetIds, batchId, userId, 1,
					negativeType, adjustmentType, isForceGarnishmentsRefund, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSns, voidType, batchNotes, customerNotes, isPensionAdjustment,
					isDoNotReCalculateEmployerTaxes, isDoNotReCalculateEmployeeTaxes, isDoNotReCalculateWorkersComp, isDoNotReCalculateHandlingFees, adjustmentReason);
		} else if ("WRONG_EMPLOYEE".equalsIgnoreCase(adjustmentType)) {
			return "Success";			
		} else if ("WAGE_MOVE".equalsIgnoreCase(adjustmentType)) {
			//usp_adjustment_wage_move_timecards
			
			return "Success";
		}
		return "Error";
	}


	@Override
	public String recalcFringesForPensionAdjustments(List<TimecardHeaderDto> positiveTimecards) {
		logger.info("VoidAdjustmentServiceImpl -> recalcFringesForPensionAdjustments");
		// 1-success, 0- Has Warnings, -1-Errored
		Integer isErrored = 0;
		for (TimecardHeaderDto timecardHeaderDto : positiveTimecards) {
			isErrored = fringeService.calculateTimeCardFringes(timecardHeaderDto.getTimecardHeaderId(), timecardHeaderDto.getUpdateUser(), true, true,null, BigDecimal.ZERO, BigDecimal.ZERO);
			if (isErrored != null && isErrored == -1) {
				return "Error";
			}
		}
		return "Success";
	}

	@Override
	public List<TimecardHeaderDto> getPositiveTimecardsByBatch(Long batchId) throws Exception {
		return voidAdjustmentDao.getPositiveTimecardsByBatch(batchId);
	}

	@Override
	public String validatePensionAdjustments(Long batchId, Integer isPensionAdjustment) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> validatePensionAdjustments");
		return voidAdjustmentDao.validatePensionAdjustments(batchId, isPensionAdjustment);
	}
}
