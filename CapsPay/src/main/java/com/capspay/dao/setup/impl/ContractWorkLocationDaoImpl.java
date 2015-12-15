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

	@Override
	public List<ContractWorkLocation> getContractWorkLocationList(Integer contractId) {
		logger.info("ContractWorkLocationDaoImpl -> getContractWorkLocationList");
		List<ContractWorkLocation> contractWorkLocationList = new ArrayList<ContractWorkLocation>();
		Query resultQuery = entityManager.createNamedQuery(ContractWorkLocation.GET_CONTRACT_WORK_LOCATION_LIST);
		resultQuery.setParameter("contractId", contractId);
		contractWorkLocationList = resultQuery.getResultList();
		return contractWorkLocationList;
	}

	@Override
	public ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation) {
		logger.info("ContractWorkLocationDaoImpl -> saveOrUpdateContractWorkLocation");
		contractWorkLocation = entityManager.merge(contractWorkLocation);
		return contractWorkLocation;
	}

	@Override
	public Location getLocationById(final Integer locationId) {
		logger.info("ContractWorkLocationDaoImpl -> getLocationById");
		Location location = new Location();
		location = (Location) entityManager.find(Location.class, locationId);
		return location;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
