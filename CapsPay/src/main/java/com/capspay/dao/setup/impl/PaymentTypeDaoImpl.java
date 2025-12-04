package com.capspay.dao.setup.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.utils.IntString;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.PaymentTypeDao;
import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.model.setup.PaymentType;

/**
 * 
 * @author pdevi
 * 
 */
@Repository
public class PaymentTypeDaoImpl implements PaymentTypeDao {
	private static final Logger logger = LoggerFactory.getLogger(PaymentTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex, Integer pageSize, String sortParams, String filterParams) {
		logger.info("PaymentTypeDaoImpl -> getPaymentTypeList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("startIndex", startIndex);
		params.put("sortParams", sortParams);
		params.put("filterParams", filterParams);
		return sessionTemplate.selectList("paymentTypeSqlMap.getPaymentTypeList", params);
	}

	public Integer getTotalPaymentType(String filterParams) {
		logger.info("PaymentTypeDaoImpl -> getTotalPaymentType");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("filterParams", filterParams);
		return sessionTemplate.selectOne("paymentTypeSqlMap.getTotalPaymentType", params);
	}

	@Override
	public PaymentType saveOrUpdatePaymentType(PaymentType paymentType) {
		logger.info("PaymentTypeDaoImpl -> saveOrUpdatePaymentType");
		paymentType = entityManager.merge(paymentType);
		return paymentType;

	}

	@Override
	public Integer isPaymentTypeInUse(Integer payTypeId) {
		logger.info("PaymentTypeDaoImpl -> isPaymentTypeInUse payTypeId: " + payTypeId);
		return sessionTemplate.selectOne("paymentTypeSqlMap.isPaymentTypeInUse", payTypeId);
	}

	public List<Map<String, Object>> getPaymentTypes(String paymentType,String description) throws Exception {
		logger.info("PaymentTypeDaoImpl -> getPaymentTypes paymentType: " + paymentType);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("paymentType", paymentType);
		params.put("description", description);
		return sessionTemplate.selectList("paymentTypeSqlMap.getPaymentTypes", params);
	}


	public List<Map<String, Object>> getPaymentTypesList(String searchstring) {
		logger.info("PaymentTypeDaoImpl -> getPaymentTypesList searchstring: " + searchstring);
		Map<String, Object> params = new HashMap<>();
		params.put("searchstring", searchstring);
		return sessionTemplate.selectList("paymentTypeSqlMap.getPaymentTypesListSearch", params);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	public List<IntString> getDeductionTypeList() {
		logger.info("PaymentTypeDaoImpl -> getDeductionTypeList ");
		return sessionTemplate.selectList("paymentTypeSqlMap.getDeductionTypeList");
	}

}
