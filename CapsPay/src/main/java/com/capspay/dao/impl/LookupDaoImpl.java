package com.capspay.dao.impl;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.LookupDao;
import com.capspay.model.Lookup;

/**
 * DB layer for the su_lookup table
 * @author bpatil
 *
 */
@Repository
public class LookupDaoImpl implements LookupDao {
	
	private static final Logger log = LoggerFactory.getLogger(LookupDaoImpl.class);
	
	@Autowired
	private SessionFactory sessionFactory;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getAllLookupDetails() {
		return (List<Lookup>) this.sessionFactory.getCurrentSession().createCriteria(Lookup.class).list();
	}
	
	/**
	 * adding lookup data to database .
	 */ 
	@Override
	public void addLookupForm(Lookup lookup)
	{
		Session session = this.sessionFactory.getCurrentSession();
		session.save(lookup);
		log.info("LookUp added Successfully");
	}
	
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
