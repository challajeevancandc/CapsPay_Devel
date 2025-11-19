package com.capspay.dao.setup.impl;

import com.capspay.dao.setup.FeeTypeGroupDao;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeTypeGroup;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * DAO implementation for FeeTypeGroup operations
 * Uses MyBatis for queries and JPA for persistence
 * Returns entities only - DTOs are created in service layer
 *
 * @author CAPSPay
 */
@Repository
public class FeeTypeGroupDaoImpl implements FeeTypeGroupDao {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	private final SqlSessionTemplate sessionTemplate;

	/**
	 * Constructor-based injection
	 *
	 * @param sessionTemplate SqlSessionTemplate
	 */
	public FeeTypeGroupDaoImpl(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	/**
	 * Get all fee type groups using MyBatis
	 */
	@Override
	public List<FeeTypeGroup> findAllFeeTypeGroups() {
		logger.debug("FeeTypeGroupDaoImpl -> findAllFeeTypeGroups");
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findAllActive");
	}

	/**
	 * Find fee type entity by ID using MyBatis
	 */
	@Override
	public FeeTypeGroup findByFeeType(Integer feeTypeId) {
		return sessionTemplate.selectOne("feeTypeGroupSqlMap.findByFeeType", feeTypeId);
	}

	/**
	 * Find multiple fee type entities by their IDs using MyBatis
	 */
	@Override
	public List<FeeType> findFeeTypesByIds(List<Integer> feeTypeIds) {
		logger.debug("FeeTypeGroupDaoImpl -> findFeeTypesByIds count: {}", feeTypeIds != null ? feeTypeIds.size() : 0);
		if (feeTypeIds == null || feeTypeIds.isEmpty()) {
			return Collections.emptyList();
		}
		Map<String, Object> parameterMap = new HashMap<>();
		parameterMap.put("feeTypeIds", feeTypeIds);
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findFeeTypesByIds", parameterMap);
	}

	/**
	 * Save or update fee type group using JPA
	 */
	@Override
	public FeeTypeGroup saveOrUpdateFeeTypeGroup(FeeTypeGroup feeTypeGroup) {
		logger.debug("FeeTypeGroupDaoImpl -> saveOrUpdateFeeTypeGroup feeTypeGroupId: {}",
			feeTypeGroup.getFeeTypeGroupId());
		feeTypeGroup = entityManager.merge(feeTypeGroup);
		entityManager.flush();
		return feeTypeGroup;
	}

	/**
	 * Get fee types not associated to any fee type group using MyBatis
	 */
	@Override
	public List<FeeType> findFeeTypesNotInGroup(Integer feeTypeGroupId) {
		logger.debug("FeeTypeGroupDaoImpl -> findFeeTypesNotInGroup feeTypeGroupId: {}", feeTypeGroupId);
		Map<String, Object> parameterMap = new HashMap<>();
		parameterMap.put("feeTypeGroupId", feeTypeGroupId);
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findFeeTypesNotInGroup", parameterMap);
	}

	/**
	 * Get all non-deleted fee type groups using MyBatis
	 */
	@Override
	public List<FeeTypeGroup> findAllActive() {
		logger.debug("FeeTypeGroupDaoImpl -> findAllActive");
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findAllActive");
	}

	/**
	 * Find fee type groups by multiple fee type IDs using MyBatis
	 */
	@Override
	public List<FeeTypeGroup> findByFeeTypeIds(List<Integer> feeTypeIds) {
		logger.debug("FeeTypeGroupDaoImpl -> findByFeeTypeIds count: {}", feeTypeIds != null ? feeTypeIds.size() : 0);
		if (feeTypeIds == null || feeTypeIds.isEmpty()) {
			return Collections.emptyList();
		}
		Map<String, Object> parameterMap = new HashMap<>();
		parameterMap.put("feeTypeIds", feeTypeIds);
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findByFeeTypeIds", parameterMap);
	}

	/**
	 * Bulk soft-delete fee type groups using MyBatis with audit support
	 */
	@Override
	public int bulkSoftDelete(List<Integer> groupIds, Integer userId) {
		logger.debug("FeeTypeGroupDaoImpl -> bulkSoftDelete count: {}, userId: {}",
				groupIds != null ? groupIds.size() : 0, userId);
		if (groupIds == null || groupIds.isEmpty()) {
			return 0;
		}
		Map<String, Object> parameterMap = new HashMap<>();
		parameterMap.put("groupIds", groupIds);
		parameterMap.put("updateUser", userId);
		return sessionTemplate.update("feeTypeGroupSqlMap.bulkSoftDelete", parameterMap);
	}

	/**
	 * Validate if fee types exist using MyBatis
	 */
	@Override
	public List<Integer> findExistingFeeTypeIds(List<Integer> feeTypeIds) {
		logger.debug("FeeTypeGroupDaoImpl -> findExistingFeeTypeIds count: {}", feeTypeIds != null ? feeTypeIds.size() : 0);
		if (feeTypeIds == null || feeTypeIds.isEmpty()) {
			return Collections.emptyList();
		}
		Map<String, Object> parameterMap = new HashMap<>();
		parameterMap.put("feeTypeIds", feeTypeIds);
		return sessionTemplate.selectList("feeTypeGroupSqlMap.findExistingFeeTypeIds", parameterMap);
	}
}

