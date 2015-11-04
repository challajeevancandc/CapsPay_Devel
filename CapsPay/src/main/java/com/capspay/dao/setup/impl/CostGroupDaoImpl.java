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
 * DB layer for cc_cost_group(CostGroup) table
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
	public List<CostGroupDto> getCostGroupList(Long eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter) {
		logger.info("PaymentTypeDaoImpl -> getCostGroupList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("startIndex", startIndex);
		return sessionTemplate.selectList("costGroupSqlMap.getCostGroupList", params);
	}

	public Long getTotalCostGroup(Long eorId) {
		return sessionTemplate.selectOne("costGroupSqlMap.getTotalCostGroup", eorId);
	}

	/**
	 * saving or update CostGroup data to database .
	 */
	@Override
	public CostGroup saveOrUpdateCostGroup(CostGroup costGroup) {
		
		logger.info("CostGroupDaoImpl -> saveOrUpdateCostGroup");
		costGroup = entityManager.merge(costGroup);
		return costGroup;

	}

	/**
	 * to get the all CostGroup combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	public List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupId) {
		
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
	public void copyCostGroup(Long oldCostCodeGroupId, Long costCodeGroupId, Long updateUser) {
		logger.info("CostGroupDaoImpl -> copyCostGroup");
		Query query = entityManager.createNativeQuery("EXEC usp_copy_costcode :oldCostCodeGroupId, :costCodeGroupId, :updateUser");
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
