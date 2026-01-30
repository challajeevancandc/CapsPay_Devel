package com.capspay.dao.projects.impl;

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

import com.capspay.dao.projects.ProjectLocationDao;
import com.capspay.dto.combo.LocationComboDto;
import com.capspay.dto.combo.ProjectLocationComboDto;
import com.capspay.dto.projects.CoordinatorDataDto;
import com.capspay.dto.projects.ProjectLocationDto;
import com.capspay.model.projects.ProjectLocation;

@Repository
public class ProjectLocationDaoImpl implements ProjectLocationDao {
	public static final Logger logger = LoggerFactory.getLogger(ProjectLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;
	
	@Override
	public ProjectLocation findById(Integer id) {
		return sessionTemplate.selectOne("projectLocationSqlMap.getById", id);
	}

	@Override
	public List<ProjectLocationDto> getProjectLocationData(String state) {
		logger.info("ProjectLocationDaoImpl -> getProjectLocationData");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("state", state);
		
		return sessionTemplate.selectList("projectLocationSqlMap.getProjectLocationData", params);
	}

	@Override
	public List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer isExternalUser) {
		logger.info("ProjectLocationDaoImpl -> getProjectLocationList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("isExternalUser", isExternalUser);
		return sessionTemplate.selectList("projectLocationSqlMap.getProjectLocationList", params);
	}
	
	@Override
	public ProjectLocation saveOrUpdateProjectLocationApi(ProjectLocation projectLocation) {
		logger.info("ProjectLocationDaoImpl -> saveOrUpdateProjectLocationApi");
		projectLocation = entityManager.merge(projectLocation);
		return projectLocation;
	}

	@Override
	public ProjectLocation saveOrUpdateProjectLocation(ProjectLocation projectLocation) {
		logger.info("ProjectLocationDaoImpl -> saveOrUpdateProjectLocation");
		projectLocation = entityManager.merge(projectLocation);
		return projectLocation;
	}

	@Override
	public void insertAllLocations(Integer projectId, Integer updateUser, String source) {
		logger.info("ProjectLocationDaoImpl -> insertAllLocations");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("updateUser", updateUser);
		parameter.put("projectId", projectId);
		parameter.put("source",source);
		sessionTemplate.insert("projectLocationSqlMap.insertAllLocations", parameter);
	}
	
	@Override
	public List<LocationComboDto> getClientWorkLocationList(Integer clientId, Integer contractTypeId,Integer isExternalUser) {
		logger.info("ProjectLocationDaoImpl -> getProjectLocationList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("isExternalUser", isExternalUser);
		params.put("contractTypeId", contractTypeId);
		
		return sessionTemplate.selectList("projectLocationSqlMap.getClientWorkLocationList", params);
	}
	
	@Override
	public List<ProjectLocationDto> getProjectWorkLocationComboList(Integer projectId, Integer isExternalUser) {
		logger.info("ProjectLocationDaoImpl -> getProjectWorkLocationComboList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("isExternalUser", isExternalUser);
		return sessionTemplate.selectList("projectLocationSqlMap.getProjectWorkLocationComboList", params);
	}

	@Override
	public Integer checkIsExistingZip(Integer projectId, String zip, Integer projectLocationId) {
		logger.info("ProjectLocationDaoImpl -> checkDuplicateCoOrdinator");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("zip", zip);
		params.put("projectLocationId", projectLocationId);
		return sessionTemplate.selectOne("projectLocationSqlMap.checkIsExistingZip", params);
	}
	
	@Override
	public List<ProjectLocationComboDto> getProjectLocationComboList(Integer projectId, Integer isExternalUser) {
		logger.info("ProjectLocationDaoImpl -> getProjectLocationComboList projectId: "+projectId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("isExternalUser", isExternalUser);
		return sessionTemplate.selectList("projectLocationSqlMap.getProjectLocationComboList", params);
	}
	
	@Override
	public String getGeoCodeByProjectLocationId(int projectLocationId) {
		logger.info("ProjectLocationDaoImpl -> getGeoCodeByProjectLocationId");
		return sessionTemplate.selectOne("projectLocationSqlMap.getGeoCodeByProjectLocationId", projectLocationId);
	}
	
	
	public  List<CoordinatorDataDto> getClientCoOrdinatorEmailsByProjectId(Integer projectId) {
		logger.info("ProjectLocationDaoImpl -> getClientCoOrdinatorEmailsByProjectId");
		return sessionTemplate.selectList("projectLocationSqlMap.getClientCoOrdinatorEmailsByProjectId", projectId);
	}
	
	@Override
	public String getSymmetryGeoCode(final String zipCode) {
		return sessionTemplate.selectOne("projectLocationSqlMap.getSymmetryGeoCode", zipCode);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
	
	@Override
	public Map<String,String> getProjectLocationId(Integer projectId, String zip, Integer locationId) {
		logger.info("ProjectLocationDaoImpl -> checkDuplicateCoOrdinator");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("zip", zip);
		params.put("locationId", locationId);
		return sessionTemplate.selectOne("projectLocationSqlMap.getProjectLocationId", params);
	}
	
	@Override
	public Integer IsProjectLocationInUse(Integer projectLocationId, Integer isExternalUser) {
		logger.info("ProjectLocationDaoImpl -> IsProjectLocationInUse");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectLocationId", projectLocationId);
		params.put("isExternalUser", isExternalUser);
		return sessionTemplate.selectOne("projectLocationSqlMap.IsProjectLocationInUse", params);
	}
	
	@Override
	public Integer isLocationAvailable(Integer projectId, Integer locationId, Integer isExternalUser) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("locationId", locationId);
		params.put("projectId", projectId);
		params.put("isExternalUser", isExternalUser);
		return sessionTemplate.selectOne("projectLocationSqlMap.isLocationAvailable", params);
	}
	  @Override
		public List<ProjectLocationDto> getProjectLocationList(Integer projectId, Integer projectLocationId,Integer isExternalUser) {
			logger.info("ProjectLocationDaoImpl -> getProjectLocationList");
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("projectId", projectId);
			params.put("projectLocationId", projectLocationId);
			params.put("isExternalUser", isExternalUser);
			return externalRSessionTemplate.selectList("projectLocationSqlMap.getProjectLocationDataList", params);
		}
	  
	  @Override
	public ProjectLocationDto getProjectLocationMapping(Integer projectId,Integer locationId,Integer isExternalUser)
	  {
		  logger.info("ProjectLocationDaoImpl -> getProjectLocationList");
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("projectId", projectId);
			params.put("locationId", locationId);
			params.put("isExternalUser", isExternalUser);
			return sessionTemplate.selectOne("projectLocationSqlMap.getProjectLocationMapping", params);
	  }
	  @Override
		public void deleteProjectLocationDetails(Integer projectLocationId, Integer deleted, Integer userId) {
		  //TODO:Implement entity merge;
			Map<String, Object> params = new HashMap<String, Object>();
			params.put("projectLocationId", projectLocationId);
			params.put("deleted", deleted);
			params.put("userId",userId);
			sessionTemplate.update("projectLocationSqlMap.deleteProjectLocationDetails", params);
		}

	@Override
	public Integer isProjectLocationAvaliable (Integer projectId, Integer projectlocationId){
		logger.info("ProjectLocationDaoImpl -> isProjectLocationAvaliable");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("projectLocationId", projectlocationId);
		Integer isProjectLocationAvaliable;
		isProjectLocationAvaliable = sessionTemplate.selectOne("projectLocationSqlMap.isProjectLocationAvaliable", params);
		if(isProjectLocationAvaliable == null) {
			return 0;
		} else {
			return isProjectLocationAvaliable;
		}
	}

	@Override
	public List<Map<String,Object>> getProjectLocationsByParams(Integer projectId,String searchString) {
		logger.info("ProjectLocationDaoImpl -> getProjectLocationList projectId: "+projectId);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("searchString", searchString);
		return externalRSessionTemplate.selectList("projectLocationSqlMap.getProjectLocationsByParams", params);
	}

	public ProjectLocationDto getProjectLocationByProjectLocationId(Integer projectLocationId, Integer projectId, String locationCode, String zip) throws Exception{
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectLocationId", projectLocationId);
		params.put("projectId", projectId);
		params.put("locationCode", locationCode);
		params.put("zip", zip);
		return externalRSessionTemplate.selectOne("projectLocationSqlMap.getProjectLocationByProjectLocationId", params);
	}

	@Override
	public List<ProjectLocationDto> getProjectLocationByParams(Integer projectId, String zipCode, String city, String state) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("projectId", projectId);
		params.put("zipCode", zipCode);
		params.put("city", city);
		params.put("state", state);
		return externalRSessionTemplate.selectList("projectLocationSqlMap.getProjectLocationByParams", params);
	}

	@Override
	public List<Map<String, Object>> getZipAndLocationByCityAndState(String city, String state) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("city", city);
		params.put("state", state);
		return externalRSessionTemplate.selectList("projectLocationSqlMap.getZipAndLocationByCityAndState", params);
	}

    @Override
    public ProjectLocationDto getLocationDetailsByZipAndContractId(String zip, Integer contractId) {
        Map<String, Object> params = new HashMap<String, Object>();
        params.put("zip", zip);
        params.put("contractId", contractId);
        return externalRSessionTemplate.selectOne("projectLocationSqlMap.getLocationDetailsByZipAndContractId", params);
    }
}
