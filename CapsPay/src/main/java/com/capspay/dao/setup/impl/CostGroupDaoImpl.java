package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.model.setup.CostGroup;

/**
 * 
 * @author svangara
 * 
 */
@Repository
public class CostGroupDaoImpl implements CostGroupDao {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<CostGroupDto> getCostGroupList(Integer eorId, Integer page, Integer startIndex, Integer pageSize,  String sortParams, String filterParams) {
		logger.info("CostGroupDaoImpl -> getCostGroupList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("startIndex", startIndex);
		params.put("sortParams", sortParams);
		params.put("filterParams", filterParams);
		return sessionTemplate.selectList("costGroupSqlMap.getCostGroupList", params);
	}

	public Integer getTotalCostGroup(Integer eorId, String filterParams) {
		logger.info("CostGroupDaoImpl -> getTotalCostGroup");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("filterParams", filterParams);
		return sessionTemplate.selectOne("costGroupSqlMap.getTotalCostGroup", params);
	}

	@Override
	public CostGroup saveOrUpdateCostGroup(CostGroup costGroup) {
		logger.info("CostGroupDaoImpl -> saveOrUpdateCostGroup");
		costGroup = entityManager.merge(costGroup);
		return costGroup;

	}

	@Override
	public List<CostGroupComboDto> getCostGroupComboList(Integer eorId, String costGroup, Integer costGroupId) {
		logger.info("CostGroupDaoImpl -> getCostGroupComboList");
		List<CostGroupComboDto> costGroupComboDtoList = new ArrayList<CostGroupComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("costGroup", costGroup);
		params.put("costGroupId", costGroupId);
		costGroupComboDtoList = sessionTemplate.selectList("costGroupComboSqlMap.getCostGroupComboList", params);
		return costGroupComboDtoList;
	}

	@Override
	public void copyCostGroup(Integer oldCostCodeGroupId, Integer costCodeGroupId, Integer updateUser) {
		logger.info("CostGroupDaoImpl -> copyCostGroup");
		Query query = entityManager.createNativeQuery("EXEC capspay.usp_copy_costcode :oldCostCodeGroupId, :costCodeGroupId, :updateUser");
		query.setParameter("oldCostCodeGroupId", oldCostCodeGroupId);
		query.setParameter("costCodeGroupId", costCodeGroupId);
		query.setParameter("updateUser", updateUser);
		query.executeUpdate();
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
