package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.LookupDao;
import com.capspay.model.system.Lookup;

/**
 * DB layer for the su_lookup table
 * 
 * @author svangara
 * 
 */
@Repository
public class LookupDaoImpl implements LookupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(LookupDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getAllLookupDetails() {
		List<Lookup> lookupList = new ArrayList<Lookup>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNamedQuery(Lookup.GET_LOOK_UP_LIST);
			lookupList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return lookupList;
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public Lookup addLookupForm(Lookup lookup) {/*
		Serializable idLookup = null;
		logger.info("LookupDaoImpl -> addLookupForm");
		Session session = this.sessionFactory.getCurrentSession();
		try {
			// To update/delete lookup if lookup id is already exist
			if (lookup.getId() != null) {
				logger.info("LookupDaoImpl -> update Lookup table");
				session.update(lookup);
				idLookup = lookup.getId();
			} else { // save lookup in case of new or copy
				logger.info("LookupDaoImpl -> save Lookup table");
				idLookup = session.save(lookup);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(Lookup.class, idLookup);
		Lookup lookupObj = (Lookup) obj;*/
		return null;
	}

	/**
	 * This is common code to get the list of values of lookup table for combo
	 * field based upon some filter criteria
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getLookupComboList(String lookupName) {
		
		logger.info("LookupDaoImpl -> getLookupComboList");
		List<Lookup> lookupComboList = new ArrayList<Lookup>();
		try {
			Query resultQuery = entityManager.createNamedQuery(Lookup.GET_LOOK_UP_COMBO_LIST_BY_LOOKUPNAME);
			resultQuery.setParameter("lookupName", lookupName);
			lookupComboList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return lookupComboList;
	}

}
