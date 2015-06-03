package com.capspay.dao.impl;

import java.util.List;

import org.hibernate.SessionFactory;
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
	@Autowired
	private SessionFactory sessionFactory;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getAllLookupDetails() {
		return (List<Lookup>) this.sessionFactory.getCurrentSession().createCriteria(Lookup.class).list();
	}
	
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
