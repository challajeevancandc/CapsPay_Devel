package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.PayrollHistoryDao;
import com.capspay.dto.inquiry.PayrollHistoryDeductionsDto;
import com.capspay.dto.inquiry.PayrollHistoryEarningsDto;
import com.capspay.dto.inquiry.PayrollHistoryEftInformationDto;
import com.capspay.dto.inquiry.PayrollHistoryEmployerContributionDto;
import com.capspay.dto.inquiry.PayrollHistoryFedaralDto;
import com.capspay.dto.inquiry.PayrollHistoryLocalDto;
import com.capspay.dto.inquiry.PayrollHistoryStateDto;
import com.capspay.dto.inquiry.PayrollHistoryW4InformationDto;

@Repository
public class PayrollHistoryDaoImpl implements PayrollHistoryDao {
	
	private static final Logger logger = LoggerFactory.getLogger(PayrollHistoryDaoImpl.class);
	
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Override
	public List<PayrollHistoryDeductionsDto> getPayrollHistoryDeductionsList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryDeductionsList");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", paySheetId);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectList("payrollHistorySqlMap.getPayrollHistoryDeductionsList", parameter);
	}

	@Override
	public PayrollHistoryEarningsDto getPayrollHistoryEarningsDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryEarningsDetails");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", null);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", "".equalsIgnoreCase(checkDateFrom) ? null : checkDateFrom);
		parameter.put("checkDateTo", "".equalsIgnoreCase(checkDateTo) ? null : checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectOne("payrollHistorySqlMap.getPayrollHistoryEarningsDetails", parameter);
	}

	@Override
	public List<PayrollHistoryEftInformationDto> getPayrollHistoryEtfInformationDetails(Integer eorEmployeeId) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryEtfInformationDetails");
		
		return rptSessionTemplate.selectList("payrollHistorySqlMap.getPayrollHistoryEtfInformationDetails", eorEmployeeId);
	}

	@Override
	public PayrollHistoryFedaralDto getPayrollHistoryFedaralDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryFedaralDetails");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", paySheetId);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectOne("payrollHistorySqlMap.getPayrollHistoryFedaralDetails", parameter);
	}

	@Override
	public List<PayrollHistoryLocalDto> getPayrollHistoryLocalDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryLocalDetailList");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", paySheetId);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectList("payrollHistorySqlMap.getPayrollHistoryLocalDetailList", parameter);
	}

	@Override
	public List<PayrollHistoryStateDto> getPayrollHistoryStateDetailList(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryStateDetailList");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", paySheetId);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectList("payrollHistorySqlMap.getPayrollHistoryStateDetailList", parameter);
	}

	@Override
	public List<PayrollHistoryW4InformationDto> getPayrollHistoryW4InformationDetail(Integer eorEmployeeId, Integer checkNumber) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryW4InformationDetail");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("checkNumber", checkNumber);
		return rptSessionTemplate.selectList("payrollHistorySqlMap.getPayrollHistoryW4InformationDetail", parameter);
	}

	@Override
	public PayrollHistoryEmployerContributionDto getPayrollHistoryFedaralemployeeContributionDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) {
		logger.info("PayrollHistoryDaoImpl -> getPayrollHistoryFedaralemployeeContributionDetails");

		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorEmployeeId", eorEmployeeId);
		parameter.put("paySheetId", paySheetId);
		parameter.put("checkNumber", checkNumber);
		parameter.put("isAllCheckDates", isAllCheckDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("taxYear", taxYear);
		parameter.put("quarter", quarter);
		
		return rptSessionTemplate.selectOne("payrollHistorySqlMap.getPayrollHistoryFedaralemployeeContributionDetails", parameter);
	}

}
