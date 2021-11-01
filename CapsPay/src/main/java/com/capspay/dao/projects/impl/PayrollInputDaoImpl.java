package com.capspay.dao.projects.impl;

import java.util.Date;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.PayrollInputDao;
import com.capspay.model.projects.PayrollInput;

@Repository
@Transactional
public class PayrollInputDaoImpl implements PayrollInputDao {

	private static final Logger logger = LoggerFactory.getLogger(PayrollInputDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	Environment environment;
	
	@Override
	public PayrollInput saveOrUpdatePayrollInput(PayrollInput payrollInput) {
		logger.info("PayrollInputDaoImpl -> saveOrUpdatePayrollInput");
		payrollInput.setPayrollInputType("TIMECARD");
		payrollInput.setDeleted(0);
		payrollInput.setCreateDatetime(new Date());
		payrollInput =  entityManager.merge(payrollInput);
		entityManager.flush();
		return payrollInput;
	}

}
