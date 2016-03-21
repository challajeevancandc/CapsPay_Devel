package com.capspay.dao.timecard.impl;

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

import com.capspay.dao.timecard.HtgDeductionDao;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.model.batch.TimecardDeduction;

@Repository
public class HtgDeductionDaoImpl implements HtgDeductionDao {
	
	private static final Logger logger = LoggerFactory.getLogger(HtgDeductionDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public Integer deleteOneTimeDeductions(Long batchId, Long timecardHeaderId, Integer updateUser) {
		logger.info("HtgDeductionDaoImpl -> deleteOneTimeDeductions");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		
		return sessionTemplate.update("htgDeductionSqlMap.deleteOneTimeDeductions", params);
	}

	@Override
	public List<HtgDeductionDto> getAllDedcutionsByBatch(Long batchId, Long timecardHeaderId, String payDate) {
		logger.info("HtgDeductionDaoImpl -> getAllDedcutionsByBatch");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectList("htgDeductionSqlMap.getAllDedcutionsByBatch", params);
	}

	@Override
	public List<HtgCurrentPeriodDeductionDto> getTotalDeductionLimitOfCurrentWorkPeriod(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId, Integer workPeriod) {
		logger.info("HtgDeductionDaoImpl -> getTotalDeductionLimitOfCurrentWorkPeriod");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("batchDeductionId", batchDeductionId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("workPeriodD", workPeriod);
		
		return sessionTemplate.selectList("htgDeductionSqlMap.getTotalDeductionLimitOfCurrentWorkPeriod", params);
	}

	@Override
	public List<HtgCurrentPeriodDeductionDto> getTotalDeductionMTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId) {
		logger.info("HtgDeductionDaoImpl -> getTotalDeductionMTDLimit");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("batchDeductionId", batchDeductionId);
		params.put("eorEmployeeId", eorEmployeeId);
		
		return sessionTemplate.selectList("htgDeductionSqlMap.getTotalDeductionMTDLimit", params);
	}

	@Override
	public List<HtgCurrentPeriodDeductionDto> getTotalDeductionYTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId, String payDate) {
		logger.info("HtgDeductionDaoImpl -> getTotalDeductionYTDLimit");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("batchDeductionId", batchDeductionId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectList("htgDeductionSqlMap.getTotalDeductionYTDLimit", params);
	}

	@Override
	public List<HtgCurrentPeriodDeductionDto> getTotalDeductionLTDLimit(Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer batchDeductionId, Integer eorEmployeeId) {
		logger.info("HtgDeductionDaoImpl -> getTotalDeductionLTDLimit");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("batchDeductionId", batchDeductionId);
		params.put("eorEmployeeId", eorEmployeeId);
		
		return sessionTemplate.selectList("htgDeductionSqlMap.getTotalDeductionLTDLimit", params);
	}

	@Override
	public TimecardDeduction saveOrUpdateTimecardDeduction(TimecardDeduction timecardDeduction) {
		logger.info("HtgDeductionDaoImpl -> saveOrUpdateTimecardDeduction");
		return entityManager.merge(timecardDeduction);
	}

	@Override
	public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriod(Long batchId, Long timecardHeaderId, Integer eorEmployeeId, Integer contractUnionId, Integer employeeTypeId, Integer unionLocalId, Integer workPeriod) {
		logger.info("HtgDeductionDaoImpl -> getEmployeeTotalsForPeriod");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("contractUnionId", contractUnionId);
		params.put("employeeTypeId", employeeTypeId);
		params.put("unionLocalId", unionLocalId);
		params.put("workPeriod", workPeriod);
		if (batchId > 0) {
			return sessionTemplate.selectList("htgDeductionSqlMap.getEmployeeTotalsForBatch", params);
		} else {
			// Pass Invoice GroupId
			return sessionTemplate.selectList("htgDeductionSqlMap.getEmployeeTotalsForPeriod", params);
		}
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
