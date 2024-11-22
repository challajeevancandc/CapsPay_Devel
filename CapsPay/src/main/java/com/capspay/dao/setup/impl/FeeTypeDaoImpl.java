package com.capspay.dao.setup.impl;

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

import com.capspay.dao.setup.FeeTypeDao;
import com.capspay.dto.setup.FeeTypeComboDto;
import com.capspay.dto.setup.FeeTypeDto;
import com.capspay.dto.setup.FeeWorkersCompensationDto;
import com.capspay.model.setup.FeeType;
import com.capspay.model.setup.FeeWorkersCompensation;

/**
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
	public List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String orderCols, String filterParams) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("orderCols", orderCols);
		parameterMap.put("startIndex", startIndex);
		parameterMap.put("filterParams", filterParams);
		return sessionTemplate.selectList("feeTypeSqlMap.getFeeTypeList", parameterMap);
	}

	public Integer getTotalFeeType(String filterParams) {
		logger.info("FeeTypeDaoImpl -> getTotalFeeType");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("filterParams", filterParams);
		return sessionTemplate.selectOne("feeTypeSqlMap.getTotalFeeType", parameterMap);

	}

	@Override
	public FeeType saveOrUpdateFeeType(FeeType feeType) {
		logger.info("FeeTypeDaoImpl -> saveOrUpdateFeeType feeTypeId: " + feeType.getFeeTypeId());
		feeType = entityManager.merge(feeType);
		return feeType;
	}

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Integer feeTypeId, Integer isGlBreakdown, Integer isBatchFee) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeComboList");
		
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("feeType", feeType);
		parameterMap.put("feeTypeId", feeTypeId);
		parameterMap.put("isGlBreakdown", isGlBreakdown);
		
		if (isBatchFee == null) {
			return sessionTemplate.selectList("feeTypeComboSqlMap.getFeeTypeComboList", parameterMap);
		} else {
			return sessionTemplate.selectList("feeTypeComboSqlMap.getFeeTypeComboListOnlyBatch", feeType);
		}
	}

	@Override
	public void deleteAllFeeWorkersCompensations(final Integer feeTypeId) {
		logger.info("FeeTypeDaoImpl -> deleteAllFeeWorkersCompensations");
		sessionTemplate.update("feeTypeSqlMap.deleteAllFeeWorkersCompensations", feeTypeId);
	}

	@Override
	public FeeWorkersCompensation saveFeeWorkersCompensation(FeeWorkersCompensation feeWorkersCompensation) {
		logger.info("FeeTypeDaoImpl -> saveFeeWorkersCompensation");
		feeWorkersCompensation = entityManager.merge(feeWorkersCompensation);
		return feeWorkersCompensation;
	}

	@Override
	public List<FeeWorkersCompensationDto> getFeeWcCompList(Integer feeTypeId) {
		logger.info("FeeTypeDaoImpl -> getFeeWcCompList");
		return sessionTemplate.selectList("feeTypeSqlMap.getFeeWcCompList", feeTypeId);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
