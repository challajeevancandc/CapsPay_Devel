package com.capspay.dao.gtn.impl;

import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.model.gtn.InvoiceMessage;
import org.springframework.transaction.annotation.Transactional;

@Repository
@Transactional
public class InvoiceMessageDaoImpl implements InvoiceMessageDao {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceMessageDaoImpl.class);
	
	@PersistenceContext
    private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public void saveInvoiceMessage(InvoiceMessage invoiceMessage) {
		logger.info("InvoiceMessageDaoImpl -> saveInvoiceMessage");
		entityManager.merge(invoiceMessage);
		entityManager.flush();
		entityManager.clear();
		
	}
	
	@Override
	public void saveInvoiceMessage(Map<String,String> params) throws Exception {
		sessionTemplate.insert("invoiceSqlMap.saveInvoiceMessage", params);
	}

}
