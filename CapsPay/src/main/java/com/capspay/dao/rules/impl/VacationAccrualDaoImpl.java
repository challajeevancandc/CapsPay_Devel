package com.capspay.dao.rules.impl;

import com.capspay.dao.rules.VacationAccrualDao;
import com.capspay.model.rules.VacationAccrual;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Repository
public class VacationAccrualDaoImpl implements VacationAccrualDao {
	
	private static final Logger logger = LoggerFactory.getLogger(VacationAccrualDaoImpl.class);

	@PersistenceContext
	@Autowired
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public VacationAccrual saveVacationAccrual(VacationAccrual vacationAccrual) {
		logger.info("InvoiceBalanceDaoImpl -> updateInvoiceBalance");
		return entityManager.merge(vacationAccrual);
	}

	@Override
	public List<VacationAccrual> fetchVacationAccrual(Integer clientId) {
		logger.info("InvoiceBalanceDaoImpl -> fetchVacationAccrual"+clientId);
		Map<String,Integer> params=new HashMap<>();
		params.put("clientId",clientId);
		return sessionTemplate.selectList("vacationAccrualSqlMap.fetchVacationAccrual", params);
	}

}