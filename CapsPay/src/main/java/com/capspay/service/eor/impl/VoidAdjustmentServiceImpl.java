package com.capspay.service.eor.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.service.eor.VoidAdjustmentService;
import com.capspay.utils.ApplicationConstants;

@Transactional
@Service(value = "voidAdjustmentService")
public class VoidAdjustmentServiceImpl implements VoidAdjustmentService {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentServiceImpl.class);
	
	@Autowired
	VoidAdjustmentDao voidAdjustmentDao;

	@Override
	public List<VoidAdjustmentDto> getVoidAdjustmentList(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getVoidAdjustmentList");
		try {
			return this.voidAdjustmentDao.getVoidAdjustmentList(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks, startIndex, pageSize);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Integer getVoidAdjustmentListTotalCount(Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getVoidAdjustmentListTotalCount");
		try {
			return this.voidAdjustmentDao.getVoidAdjustmentListTotalCount(eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public String saveOrUpdateVoidAdjustment(Integer paySheetId, Long newBatchId, Integer userId, String adjustmentType, Integer targetEmployeeId) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> saveOrUpdateVoidAdjustment");
		try {
			return this.voidAdjustmentDao.saveOrUpdateVoidAdjustment(paySheetId, newBatchId, userId, adjustmentType, targetEmployeeId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId) throws Exception {
		logger.info("VoidAdjustmentServiceImpl -> getAdjustmentBatchList");
		try {
			return this.voidAdjustmentDao.getAdjustmentBatchList(projectId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setVoidAdjustmentDao(VoidAdjustmentDao voidAdjustmentDao) {
		this.voidAdjustmentDao = voidAdjustmentDao;
	}

	@Override
	public String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,
			String negativeType, String adjustmentType, Integer isAdjustBilling, Integer adjustEor, Integer isUseOriginalResidentGeoCode,
			Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund,
			Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue,
			Integer isNetReturned, Integer targetEorEmployeeId, String targetSsn, String voidType, String batchNotes, String customerNotes) throws Exception {
		if (customerNotes.equals(ApplicationConstants.EMPTY_STRING)) {
			customerNotes = null;
		}
		if (isCheckReissue == 1) {
			return voidAdjustmentDao.performReissueCheck(paySheetIds, batchId, userId, isNegativeOnly,
					negativeType, adjustmentType, isAdjustBilling, adjustEor, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSsn, voidType, batchNotes, customerNotes);
		} else if ("CUSTOMER_VOID".equalsIgnoreCase(adjustmentType)) {
			return voidAdjustmentDao.performVoidAdjustment(paySheetIds, batchId, userId, isNegativeOnly,
					negativeType, adjustmentType, isAdjustBilling, adjustEor, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSsn, voidType, batchNotes, customerNotes);
		} else if ("CREDIT_DEBIT".equalsIgnoreCase(adjustmentType)) {
			return voidAdjustmentDao.performCreditDebitAdjustment(paySheetIds, batchId, userId, 1,
					negativeType, adjustmentType, isAdjustBilling, adjustEor, isUseOriginalResidentGeoCode, isUseOriginalFederalStateW4,
					isRefundOriginalFees, isForceMtfRefund, isReduceFwtToAvoidRecoup, isReduceSwtToAvoidRecoup,
					isCheckReissue, isNetReturned, targetEorEmployeeId, targetSsn, voidType, batchNotes, customerNotes);
		} else if ("WRONG_EMPLOYEE".equalsIgnoreCase(adjustmentType)) {
			return "Success";
		} else if ("WAGE_MOVE".equalsIgnoreCase(adjustmentType)) {
			return "Success";
		}
		return "Error";
	}

	
}
