package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.OfficeDao;
import com.capspay.model.setup.Office;

/**
 * DB layer for ax_office(offices) table
 * 
 * @author pdevi
 * 
 */

@Repository
public class OfficeDaoImpl implements OfficeDao {
	private static final Logger logger = LoggerFactory.getLogger(OfficeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Office> getOfficeList() {
		logger.info("OfficeDaoImpl -> getOfficeList");
		return (List<Office>) entityManager.createNamedQuery(Office.GET_OFFICE_LIST).getResultList();
	}

	/**
	 * saving or update office data to database .
	 */
	@Override
	public Office saveOrUpdateOffice(Office office) {
		logger.info("OfficeDaoImpl -> saveOrUpdateOffice");
		office = entityManager.merge(office);
		return office;
	}

	/**
	 * to get the all Office Combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Office> getOfficeComboList(Integer isVirtualOffice) {
		logger.info("OfficeDaoImpl -> getOfficeComboList");
		List<Office> officeComboList = new ArrayList<Office>();
		Query resultQuery = entityManager.createNamedQuery(Office.GET_OFFICE_COMBO_LIST);
		resultQuery.setParameter("isVirtualOffice", isVirtualOffice);
		officeComboList = resultQuery.getResultList();
		return officeComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
