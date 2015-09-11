package com.capspay.dao.setup.impl;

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
	private static final Logger logger = LoggerFactory
			.getLogger(SalespersonDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Salesperson> getSalespersonList() {
		logger.info("SalespersonDaoImpl -> getSalespersonList");
		return (List<Salesperson>) entityManager.createNamedQuery(Salesperson.GET_SALES_PERSON_LIST).getResultList();
		
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public Salesperson saveOrUpdateSalesperson(Salesperson salesperson) {
		logger.info("SalespersonDaoImpl -> saveOrUpdateSalesperson");
		try {
			salesperson = entityManager.merge(salesperson);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return salesperson;
		
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
