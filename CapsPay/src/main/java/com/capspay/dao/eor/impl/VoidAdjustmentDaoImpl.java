package com.capspay.dao.eor.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.VoidAdjustmentDao;
import com.capspay.dto.eor.AdjustmentBatchComboDto;
import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.dto.timecard.TimecardHeaderDto;

@Repository
public class VoidAdjustmentDaoImpl implements VoidAdjustmentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<VoidAdjustmentDto> getVoidAdjustmentList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer officeId, Integer bankId, Long invoiceGroupIdFrom, Long invoiceGroupIdTo, Long batchIdFrom, Long batchIdTo, Integer checkNumberFrom, Integer checkNumberTo, String payDateFrom, String payDateTo, Integer isReIssuechecks, Integer startIndex, Integer pageSize) {
		logger.info("VoidAdjustmentDaoImpl -> getVoidAdjustmentList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("bankId", bankId);
		params.put("projectId", projectId);
		params.put("officeId", officeId);
		params.put("invoiceGroupIdFrom", invoiceGroupIdFrom);
		params.put("invoiceGroupIdTo", invoiceGroupIdTo);
		params.put("batchIdFrom", batchIdFrom);
		params.put("batchIdTo", batchIdTo);
		params.put("checkNumberFrom", checkNumberFrom);
		params.put("checkNumberTo", checkNumberTo);
		params.put("payDateFrom", payDateFrom == null || payDateFrom.equals(EMPTY_STRING) ? null : payDateFrom);
		params.put("payDateTo", payDateTo == null || payDateTo.equals(EMPTY_STRING) ? null : payDateTo);
		params.put("isReIssuechecks", isReIssuechecks);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		return sessionTemplate.selectList("voidAdjustmentSqlMap.getVoidAdjustmentList", params);
	}
	
	@Override
	public Integer getVoidAdjustmentListTotalCount(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer officeId, Integer bankId, Long invoiceGroupIdFrom, Long invoiceGroupIdTo, Long batchIdFrom, Long batchIdTo, Integer checkNumberFrom, Integer checkNumberTo, String payDateFrom, String payDateTo, Integer isReIssuechecks) {
		logger.info("VoidAdjustmentDaoImpl -> getVoidAdjustmentListTotalCount");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("officeId", officeId);
		params.put("invoiceGroupIdFrom", invoiceGroupIdFrom);
		params.put("invoiceGroupIdTo", invoiceGroupIdTo);
		params.put("batchIdFrom", batchIdFrom);
		params.put("batchIdTo", batchIdTo);
		params.put("checkNumberFrom", checkNumberFrom);
		params.put("checkNumberTo", checkNumberTo);
		params.put("payDateFrom", (payDateFrom == null || payDateFrom.equals(EMPTY_STRING)) ? null : payDateFrom);
		params.put("payDateTo", (payDateTo == null || payDateTo.equals(EMPTY_STRING)) ? null : payDateTo);
		params.put("isReIssuechecks", isReIssuechecks);
		params.put("startIndex", null);
		params.put("pageSize", null);
		return sessionTemplate.selectOne("voidAdjustmentSqlMap.getVoidAdjustmentListTotalCount", params);
	}

	@Override
	public String performWageMove(String paySheetId, Integer userId, String adjustmentType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns) {
		logger.info("VoidAdjustmentDaoImpl -> performWageMove");
		
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		
		params.put("paySheetId", paySheetId + EMPTY_STRING);
		params.put("userId", userId);
		params.put("adjustmentType", adjustmentType);
		params.put("batchNotes", batchNotes);
		params.put("customerNotes", customerNotes);
		params.put("targetEorEmployeeId", targetEorEmployeeId);
		params.put("targetSsn", targetSns);
		
		message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performWageMove", params);
		return message;
	}
	
