package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.dto.setup.ContractHireLocationDto;
import com.capspay.model.setup.ContractHireLocation;
import com.capspay.model.system.HireLocation;

@Repository
public class ContractHireLocationDaoImpl implements ContractHireLocationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ContractHireLocationDto> getContractHireLocationsList(Integer contractId, Integer isAddAllLocations, Integer updateUser) {
		logger.info("ContractHireLocationDaoImpl -> getContractHireLocationsList");
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		
		if (isAddAllLocations != null && isAddAllLocations == 1) {
			
			Map<String, Object> params  = new HashMap<String, Object>();
			params.put("contractId", contractId);
			params.put("updateUser", updateUser);
			sessionTemplate.insert("contractHireLocationSqlMap.addAllContractHireLocations", params);
		}
		contractHireLocationList = sessionTemplate.selectList("contractHireLocationSqlMap.getContractHireLocationsList", contractId);
		return contractHireLocationList;

	}

	@Override
	public ContractHireLocation saveOrUpdateContractHireLocation(ContractHireLocation contractHireLocation) {
		logger.info("ContractHireLocationDaoImpl -> saveOrUpdateContractHireLocation");
		contractHireLocation = entityManager.merge(contractHireLocation);
		return contractHireLocation;
	}

	@Override
	public HireLocation getHireLocationById(final Integer hireLocationId) {
		logger.info("ContractHireLocationDaoImpl -> getHireLocationById");
		HireLocation hireLocation = new HireLocation();
		hireLocation = (HireLocation) entityManager.find(HireLocation.class, hireLocationId);
		return hireLocation;
	}
	@Override
	public void deleteContractHireLocation(List<ContractHireLocationDto> contractHireLocationDto) {		
		logger.info("ContractHireLocationDaoImpl -> deleteContractHireLocation");
		sessionTemplate.update("contractHireLocationSqlMap.deleteContractHireLocation", contractHireLocationDto);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<ContractHireLocationDto> getContractHireLocationsByContractIds(String contractIds){
		List<ContractHireLocationDto> contractHireLocationList = new ArrayList<ContractHireLocationDto>();
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("contractIds", contractIds);
		contractHireLocationList = sessionTemplate.selectList("contractHireLocationSqlMap.getContractHireLocationsByContractIds", params);
		return contractHireLocationList;
	}
	
}
