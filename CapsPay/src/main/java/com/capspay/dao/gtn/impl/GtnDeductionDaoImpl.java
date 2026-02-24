package com.capspay.dao.gtn.impl;

import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.dao.common.CommonDao;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.apache.commons.lang3.exception.ExceptionUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.gtn.GtnDeductionDao;
import com.capspay.dto.timecard.EmployeeTotalsForPeriodDto;
import com.capspay.dto.timecard.HtgCurrentPeriodDeductionDto;
import com.capspay.dto.timecard.HtgDeductionDto;
import com.capspay.dto.timecard.VacationHolidayGross;

@Repository
public class GtnDeductionDaoImpl implements GtnDeductionDao {

	private static final Logger logger = LoggerFactory.getLogger(GtnDeductionDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

    @Autowired
    private CommonDao commonDao;

	@Override
	public Integer deleteBillingFeesForBillableDeduction(Long invoiceGroupId) {
		logger.info("GtnDeductionDaoImpl -> deleteBillingFeesForBillableDeduction");
		
		return sessionTemplate.update("gtnDeductionSqlMap.deleteBillingFeesForBillableDeduction", invoiceGroupId);
	}

	@Override
	public List<HtgDeductionDto> getGtnDeductionList(Long invoiceGroupId, String payDate) {
		logger.info("GtnDeductionDaoImpl -> getGtnDeductionList");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectList("gtnDeductionSqlMap.getGtnDeductionList", params);
	}

	@Override
	public List<EmployeeTotalsForPeriodDto> getEmployeeTotalsForPeriod(Long invoiceGroupId, Long timecardHeaderId, Integer eorEmployeeId, Integer contractUnionId, Integer employeeTypeId, Integer unionLocalId, Integer workPeriod, String effectiveDate, Integer contractUnionDeductionId,Integer deductionTypeId) {
		logger.info("GtnDeductionDaoImpl -> getEmployeeTotalsForPeriod");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("contractUnionId", contractUnionId == null || contractUnionId == 0 ? null : contractUnionId);
		params.put("employeeTypeId", employeeTypeId);
		params.put("unionLocalId", unionLocalId);
		params.put("workPeriod", workPeriod);
		params.put("effectiveDate", effectiveDate);
				
		if (contractUnionDeductionId != null && contractUnionDeductionId > 0) {
			params.put("deductionTypeId", deductionTypeId);
			return sessionTemplate.selectList("gtnDeductionSqlMap.getEmployeeTotalsForPeriodForUnionDeductions", params);
		} else {
			return sessionTemplate.selectList("gtnDeductionSqlMap.getEmployeeTotalsForPeriod", params);
		}
	}

	@Override
	public HtgCurrentPeriodDeductionDto getSumOfDeductionForCurrentPeriod(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, Integer workPeriod, String payDate) {
		logger.info("GtnDeductionDaoImpl -> getSumOfDeductionForCurrentPeriod");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("workPeriod", workPeriod);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getSumOfDeductionForCurrentPeriod", params);
	}

	@Override
	public HtgCurrentPeriodDeductionDto getSumOfDeductionMtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate) {
		logger.info("GtnDeductionDaoImpl -> getSumOfDeductionMtd");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getSumOfDeductionMtd", params);
	}

