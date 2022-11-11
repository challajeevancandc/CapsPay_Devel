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

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.dto.setup.ContractWorkLocationDto;
import com.capspay.model.setup.ContractWorkLocation;
import com.capspay.model.system.Location;

@Repository
public class ContractWorkLocationDaoImpl implements ContractWorkLocationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ContractWorkLocationDto> getContractWorkLocationList(Integer contractId, Integer isAddAllLocations, Integer updateUser) {
		logger.info("ContractWorkLocationDaoImpl -> getContractWorkLocationList");
		List<ContractWorkLocationDto> contractWorkLocationList = new ArrayList<ContractWorkLocationDto>();
		
		if (isAddAllLocations != null && isAddAllLocations == 1) {
			Map<String, Object> params  = new HashMap<String, Object>();
			params.put("contractId", contractId);
			params.put("updateUser", updateUser);
			sessionTemplate.insert("contractWorkLocationSqlMap.addAllContractWorkLocations", params);
		}
		contractWorkLocationList = sessionTemplate.selectList("contractWorkLocationSqlMap.getContractWorkLocationsList", contractId);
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
	@Override
	public void deleteContractWorkLocation(List<ContractWorkLocationDto> contractWorkLocationDto) {		
		logger.info("ContractWorkLocationDaoImpl -> deleteContractWorkLocation");
		sessionTemplate.update("contractWorkLocationSqlMap.deleteContractWorkLocation", contractWorkLocationDto);
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
