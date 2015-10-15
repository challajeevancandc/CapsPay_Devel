package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.SalespersonDao;
import com.capspay.model.setup.Salesperson;

/**
 * DB layer for ax_salesperson(Salesperson) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class SalespersonDaoImpl implements SalespersonDao {
	
	private static final Logger logger = LoggerFactory.getLogger(SalespersonDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Salesperson> getSalespersonList() {
		logger.info("SalespersonDaoImpl -> getSalespersonList");
		List<Salesperson> salespersonList = new ArrayList<Salesperson>();
		salespersonList = entityManager.createNamedQuery(Salesperson.GET_SALES_PERSON_LIST).getResultList();
		return salespersonList;
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public Salesperson saveOrUpdateSalesperson(Salesperson salesperson) {
		logger.info("SalespersonDaoImpl -> saveOrUpdateSalesperson");
		Salesperson salespersonModel = new Salesperson();
		if (salesperson.getDeleted() == 1) {
			salespersonModel = (Salesperson) entityManager.find(Salesperson.class, salesperson.getSalespersonId());
			salespersonModel.setDeleted(1);
			salespersonModel.setUpdateCount(salesperson.getUpdateCount());
			salespersonModel.setUpdateDatetime(salesperson.getUpdateDatetime());
			salesperson = entityManager.merge(salespersonModel);
		} else if (salesperson.getSalespersonId() != null) {
			salespersonModel = (Salesperson) entityManager.find(Salesperson.class, salesperson.getSalespersonId());
			salespersonModel.setIsActive(salesperson.getIsActive());
			salespersonModel.setName(salesperson.getName());
			salespersonModel.setSalespersonCode(salesperson.getSalespersonCode());
			salespersonModel.setUpdateCount(salesperson.getUpdateCount());
			salespersonModel.setUpdateDatetime(salesperson.getUpdateDatetime());
			salespersonModel.setUpdateUser(salesperson.getUpdateUser());
			salesperson = entityManager.merge(salespersonModel);
		} else {
			salesperson = entityManager.merge(salesperson);
		}

		return salesperson;
		
	}

	/**
	 * to get the all Salesperson combo list
	 * 
	 * @author pdevi
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Salesperson> getSalespersonComboList() {
		logger.info("SalespersonDaoImpl -> getSalespersonComboList");
		return (List<Salesperson>) entityManager.createNamedQuery(Salesperson.GET_SALES_PERSON_COMBO_LIST).getResultList();
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
