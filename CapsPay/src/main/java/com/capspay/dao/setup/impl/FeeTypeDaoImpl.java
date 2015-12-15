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
	public List<FeeTypeDto> getFeeTypeList(Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortDirection, String filter) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeList");
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "FeeType";
		}
		if ((sortDirection == null) || (sortDirection.length() < 1)) {
			sortDirection = "ASC";
		}

		String orderCols = null;
		if ("FeeType".equalsIgnoreCase(sortColumn)) {
			orderCols = "t1.FEE_TYPE " + sortDirection;
		} else {
			if ("Description".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.DESCRIPTION " + sortDirection + ", t1.FEE_TYPE";
			} else if ("Rate".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.RATE " + sortDirection + ", t1.FEE_TYPE";
			} else if ("OverheadType".equalsIgnoreCase(sortColumn)) {
				orderCols = "t4.OVERHEAD_TYPE " + sortDirection
						+ ", t1.FEE_TYPE";
			} else if ("Ratetype".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.RATETYPE " + sortDirection + ", t1.FEE_TYPE";
			} else {
				orderCols = "t1.FEE_TYPE " + sortDirection;
			}
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("orderCols", orderCols);
		parameterMap.put("startIndex", startIndex);
		return sessionTemplate.selectList("feeTypeSqlMap.getFeeTypeList", parameterMap);
	}

	public Integer getTotalFeeType(String filter) {
		logger.info("FeeTypeDaoImpl -> getTotalFeeType");
		return sessionTemplate.selectOne("feeTypeSqlMap.getTotalFeeType");

	}

	@Override
	public FeeType saveOrUpdateFeeType(FeeType feeType) {
		logger.info("FeeTypeDaoImpl -> saveOrUpdateFeeType");
		feeType = entityManager.merge(feeType);
		return feeType;
	}

	@Override
	public List<FeeTypeComboDto> getFeeTypeComboList(String feeType, Integer feeTypeId, Integer isGlBreakdown) {
		logger.info("FeeTypeDaoImpl -> getFeeTypeComboList");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("feeType", feeType);
		parameterMap.put("feeTypeId", feeTypeId);
		parameterMap.put("isGlBreakdown", isGlBreakdown);
		return sessionTemplate.selectList("feeTypeComboSqlMap.getFeeTypeComboList", parameterMap);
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
