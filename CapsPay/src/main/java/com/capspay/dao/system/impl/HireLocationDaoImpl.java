package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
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

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getAllHireLocationsDetails() {
		logger.info("HireLocationDaoImpl -> getAllHireLocationsDetails");
		return (List<HireLocation>) entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_DETAILS_LIST);
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public HireLocation saveOrUpdateHireLocation(HireLocation hireLocation) {

		/*Serializable idHireLocation = null;
		logger.info("HireLocationDaoImpl -> saveOrUpdateHireLocation");
		Session session = this.sessionFactory.getCurrentSession();
		try {
			// To update/delete hire location if hirelocation id is already
			// exist
			if (hireLocation.getId() != null) {
				logger.info("HireLocationDaoImpl -> Update HireLocation");
				session.update(hireLocation);
				idHireLocation = hireLocation.getId();
			} else { // save hire location in case of new or copy
				logger.info("HireLocationDaoImpl -> save HireLocation");
				idHireLocation = session.save(hireLocation);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(HireLocation.class, idHireLocation);
		HireLocation hireLocationObj = (HireLocation) obj;
		return hireLocationObj;*/
		return null;
	}

	/**
	 * to get the all hire location list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getHireLocationComboList(String filterParam) {
		List<HireLocation> hireLocationArray = new ArrayList<HireLocation>();
		logger.info("HireLocationDaoImpl -> getHireLocationComboList");
		try {
			return (List<HireLocation>) entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_COMBO_LIST);
			/*
			List<Object[]> hireLocationList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(HireLocation.class)
					.setProjection(
							Projections
									.projectionList()
									.add(Projections.property("id"))
									.add(Projections
											.property("hireLocationCode"))
									.add(Projections
											.property("hireLocationName")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("hireLocationName"))
					.addOrder(Order.asc("hireLocationCode")).list();
			Iterator<Object[]> it = hireLocationList.iterator();
			while (it.hasNext()) {
				Object[] hireLocationObj = (Object[]) it.next();
				hireLocationArray.add(hireLocationObj);
			}*/
		} catch (Exception e) {
			e.printStackTrace();
		}
		return hireLocationArray;
	}

}
