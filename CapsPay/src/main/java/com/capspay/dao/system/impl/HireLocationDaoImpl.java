package com.capspay.dao.system.impl;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.HireLocationDao;
import com.capspay.model.system.HireLocation;

/**
 * DB layer for su_union_jurisdiction(Hire Locations) table
 * @author kshahu
 *
 */
@Repository
public class HireLocationDaoImpl implements HireLocationDao {
	@Autowired
	private SessionFactory sessionFactory;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getAllHireLocationsDetails() {
		return (List<HireLocation>) this.sessionFactory.getCurrentSession().createCriteria(HireLocation.class).add(Restrictions.ne("deleted", 1)).list();
	}
	
	/**
	 * saving or update lookup data to database .
	 */ 
	@Override
	public void saveOrUpdateHireLocation(HireLocation hireLocation)
	{
		Session session = this.sessionFactory.getCurrentSession();
		session.saveOrUpdate(hireLocation);
	}
		
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
