package com.capspay.dao.gtn.impl;

import java.math.BigDecimal;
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

import com.capspay.dao.gtn.GtnBillingDao;
import com.capspay.dto.gtn.GtnBillingFeeDto;
import com.capspay.dto.gtn.GtnTimecardBillingDto;
import com.capspay.model.gtn.BatchBillingFee;

@Repository
public class GtnBillingDaoImpl implements GtnBillingDao {
	
	private static final Logger logger = LoggerFactory.getLogger(GtnBillingDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<GtnTimecardBillingDto> getFeesableGrossNonFlatList(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> getFeesableGrossNonFlatList");
		return sessionTemplate.selectList("gtnBillingSqlMap.getFeesableGrossNonFlatList", invoiceGroupId);
	}

	@Override
	public Integer getClientPayrollWeeks(Integer clientId) {
		logger.info("GtnBillingDaoImpl -> getClientPayrollWeeks");
		return sessionTemplate.selectOne("gtnBillingSqlMap.getClientPayrollWeeks", clientId);
	}

	@Override
	public List<GtnBillingFeeDto> getBillingFeesYTDList(Integer eorId, Long invoiceGroupId, Integer eorEmployeeId, String payDate) {
		logger.info("GtnBillingDaoImpl -> getBillingFeesYTDList");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("payDate", payDate);
		return sessionTemplate.selectList("gtnBillingSqlMap.getBillingFeesYTDList", params);
	}

	@Override
	public BigDecimal getClientTotalGross(Integer clientId) {
		logger.info("GtnBillingDaoImpl -> getClientTotalGross");
		return sessionTemplate.selectOne("gtnBillingSqlMap.getClientTotalGross", clientId);
	}

	@Override
	public List<GtnTimecardBillingDto> getFeesableFringeList(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> getFeesableFringeList");
		return sessionTemplate.selectList("gtnBillingSqlMap.getFeesableFringeList", invoiceGroupId);
	}

	@Override
	public List<GtnTimecardBillingDto> getFeesableTaxList(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> getFeesableTaxList");
		return sessionTemplate.selectList("gtnBillingSqlMap.getFeesableTaxList", invoiceGroupId);
	}

	@Override
	public List<GtnTimecardBillingDto> getBatchLevelFeeList(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> getBatchLevelFeeList");
		return sessionTemplate.selectList("gtnBillingSqlMap.getBatchLevelFeeList", invoiceGroupId);
	}

	@Override
	public List<GtnTimecardBillingDto> getFeesableWCompList(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> getFeesableWCompList");
		return sessionTemplate.selectList("gtnBillingSqlMap.getFeesableWCompList", invoiceGroupId);
	}

	@Override
	public BatchBillingFee saveOrUpdateBatchLevelBillingFee(BatchBillingFee batchBilling) {
		batchBilling =  entityManager.merge(batchBilling);
		entityManager.flush();
		return batchBilling;
	}

	@Override
	public Integer deleteBillingfee(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> deleteBillingfee");
		return sessionTemplate.update("gtnBillingSqlMap.deleteBillingfee", invoiceGroupId);
	}

	/*@Override
	public Integer deleteBatchLevelfee(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> deleteBatchLevelfee");
		return sessionTemplate.update("gtnBillingSqlMap.deleteBatchLevelfee", invoiceGroupId);
	}*/

	@Override
	public Integer deleteBillingFeesForFringes(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> deleteBillingFeesForFringes");
		return sessionTemplate.update("gtnBillingSqlMap.deleteBillingFeesForFringes", invoiceGroupId);
	}

	@Override
	public Integer deleteBillingFeesForTaxes(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> deleteBillingFeesForTaxes");
		return sessionTemplate.update("gtnBillingSqlMap.deleteBillingFeesForTaxes", invoiceGroupId);
	}

	@Override
	public Integer deleteBillingFeesForWcomp(Long invoiceGroupId) {
		logger.info("GtnBillingDaoImpl -> deleteBillingFeesForWcomp");
		return sessionTemplate.update("gtnBillingSqlMap.deleteBillingFeesForWcomp", invoiceGroupId);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer deleteFeesTaxesByInvg(Long invoiceGroupId, Integer updateUser) throws Exception {
		logger.info("GtnBillingDaoImpl -> deleteFeesTaxesByInvg");
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("gtnBillingSqlMap.deleteFeesTaxesByInvg", params);
	}

	/*@Override
	public Integer getWcCodeId() {
		logger.info("GtnBillingDaoImpl -> getClientTotalGross");
		return null;
	}*/

}