	@Override
	public HtgCurrentPeriodDeductionDto getSumOf401KDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer symmetryTaxId, String payDate, Integer deductionTypeId) {
		logger.info("GtnDeductionDaoImpl -> getSumOf401KDeductionYtd");

		Map<String, Object> params = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("symmetryTaxId", symmetryTaxId);
		params.put("payDate", payDate);
		params.put("deductionTypeId", deductionTypeId);
		
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getSumOf401KDeductionYtd", params);
	}

	@Override
	public HtgCurrentPeriodDeductionDto getSumOfDeductionYtd(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId,  String payDate, Integer deductionTypeId, Integer contractUnionDeductionId) {
		logger.info("GtnDeductionDaoImpl -> getSumOfDeductionYtd");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("payDate", payDate);
		params.put("deductionTypeId", deductionTypeId);
		
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getSumOfDeductionYtd", params);
	}

	@Override
	public HtgCurrentPeriodDeductionDto getSumOfDeductionLtd(Integer eorEmployeeId, Integer eorEmployeeDeductionId, Integer contractUnionDeductionId, String payDate) {
		logger.info("GtnDeductionDaoImpl -> getSumOfDeductionLtd");
		
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
		params.put("contractUnionDeductionId", contractUnionDeductionId);
		params.put("payDate", payDate);
		
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getSumOfDeductionLtd", params);
	}
	
	@Override
	public void deleteTimecardDeductionsByInvoiceGroup(Long invoiceGroupId, Integer updateUser) {
		Map<String, Object> params  = new HashMap<String, Object>();
		params.put("invoiceGroupId", invoiceGroupId);
		params.put("updateUser", updateUser);
		sessionTemplate.update("gtnDeductionSqlMap.deleteTimecardDeductionsByInvoiceGroup", params);
	}

	@Override
	public VacationHolidayGross getVacationHolidayGross(Long timecardHeaderId) {
		return sessionTemplate.selectOne("gtnDeductionSqlMap.getVacationHolidayGross", timecardHeaderId);
	}

	@Override
	public Map<String, Object> getPayPeriodAndPayPeriodDate(Integer eorEmployeeDeductionId, Integer eorEmployeeId, Integer clientId)
	{
		try{
            ObjectMapper mapper = new ObjectMapper();
			Map<String, Integer> checkParams = new HashMap<>();
            checkParams.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
            checkParams.put("eorEmployeeId", eorEmployeeId);
            Map<String, Object> getPayPeriodDetails = new HashMap<>();
            commonDao.saveAPILog("getPayPeriodAndPayPeriodDate","Check For Pay Period Details", "Query 1 Started : getPayPeriodAndPayPeriodDate | Params : "+ mapper.writeValueAsString(checkParams),null);
            getPayPeriodDetails = sessionTemplate.selectOne("gtnDeductionSqlMap.getPayPeriodAndPayPeriodDate", checkParams);
            if (getPayPeriodDetails != null && !getPayPeriodDetails.isEmpty()) {
                commonDao.saveAPILog("getPayPeriodAndPayPeriodDate","Check For Pay Period Details", "Query 1 Completed | Result : "+ mapper.writeValueAsString(getPayPeriodDetails),null);
                return getPayPeriodDetails;
            } else {
                commonDao.saveAPILog("getPayPeriodAndPayPeriodDate","Fallback Query Execution","Query 2 Started : getClientPayPeriodDetails | clientId : "+ clientId,null);
                getPayPeriodDetails = sessionTemplate.selectOne("gtnDeductionSqlMap.getClientPayPeriodDetails", clientId);
                commonDao.saveAPILog("getPayPeriodAndPayPeriodDate","Fallback Query Execution","Query 2 Completed | Result : "+ mapper.writeValueAsString(getPayPeriodDetails),null);
            }
            return getPayPeriodDetails;
		}catch (Exception e) {
            commonDao.saveAPILog("getPayPeriodAndPayPeriodDate","Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e),null);
			return null;
		}

	}

	@Override
	public BigDecimal getEmployeeFlatDeductedAmount(Long invoiceGroupId, Integer eorEmployeeId, Integer eorEmployeeDeductionId, String startPayPeriodDate, String endPayPeriodDate, Integer clientId){
		try{
            ObjectMapper mapper = new ObjectMapper();
			Map<String, Object> params  = new HashMap<String, Object>();
			params.put("invoiceGroupId", invoiceGroupId);
			params.put("eorEmployeeId", eorEmployeeId);
			params.put("eorEmployeeDeductionId", eorEmployeeDeductionId);
			params.put("startPayPeriodDate", startPayPeriodDate);
			params.put("endPayPeriodDate", endPayPeriodDate);
			params.put("clientId", clientId);
            BigDecimal flatDeductedAmount;
            commonDao.saveAPILog("getEmployeeFlatDeductedAmount","Params before execution", "params are : "+ mapper.writeValueAsString(params),null);
            flatDeductedAmount = sessionTemplate.selectOne("gtnDeductionSqlMap.getEmployeeFlatDeductedAmount", params);
            commonDao.saveAPILog("getEmployeeFlatDeductedAmount","Value received", "Result After query execution : " +flatDeductedAmount,null);
			return flatDeductedAmount;
		}catch (Exception e) {
            commonDao.saveAPILog("getEmployeeFlatDeductedAmount","Exception", "Exception Occured due to : "+ ExceptionUtils.getStackTrace(e),null);
			return null;
		}
	}
}