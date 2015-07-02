package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.LookupDao;
import com.capspay.model.system.Lookup;

/**
 * DB layer for the su_lookup table
 * 
 * @author bpatil
 * 
 */
@Repository
public class LookupDaoImpl implements LookupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(LookupDaoImpl.class);
	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getAllLookupDetails() {
		logger.info("LookupDaoImpl -> getAllLookupDetails");
		return (List<Lookup>) this.sessionFactory.getCurrentSession()
				.createCriteria(Lookup.class)
				.add(Restrictions.ne("deleted", 1)).list();
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public Lookup addLookupForm(Lookup lookup) {
		Serializable idLookup = null;
		logger.info("LookupDaoImpl -> addLookupForm");
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete lookup if lookup id is already exist
		if (lookup.getId() != null) {
			logger.info("LookupDaoImpl -> update Lookup table");
			session.update(lookup);
			idLookup = lookup.getId();
		} else { // save lookup in case of new or copy
			logger.info("LookupDaoImpl -> save Lookup table");
			idLookup = session.save(lookup);
		}
		Object obj = session.get(Lookup.class, idLookup);
		Lookup lookupObj = (Lookup) obj;
		return lookupObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
