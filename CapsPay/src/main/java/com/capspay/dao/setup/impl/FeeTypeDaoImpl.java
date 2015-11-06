package com.capspay.dao.setup.impl;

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

import com.capspay.dao.setup.FeeTypeDao;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;
/**
 * DB layer for cf_fee_type(FeeType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class FeeTypeDaoImpl implements FeeTypeDao {

	private static final Logger logger = LoggerFactory.getLogger(FeeTypeDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	
	@Override
	public List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection,String filter) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeList");
		return sessionTemplate.selectList("feeTypeSqlMap.getFeeTypeList", startIndex);
	}

	public Long getTotalFeeType(String filter) {
		Query resultQuery = entityManager.createNamedQuery(FeeType.GET_FEE_TYPE_COUNT);
		Long feeTypeCount = (Long) resultQuery.getSingleResult();
		return feeTypeCount;
	}

	/**
	 * saving or update FeeType data to database .
	 */
	@Override
	public FeeType saveOrUpdateFeeType(FeeType feeType) {
		feeType = entityManager.merge(feeType);
		return feeType;
	}

	/**
	 * to get the all FeeType combo list
	 * 
	 */

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Long feeTypeId, Integer isGlBreakdown) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeComboList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("feeType", feeType);
		parameterMap.put("feeTypeId", feeTypeId);
		parameterMap.put("isGlBreakdown", isGlBreakdown);
		return sessionTemplate.selectList("feeTypeComboSqlMap.getFeeTypeComboList", parameterMap);
	}
	
	@Override
	public void deleteAllFeeWorkersCompensations(final Long feeTypeId) {
		sessionTemplate.update("feeTypeSqlMap.deleteAllFeeWorkersCompensations", feeTypeId);
	}

	@Override
	public FeeWorkersCompensation saveFeeWorkersCompensation(FeeWorkersCompensation feeWorkersCompensation) {
		feeWorkersCompensation = entityManager.merge(feeWorkersCompensation);
		return feeWorkersCompensation;
	}
	
	@Override
	public List<FeeWorkersCompensationDto> getFeeWcCompList(Long feeTypeId) {
		logger.info("FeeTypeDaoImpl -> getFeeWcCompList");
		return sessionTemplate.selectList("feeTypeSqlMap.getFeeWcCompList", feeTypeId);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
