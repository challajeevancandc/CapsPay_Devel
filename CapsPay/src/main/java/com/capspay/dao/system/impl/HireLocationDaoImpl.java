package com.capspay.dao.system.impl;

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

import com.capspay.dao.system.HireLocationDao;
import com.capspay.dto.combo.HireLocationComboDto;
import com.capspay.dto.system.HireLocationDto;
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

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<HireLocationDto> getAllHireLocationsDetails() {
		logger.info("HireLocationDaoImpl -> getAllHireLocationsDetails");
		List<HireLocationDto> hireLocationList = new ArrayList<HireLocationDto>();
		hireLocationList = sessionTemplate.selectList("hireLocationSqlMap.getHireLocationList");
		return hireLocationList;
	}

	@Override
	public HireLocation saveOrUpdateHireLocation(HireLocation hireLocation) {
		logger.info("HireLocationDaoImpl -> saveOrUpdateHireLocation");
		hireLocation = entityManager.merge(hireLocation);
		return hireLocation;
	}

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getHireLocationComboList(String filterParam) {
		List<HireLocation> hireLocationArray = new ArrayList<HireLocation>();
		logger.info("HireLocationDaoImpl -> getHireLocationComboList");
		hireLocationArray = entityManager.createNamedQuery(HireLocation.GET_HIRE_LOCATION_COMBO_LIST).getResultList();
		return hireLocationArray;
	}
	
	@Override
	public List<HireLocationComboDto> getHireLocationComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String unionId) {
		logger.info("HireLocationDaoImpl -> getHireLocationComboListForTimecard");
		List<HireLocationComboDto> hireLocationComboList = new ArrayList<HireLocationComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectId", projectId);
		parameterMap.put("locationId", locationId);
		parameterMap.put("unionId", unionId);
		hireLocationComboList = sessionTemplate.selectList("hireLocationSqlMap.getHireLocationComboListForTimecard", parameterMap);
		return hireLocationComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer checkHireLocationById(Integer hireLocationId) {
		Integer checkHireLocationId = sessionTemplate.selectOne("hireLocationSqlMap.checkHireLocationExists", hireLocationId);
		return checkHireLocationId;
	}

}
