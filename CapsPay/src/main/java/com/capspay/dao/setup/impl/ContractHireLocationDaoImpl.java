package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;

@Repository
public class ContractHireLocationDaoImpl implements ContractHireLocationDao {
	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Contract Hire Location list 
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ContractHireLocation> getContractHireLocationsList(Long contractId) {
		logger.info("ContractHireLocationDaoImpl -> getContractHireLocationsList");
		List<ContractHireLocation> contractHireLocationList = new ArrayList<ContractHireLocation>();
		Query resultQuery = entityManager.createNamedQuery(ContractHireLocation.GET_CONTRACT_HIRE_LOCATION_LIST);
		resultQuery.setParameter("contractId", contractId);
		contractHireLocationList =  resultQuery.getResultList();
		return contractHireLocationList;
		
	}
	
	/**
	 * Save or update Contract Hire Location
	 */
	
	@Override
	public ContractHireLocation saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation){
		logger.info("ContractHireLocationDaoImpl -> saveOrUpdateContractHireLocation");
		contractHireLocation = entityManager.merge(contractHireLocation);
		return contractHireLocation;
	}
	
	/**
	 * Get Hire Location information based upon hireLocationId
	 */
	
	@Override
	public HireLocation getHireLocationById(final Long hireLocationId){
		logger.info("ContractHireLocationDaoImpl -> getHireLocationById");
		HireLocation hireLocation = new HireLocation();
		hireLocation = (HireLocation)entityManager.find(HireLocation.class, hireLocationId);
		return hireLocation;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