	@Override
	public String performWrongEmployee(Long batchId, String paySheetId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isForceGarnishmentsRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isNetReturned, String voidType, String batchNotes, String customerNotes, Integer targetEorEmployeeId, String targetSns, Integer isPensionAdjustment, String adjustmentReason) {
		logger.info("VoidAdjustmentDaoImpl -> performWrongEmployee");
		
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		
		params.put("batchId", batchId);
		params.put("paySheetId", paySheetId + EMPTY_STRING);
		params.put("userId", userId);
		params.put("isNegativeOnly", isNegativeOnly);
		params.put("negativeType", negativeType);
		params.put("adjustmentType", adjustmentType);
		params.put("isUseOriginalResidentGeoCode", isUseOriginalResidentGeoCode);
		params.put("isUseOriginalFederalStateW4", isUseOriginalFederalStateW4);
		params.put("isRefundOriginalFees", isRefundOriginalFees);
		params.put("isForceMtfRefund", isForceMtfRefund);
		params.put("isForceGarnishmentsRefund", isForceGarnishmentsRefund);
		params.put("isReduceFwtToAvoidRecoup", isReduceFwtToAvoidRecoup);
		params.put("isReduceSwtToAvoidRecoup", isReduceSwtToAvoidRecoup);
		params.put("isNetReturned", isNetReturned);
		params.put("voidType", voidType);
		params.put("batchNotes", batchNotes);
		params.put("customerNotes", customerNotes);
		params.put("targetEorEmployeeId", targetEorEmployeeId);
		params.put("targetSsn", targetSns);
		params.put("isPensionAdjustment", isPensionAdjustment);
		params.put("adjustmentReason", adjustmentReason);
		message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performWrongEmployee", params);
		return message;
	}
	
	@Override
	public List<AdjustmentBatchComboDto> getAdjustmentBatchList(Integer projectId) {
		logger.info("VoidAdjustmentDaoImpl -> getAdjustmentBatchList");
		return sessionTemplate.selectList("voidAdjustmentSqlMap.getAdjustmentBatchList", projectId);
	}

	@Override
	public String performReissueCheck(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, String adjustmentReason) {
		logger.info("VoidAdjustmentDaoImpl -> performReissueCheck");
		
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		params.put("paySheetIds", paySheetIds);
		params.put("batchId", batchId);
		params.put("userId", userId);
		params.put("isNegativeOnly", isNegativeOnly);
		params.put("negativeType", negativeType);
		params.put("adjustmentType", adjustmentType);
		params.put("isForceGarnishmentsRefund", isForceGarnishmentsRefund);
		params.put("isUseOriginalResidentGeoCode", isUseOriginalResidentGeoCode);
		params.put("isUseOriginalFederalStateW4", isUseOriginalFederalStateW4);
		params.put("isRefundOriginalFees", isRefundOriginalFees);
		params.put("isForceMtfRefund", isForceMtfRefund);
		params.put("isReduceFwtToAvoidRecoup", isReduceFwtToAvoidRecoup);
		params.put("isReduceSwtToAvoidRecoup", isReduceSwtToAvoidRecoup);
		params.put("isCheckReissue", isCheckReissue);
		params.put("isNetReturned", isNetReturned);
		params.put("targetEorEmployeeId", targetEorEmployeeId);
		params.put("targetSsn", targetSns);
		params.put("message", message);
		params.put("batchNotes", batchNotes);
		params.put("customerNotes", customerNotes);
		params.put("isPensionAdjustment", isPensionAdjustment);
		params.put("adjustmentReason", adjustmentReason);
		if (adjustmentType.equals("REISSUE_CHECK_PRIOR_YEAR")) {
			message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performReissueCheckForPriorYear", params);
		} else {
			message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performReissueCheck", params);
		}
		return message;
	}
	
