package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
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
	private static final Logger logger = LoggerFactory.getLogger(HireLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getAllHireLocationsDetails() {
		logger.info("HireLocationDaoImpl -> getAllHireLocationsDetails");
		List<HireLocation> arrayHireLocation = new ArrayList<HireLocation>();
		arrayHireLocation = entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_DETAILS_LIST).getResultList();
		return arrayHireLocation;
	}

	/**
	 * saving or update Hire Location data to database .
	 */
	@Override
	public HireLocation saveOrUpdateHireLocation(HireLocation hireLocation) {
		logger.info("HireLocationDaoImpl -> saveOrUpdateHireLocation");
	    hireLocation = entityManager.merge(hireLocation);
		return hireLocation;
	}

	/**
	 * to get the all Hire location list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getHireLocationComboList(String filterParam) {
		List<HireLocation> hireLocationArray = new ArrayList<HireLocation>();
		logger.info("HireLocationDaoImpl -> getHireLocationComboList");
		hireLocationArray = entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_COMBO_LIST).getResultList();
		return hireLocationArray;
	}

}
