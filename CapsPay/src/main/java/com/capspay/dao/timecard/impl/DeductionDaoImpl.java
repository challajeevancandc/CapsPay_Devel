package com.capspay.dao.timecard.impl;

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

import com.capspay.dao.timecard.DeductionDao;
import com.capspay.dto.batch.TimecardDeductionDto;
import com.capspay.dto.combo.DeductionTypeComboDto;
import com.capspay.dto.combo.W2CodeTypeDto;
import com.capspay.model.batch.TimecardDeduction;
import com.capspay.model.eor.BillingDeduction;

@Repository
public class DeductionDaoImpl implements DeductionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<TimecardDeductionDto> getTimecardDeductionList(Long timecardHeaderId) {
		logger.info("DeductionDaoImpl -> getTimecardDeductionList");
		List<TimecardDeductionDto> deductionList = new ArrayList<TimecardDeductionDto>();
		deductionList = sessionTemplate.selectList("deductionSqlMap.getTimecardDeductionList", timecardHeaderId);
		return deductionList;
	}
	
	@Override
	public List<DeductionTypeComboDto> getTimecardDeductionTypeComboList(String deductionTypeSearch, Integer isBillableDeduction) {
		logger.info("DeductionDaoImpl -> getTimecardDeductionTypeComboList");
		List<DeductionTypeComboDto> deductionTypeList = new ArrayList<DeductionTypeComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("deductionTypeSearch", deductionTypeSearch);
		params.put("isBillableDeduction", isBillableDeduction);
		deductionTypeList = sessionTemplate.selectList("deductionSqlMap.getTimecardDeductionTypeComboList", params);
		return deductionTypeList;
	}
	
	@Override
	public TimecardDeduction saveOrUpdateTimecardDeduction(TimecardDeduction timecardDeduction) {
		logger.info("DeductionDaoImpl -> saveOrUpdateTimecardDeduction");
		timecardDeduction =  entityManager.merge(timecardDeduction);
		entityManager.flush();
		return timecardDeduction;
	}
	
	@Override
	public void saveOrUpdateBillingDeduction(BillingDeduction billingDeduction) {
		logger.info("DeductionDaoImpl -> saveOrUpdateTimecardDeduction");
		entityManager.merge(billingDeduction);
		entityManager.flush();
	}
	
	@Override
	public List<W2CodeTypeDto> getW2CodeTypeDtoList() {
		logger.info("DeductionDaoImpl -> getW2CodeTypeDtoList");
		List<W2CodeTypeDto> deductionTypeList = new ArrayList<W2CodeTypeDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		deductionTypeList = sessionTemplate.selectList("deductionSqlMap.getW2CodeTypeDtoList", params);
		return deductionTypeList;
	}

	public List<Map<String, Object>> getDeductionsTypes(String deduction,String calcBy) throws Exception {
		logger.info("DeductionTypeDaoImpl -> getDeductionsTypes deduction : " + deduction + " calcBy : " + calcBy);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("deduction", deduction);
		params.put("calcBy", calcBy);
		return sessionTemplate.selectList("deductionTypeSqlMap.getAllDeductions", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public Integer verifyNegativeAdjustment(Long timecardHeaderId){
		logger.info("DeductionDaoImpl -> verifyNegativeAdjustment");
		Integer result = 0;
		result = sessionTemplate.selectOne("deductionSqlMap.verifyNegativeAdjustment", timecardHeaderId);
		return result = result != null?result:0;
	}
	
}