	@Override
	public String performVoidAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly, String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund, Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees, Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup, Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment, String adjustmentReason) {
		logger.info("VoidAdjustmentDaoImpl -> performVoidAdjustment");
		
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		params.put("paySheetIds", paySheetIds);
		params.put("batchId", batchId);
		params.put("userId", userId);
		params.put("isNegativeOnly", isNegativeOnly);
		params.put("negativeType", negativeType);
		params.put("adjustmentType", adjustmentType);
		params.put("isForceGarnishmentsRefund", isForceGarnishmentsRefund);
		params.put("isUseOriginalResidentGeoCode", isUseOriginalResidentGeoCode);
		params.put("isUseOriginalFederalStateW4", isUseOriginalFederalStateW4);
		params.put("isRefundOriginalFees", isRefundOriginalFees);
		params.put("isForceMtfRefund", isForceMtfRefund);
		params.put("isReduceFwtToAvoidRecoup", isReduceFwtToAvoidRecoup);
		params.put("isReduceSwtToAvoidRecoup", isReduceSwtToAvoidRecoup);
		params.put("isCheckReissue", isCheckReissue);
		params.put("isNetReturned", isNetReturned);
		params.put("targetEorEmployeeId", targetEorEmployeeId);
		params.put("targetSsn", targetSns);
		params.put("message", message);
		params.put("voidType", voidType);
		params.put("batchNotes", batchNotes);
		params.put("customerNotes", customerNotes);
		params.put("isPensionAdjustment", isPensionAdjustment);
		params.put("adjustmentReason", adjustmentReason);
		message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performVoidAdjustment", params);
		return message;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public String performCreditDebitAdjustment(String paySheetIds, Long batchId, Integer userId, Integer isNegativeOnly,
			String negativeType, String adjustmentType, Integer isForceGarnishmentsRefund,
			Integer isUseOriginalResidentGeoCode, Integer isUseOriginalFederalStateW4, Integer isRefundOriginalFees,
			Integer isForceMtfRefund, Integer isReduceFwtToAvoidRecoup, Integer isReduceSwtToAvoidRecoup,
			Integer isCheckReissue, Integer isNetReturned, Integer targetEorEmployeeId, String targetSns, String voidType, String batchNotes, String customerNotes, Integer isPensionAdjustment,
			Integer isDoNotReCalculateEmployerTaxes, Integer isDoNotReCalculateEmployeeTaxes, Integer isDoNotReCalculateWorkersComp, Integer isDoNotReCalculateHandlingFees, String adjustmentReason) {
		
		logger.info("VoidAdjustmentDaoImpl -> performCreditDebitAdjustment");
		
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		params.put("paySheetIds", paySheetIds);
		params.put("batchId", batchId);
		params.put("userId", userId);
		params.put("isNegativeOnly", isNegativeOnly);
		params.put("negativeType", negativeType);
		params.put("adjustmentType", adjustmentType);
		params.put("isForceGarnishmentsRefund", isForceGarnishmentsRefund);
		params.put("isUseOriginalResidentGeoCode", isUseOriginalResidentGeoCode);
		params.put("isUseOriginalFederalStateW4", isUseOriginalFederalStateW4);
		params.put("isRefundOriginalFees", isRefundOriginalFees);
		params.put("isForceMtfRefund", isForceMtfRefund);
		params.put("isReduceFwtToAvoidRecoup", isReduceFwtToAvoidRecoup);
		params.put("isReduceSwtToAvoidRecoup", isReduceSwtToAvoidRecoup);
		params.put("isCheckReissue", isCheckReissue);
		params.put("isNetReturned", isNetReturned);
		params.put("targetEorEmployeeId", targetEorEmployeeId);
		params.put("targetSsn", targetSns);
		params.put("message", message);
		params.put("voidType", voidType);
		params.put("batchNotes", batchNotes);
		params.put("customerNotes", customerNotes);
		params.put("isPensionAdjustment", isPensionAdjustment);
		params.put("isDoNotReCalculateEmployerTaxes", isDoNotReCalculateEmployerTaxes);
		params.put("isDoNotReCalculateEmployeeTaxes", isDoNotReCalculateEmployeeTaxes);
		params.put("isDoNotReCalculateWorkersComp", isDoNotReCalculateWorkersComp);
		params.put("isDoNotReCalculateHandlingFees", isDoNotReCalculateHandlingFees);
		params.put("adjustmentReason", adjustmentReason);
		message = sessionTemplate.selectOne("voidAdjustmentSqlMap.performCreditDebitAdjustment", params);
		return message;
	}

	@Override
	public List<TimecardHeaderDto> getPositiveTimecardsByBatch(Long batchId) {
		logger.info("VoidAdjustmentDaoImpl -> getPositiveTimecardsByBatch");
		List<TimecardHeaderDto> positiveTimecards = new ArrayList<TimecardHeaderDto>();
		positiveTimecards = sessionTemplate.selectList("voidAdjustmentSqlMap.getPositiveTimecardsByBatch", batchId);
		return positiveTimecards;
	}

	@Override
	public String validatePensionAdjustments(Long batchId, Integer isPensionAdjustment) {
		logger.info("VoidAdjustmentDaoImpl -> getPositiveTimecardsByBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		String message = EMPTY_STRING;
		params.put("batchId", batchId);
		params.put("isPensionAdjustment", isPensionAdjustment);
		message  = sessionTemplate.selectOne("voidAdjustmentSqlMap.validatePensionAdjustments", params);
		return message;
	}

}
