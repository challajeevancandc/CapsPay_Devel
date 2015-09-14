package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.CostGroupDao;
import com.capspay.model.setup.CostGroup;

/**
 * DB layer for cc_cost_group(CostGroup) table
 * 
 * @author svangara
 * 
 */
@Repository
public class CostGroupDaoImpl implements CostGroupDao {
	private static final Logger logger = LoggerFactory
			.getLogger(CostGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<CostGroup> getCostGroupList(Long eorId) {
		logger.info("CostGroupDaoImpl -> getCostGroupList");
		List<CostGroup> costGroupList = new ArrayList<CostGroup>();
		try {
			Query resultQuery = entityManager.createNamedQuery(CostGroup.GET_COST_GROUP_LIST_BY_EOR);
			resultQuery.setParameter("eorId", eorId);
			costGroupList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupList;
	}

	/**
	 * saving or update CostGroup data to database .
	 */
	@Override
	public CostGroup saveOrUpdateCostGroup(CostGroup costGroup) {
		
		logger.info("CostGroupDaoImpl -> saveOrUpdateCostGroup");
		try {
			costGroup = entityManager.merge(costGroup);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroup;

	}

	/**
	 * to get the all CostGroup combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<CostGroup> getCostGroupComboList(Long eorId, String filterParam) {
		logger.info("CostGroupDaoImpl -> getCostGroupComboList");
		
		List<CostGroup> costGroupComboList = new ArrayList<CostGroup>();
		try {
			Query resultQuery = entityManager.createNamedQuery(CostGroup.GET_COST_GROUP_COMBO_LIST_BY_EOR);
			resultQuery.setParameter("eorId", eorId);
			costGroupComboList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
