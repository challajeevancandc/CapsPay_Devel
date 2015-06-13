package com.capspay.dao.system.impl;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.LookupDao;
import com.capspay.model.system.Lookup;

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
		return (List<Lookup>) this.sessionFactory.getCurrentSession().createCriteria(Lookup.class).add(Restrictions.ne("deleted", 1)).list();
	}
	
	/**
	 * saving or update lookup data to database .
	 */ 
	@Override
	public void addLookupForm(Lookup lookup)
	{
		Session session = this.sessionFactory.getCurrentSession();
		session.saveOrUpdate(lookup);
	}
	
		
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
	
	

}
