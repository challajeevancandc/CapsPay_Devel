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

import com.capspay.dao.system.HireLocationDao;
import com.capspay.model.system.HireLocation;

/**
 * DB layer for su_union_jurisdiction(Hire Locations) table
 * 
 * @author kshahu
 * 
 */
@Repository
public class HireLocationDaoImpl implements HireLocationDao {
	private static final Logger logger = LoggerFactory
			.getLogger(HireLocationDaoImpl.class);

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getAllHireLocationsDetails() {
		logger.info("HireLocationDaoImpl -> getAllHireLocationsDetails");
		return (List<HireLocation>) this.sessionFactory.getCurrentSession()
				.createCriteria(HireLocation.class)
				.add(Restrictions.ne("deleted", 1)).list();
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public HireLocation saveOrUpdateHireLocation(HireLocation hireLocation) {

		Serializable idHireLocation = null;
		logger.info("HireLocationDaoImpl -> saveOrUpdateHireLocation");
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete hire location if hirelocation id is already exist
		if (hireLocation.getId() != null) {
			logger.info("HireLocationDaoImpl -> Update HireLocation");
			session.update(hireLocation);
			idHireLocation = hireLocation.getId();
		} else { // save hire location in case of new or copy
			logger.info("HireLocationDaoImpl -> save HireLocation");
			idHireLocation = session.save(hireLocation);
		}
		Object obj = session.get(HireLocation.class, idHireLocation);
		HireLocation hireLocationObj = (HireLocation) obj;
		return hireLocationObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
