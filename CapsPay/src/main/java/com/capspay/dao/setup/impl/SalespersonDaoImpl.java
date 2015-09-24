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
		try {
			salespersonList = entityManager.createNamedQuery(Salesperson.GET_SALES_PERSON_LIST).getResultList();
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		return salespersonList;
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public Salesperson saveOrUpdateSalesperson(Salesperson salesperson) {
		logger.info("SalespersonDaoImpl -> saveOrUpdateSalesperson");
		Salesperson salespersonModel = new Salesperson();
		try {
			if(salesperson.getDeleted() == 1){
				salespersonModel = (Salesperson)entityManager.find(Salesperson.class, salesperson.getSalesPersonId());
				salespersonModel.setDeleted(1);
				salespersonModel.setUpdateCount(salesperson.getUpdateCount());
				salespersonModel.setUpdateDatetime(salesperson.getUpdateDatetime());
				salesperson = entityManager.merge(salespersonModel);
			}
			else if(salesperson.getSalesPersonId() != null){
				salespersonModel = (Salesperson)entityManager.find(Salesperson.class, salesperson.getSalesPersonId());
				salespersonModel.setIsActive(salesperson.getIsActive());
				salespersonModel.setName(salesperson.getName());
				salespersonModel.setSalespersonCode(salesperson.getSalespersonCode());
				salespersonModel.setUpdateCount(salesperson.getUpdateCount());
				salespersonModel.setUpdateDatetime(salesperson.getUpdateDatetime());
				salespersonModel.setUpdateUser(salesperson.getUpdateUser());
				salesperson = entityManager.merge(salespersonModel);
			}
			else{
				salesperson = entityManager.merge(salesperson);
			}
			
		} catch (Exception e) {
			e.printStackTrace();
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
		try {

			return (List<Salesperson>) entityManager.createNamedQuery(Salesperson.GET_SALES_PERSON_COMBO_LIST).getResultList();

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
