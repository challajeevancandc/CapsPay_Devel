package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;

@Repository
@SuppressWarnings("unchecked")
public class ContractWorkLocationDaoImpl implements ContractWorkLocationDao {
	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Contract Work Location list 
	 */
	
	@Override
	public List<ContractWorkLocation> getContractWorkLocationList(Long contractId) {
		logger.info("ContractWorkLocationDaoImpl -> getContractWorkLocationList");
		List<ContractWorkLocation> contractWorkLocationList = new ArrayList<ContractWorkLocation>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ContractWorkLocation.GET_CONTRACT_WORK_LOCATION_LIST);
			resultQuery.setParameter("contractId", contractId);
			contractWorkLocationList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractWorkLocationList;
		
	}
	
	/**
	 * Save or update Contract Work Location
	 */
	
	@Override
	public ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation){
		logger.info("ContractWorkLocationDaoImpl -> saveOrUpdateContractWorkLocation");
		try {
			contractWorkLocation = entityManager.merge(contractWorkLocation);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return contractWorkLocation;
	}
	
	/**
	 * Get Location information based upon locationId
	 */
	
	@Override
	public Location getLocationById(final Long locationId){
		logger.info("ContractWorkLocationDaoImpl -> getLocationById");
		Location location = new Location();
		try {
			location = (Location)entityManager.find(Location.class, locationId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return location;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
