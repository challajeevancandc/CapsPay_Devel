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

	/*@Override
	public Integer getWcCodeId() {
		logger.info("GtnBillingDaoImpl -> getClientTotalGross");
		return null;
	}*/

}
