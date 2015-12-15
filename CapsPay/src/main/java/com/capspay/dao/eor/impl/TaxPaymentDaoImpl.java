package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.TaxPaymentDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.model.eor.TaxPayment;

@Repository (value = "taxPaymentDao")
public class TaxPaymentDaoImpl implements TaxPaymentDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TaxPaymentDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@SuppressWarnings({ "rawtypes", "unchecked" })
	@Override
	public List<TaxPaymentDto> getTaxPaymentList(Integer eorId, String state,Integer taxYear, Integer taxQuarter) {
		logger.info("TaxPaymentDaoImpl -> getTaxPaymentList");
		List<TaxPaymentDto> resultList = new ArrayList<TaxPaymentDto>();
		Map parameterMap = new HashMap();
		parameterMap.put("eorId", eorId);
		parameterMap.put("state", state);
		parameterMap.put("taxYear", taxYear);
		parameterMap.put("taxQuarter", taxQuarter);
		resultList = sessionTemplate.selectList("taxPaymentSqlMap.getTaxPaymentList", parameterMap);
		return resultList;
	}

	@Override
	public TaxPayment saveOrUpdateTaxPayment(TaxPayment taxPayment) {
		logger.info("TaxPaymentDaoImpl -> saveOrUpdateTaxPayment");
		taxPayment = entityManager.merge(taxPayment);
		return taxPayment;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
