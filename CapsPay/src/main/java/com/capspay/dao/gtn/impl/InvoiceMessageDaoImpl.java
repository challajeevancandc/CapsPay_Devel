package com.capspay.dao.gtn.impl;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.InvoiceMessageDao;
import com.capspay.model.gtn.InvoiceMessage;

@Repository
public class InvoiceMessageDaoImpl implements InvoiceMessageDao {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceMessageDaoImpl.class);
	
	@PersistenceContext
    private EntityManager entityManager;

	@Override
	public void saveInvoiceMessage(InvoiceMessage invoiceMessage) {
		logger.info("InvoiceMessageDaoImpl -> saveInvoiceMessage");
		entityManager.merge(invoiceMessage);
		entityManager.flush();
		entityManager.clear();
		
	}

}
