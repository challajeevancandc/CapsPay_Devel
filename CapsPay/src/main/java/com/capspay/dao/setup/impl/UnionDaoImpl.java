package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.UnionDao;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.model.setup.Union;

/**
 * 
 * @author pdevi
 * 
 */
@Repository
public class UnionDaoImpl implements UnionDao {

	private static final Logger logger = LoggerFactory.getLogger(UnionDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private SqlSessionTemplate externalRSessionTemplate;

	@Autowired
	CommonDao commonDao;

	@Override
	public List<UnionDto> getUnionList() {
		logger.info("UnionDaoImpl -> getUnionList");
		commonDao.saveAPILog("getUnionList","dao call","we did not found any value in Redis for unions.",null);
		return sessionTemplate.selectList("unionSqlMap.getUnionList");
	}

	@Override
	public Union saveOrUpdateUnion(Union union) {
		logger.info("UnionDaoImpl -> saveOrUpdateUnion");
		return entityManager.merge(union);
	}

	public Integer checkUnionIsInUseOrNot(final Integer unionLocalId) {
		logger.info("UnionDaoImpl -> checkUnionIsInUseOrNot");
		return sessionTemplate.selectOne("unionSqlMap.checkUnionIsInUseOrNot", unionLocalId);
	}

	@Override
	public List<UnionComboDto> getUnionComboList(String filterParam) {
		logger.info("UnionDaoImpl -> getUnionComboList");
		List<UnionComboDto> unionComboList = new ArrayList<UnionComboDto>();
		unionComboList = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboList");
		return unionComboList;
	}

	@Override
	public List<UnionComboDto> getUnionComboListByContractType(String contractType) {
		logger.info("UnionDaoImpl -> getUnionComboListByContractType");
		List<UnionComboDto> unionComboListByContractType = new ArrayList<UnionComboDto>();
		unionComboListByContractType = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListByContractType", contractType);
		return unionComboListByContractType;
	}
	
	@Override
	public List<UnionComboDto> getUnionLocalComboListForTimecard(Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules) {
		logger.info("UnionDaoImpl -> getUnionLocalComboListForTimecard");
		List<UnionComboDto> unionLocalComboList = new ArrayList<UnionComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectId", projectId);
		parameterMap.put("locationId", locationId);
		parameterMap.put("contractType", contractType);
		parameterMap.put("isHRCSchedules", isHRCSchedules);
		unionLocalComboList = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListForTimecard", parameterMap);
		return unionLocalComboList;
	}
	@Override
	public List<UnionComboDto> getUnionComboListForDeductions(String unionId){
		logger.info("UnionDaoImpl -> getUnionComboListForDeductions");
		List<UnionComboDto> unionLocalComboList = new ArrayList<UnionComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("unionId", unionId);
//		parameterMap.put("unionLocalId", unionLocalId);
		unionLocalComboList = sessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListForDeductions", parameterMap);
		return unionLocalComboList;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<UnionComboDto> getUnionLocalComboListByParams(Integer clientId, Integer projectId, Integer locationId, String contractType, Integer isHRCSchedules) {
		List<UnionComboDto> unionLocalComboList = new ArrayList<UnionComboDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectId", projectId);
		parameterMap.put("locationId", locationId);
		parameterMap.put("contractType", contractType);
		parameterMap.put("isHRCSchedules", isHRCSchedules);
		unionLocalComboList = externalRSessionTemplate.selectList("unionLocalComboSqlMap.getUnionLocalComboListByParams", parameterMap);
		return unionLocalComboList;
	}

	@Override
	public List<Map<String, Object>> getAllUnionsByParams(String filter, Integer rowCount, Integer startIndex) throws Exception {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("filter", filter);
		params.put("rowCount", rowCount);
		params.put("startIndex", startIndex);
		commonDao.saveAPILog("getAllUnionsByParams","dao call","we did not found any value in Redis for unions.",null);
		return externalRSessionTemplate.selectList("unionLocalComboSqlMap.getAllUnionsByParams", params);
	}

	@Override
	public String getUnionIdByUnionLocalId(Integer unionLocalId){
		return externalRSessionTemplate.selectOne("unionLocalComboSqlMap.getUnionIdByUnionLocalId", unionLocalId);
	}

}
