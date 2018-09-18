package com.capspay.dao.eor.impl;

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

import com.capspay.dao.eor.InvoiceBalanceDao;
import com.capspay.dto.combo.ClientProjectCreditTermDto;
import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.model.gtn.Invoice;

@Repository (value = "invoiceBalanceDao")
public class InvoiceBalanceDaoImpl implements InvoiceBalanceDao {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceBalanceDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<InvoiceBalanceDto> getInvoiceBalance(Integer invoiceNumber) {
		logger.info("InvoiceBalanceDaoImpl -> getInvoiceBalance");
		return sessionTemplate.selectList("invoiceBalanceSqlMap.getInvoiceBalance", invoiceNumber);
	}
	
	@Override
	public List<ClientProjectCreditTermDto> getClientOrProjectCreditTermComboList(Integer invoiceNumber) {
		logger.info("InvoiceBalanceDaoImpl -> getClientOrProjectCreditTermComboList");
		return sessionTemplate.selectList("invoiceBalanceSqlMap.getClientOrProjectCreditTermComboList", invoiceNumber);
	}

	@Override
	public Invoice updateInvoiceBalance(Invoice invoice) {
		logger.info("InvoiceBalanceDaoImpl -> updateInvoiceBalance");
		invoice = entityManager.merge(invoice);
		return invoice;
	}
	
	@Override
	public void addPaymentRecord(Long invoiceId, BigDecimal paymentRecordAmount, String paymentRecordNotes, Integer updatedBy) {
		logger.info("InvoiceBalanceDaoImpl -> addPaymentRecord");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("invoiceId", invoiceId);
		parameterMap.put("paymentRecordAmount", paymentRecordAmount);
		parameterMap.put("paymentRecordNotes", paymentRecordNotes);
		parameterMap.put("updatedBy", updatedBy);
		sessionTemplate.update("invoiceBalanceSqlMap.addPaymentRecord", parameterMap);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
