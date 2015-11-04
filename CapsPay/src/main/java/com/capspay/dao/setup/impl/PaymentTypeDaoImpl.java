package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.PaymentTypeDao;
import com.capspay.dto.setup.PaymentTypeDto;
import com.capspay.model.setup.PaymentType;

/**
 * DB layer for pr_pay_type(PaymentType) table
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
	public List<PaymentTypeDto> getPaymentTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter) {
		logger.info("PaymentTypeDaoImpl -> getPaymentTypeList");
		return sessionTemplate.selectList("paymentTypeSqlMap.getPaymentTypeList", startIndex);
	}

	public Long getTotalPaymentType() {
		return sessionTemplate.selectOne("paymentTypeSqlMap.getTotalPaymentType");
	}

	/**
	 * saving or update PaymentType data to database .
	 */
	@Override
	public PaymentType saveOrUpdatePaymentType(PaymentType paymentType) {
		logger.info("PaymentTypeDaoImpl -> saveOrUpdatePaymentType");
		paymentType = entityManager.merge(paymentType);
		return paymentType;

	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
}
