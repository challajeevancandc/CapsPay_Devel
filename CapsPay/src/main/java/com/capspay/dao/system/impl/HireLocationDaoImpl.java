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
		List<HireLocation> arrayHireLocation = new ArrayList<HireLocation>();
		logger.info("HireLocationDaoImpl -> getAllHireLocationsDetails");
		try {
			arrayHireLocation = entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_DETAILS_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return arrayHireLocation;
	}

	/**
	 * saving or update lookup data to database .
	 */
	@Override
	public HireLocation saveOrUpdateHireLocation(HireLocation hireLocation) {
		logger.info("HireLocationDaoImpl -> saveOrUpdateHireLocation");
		try {
			hireLocation = entityManager.merge(hireLocation);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return hireLocation;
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
			hireLocationArray = entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return hireLocationArray;
	}

}
