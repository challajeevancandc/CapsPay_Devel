package com.capspay.dao.eor.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.EorDao;
import com.capspay.model.eor.Eor;

@Repository
public class EorDaoImpl implements EorDao {


	@PersistenceContext
	private EntityManager entityManager;
	

	/**
	 * This is common code to get the list of values of EOR table for combo
	 * field based upon some filter criteria
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Eor> getEorComboList(String filterParam) {
		return (List<Eor>) entityManager.createNamedQuery(Eor.GET_ALL_EORS_FOR_COMBO).getResultList();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}


}
