package com.capspay.dao.inquiry.impl;

import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.EmployeeInquiryDao;
import com.capspay.dto.batch.OccupationcodeComboDto;
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.inquiry.ClientInquiryDto;
import com.capspay.dto.inquiry.EmployeeBatchInquiryDto;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.dto.inquiry.PayTypeComboDto;
import com.capspay.dto.inquiry.ProjectInquiryDto;


@Repository
public class EmployeeInquiryDaoImpl implements EmployeeInquiryDao {
	
	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryDaoImpl.class);
	
	@Autowired
	private SqlSessionTemplate sessionManager;

	@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates, 
			String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize) {
		
		logger.info("EmployeeInquiryDaoImpl -> getEmployeeInquiryList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("unionLocalId", unionLocalId);
		params.put("occupationCode", occupationCode == EMPTY_STRING ? null : occupationCode);
		params.put("payType", payType);
		params.put("batchId", batchId);
		params.put("voucherNumber", voucherNumber == EMPTY_STRING ? null : voucherNumber);
		params.put("checkNumber", checkNumber == EMPTY_STRING ? null : checkNumber);
		params.put("isAllWorkDates", isAllWorkDates);
		params.put("workStartDateFrom", workStartDateFrom == EMPTY_STRING ? null : workStartDateFrom);
		params.put("workStartDateTo", workStartDateTo == EMPTY_STRING ? null : workStartDateTo);
		params.put("isAllCheckDates", isAllCheckDates);
		params.put("checkDateFrom", checkDateFrom  == EMPTY_STRING ? null : checkDateFrom);
		params.put("checkDateTo", checkDateTo  == EMPTY_STRING ? null : checkDateTo);
		params.put("consolidatedBy", consolidatedBy);
		params.put("paymentStatus", paymentStatus);
		params.put("orderBy", sortColumn+" "+sortOrder);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		
		return sessionManager.selectList("employeeInquirySqlMap.getEmployeeInquiryDetails", params);
	}

	@Override
	public List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getClientListOfEmployee");
		return sessionManager.selectList("employeeInquirySqlMap.getClientListOfEmployee", eorEmployeeId);
	}

	@Override
	public List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) {
		logger.info("EmployeeInquiryDaoImpl -> getProjectListOfEmployee");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		return sessionManager.selectList("employeeInquirySqlMap.getProjectListOfEmployee", params);
	}

	@Override
	public List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) {
		logger.info("EmployeeInquiryDaoImpl -> getBatchListOfEmployee");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		return sessionManager.selectList("employeeInquirySqlMap.getBatchListOfEmployee", params);
	}
	
	@Override
	public List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getUnionComboDetails");
		List<UnionComboDto> unionLocalComboList = new ArrayList<UnionComboDto>();
		if (eorEmployeeId != null) {
			unionLocalComboList = sessionManager.selectList("employeeInquirySqlMap.unionLocalComboByEorEmployeeId", eorEmployeeId);
		} else if (contractType != null && contractType.length() > 0) {
			unionLocalComboList = sessionManager.selectList("employeeInquirySqlMap.unionLocalComboByContractType", contractType);
		} else {
			unionLocalComboList = sessionManager.selectList("employeeInquirySqlMap.unionLocalCombo");
		}
		return unionLocalComboList;
	}

	@Override
	public List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getPerformanceTypeComboDetails");
		List<OccupationcodeComboDto> occupationCodeList = new ArrayList<OccupationcodeComboDto>();
		/*if (contractUnionScheduleOccupationId == -1) {
			occupationCodeList = sessionManager.selectList("timecardSqlMap.getOccupationCodeList", projectEmployeeId);
		} else {
			occupationCodeList = sessionManager.selectList("employeeInquirySqlMap.performanceComboListBasedOnScheduleOccupation", projectEmployeeId);
		}*/
		occupationCodeList = sessionManager.selectList("employeeInquirySqlMap.performanceComboListBasedOnScheduleOccupation", eorEmployeeId);
		return occupationCodeList;
	}

	@Override
	public List<PayTypeComboDto> getPayTypeComboDetails(String description, Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getPayTypeTypeComboDetails");
		
		List<PayTypeComboDto> payTypeComboList = new ArrayList<PayTypeComboDto>();
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("description", description);
		
		if (eorEmployeeId != null) {
			payTypeComboList = sessionManager.selectList("employeeInquirySqlMap.payTypeComboListByEorEmployeeId", params);
		} else {
			payTypeComboList = sessionManager.selectList("employeeInquirySqlMap.payTypeComboList", description);
		}
		return payTypeComboList;
	}
	
	public void setSessionManager(SqlSessionTemplate sessionManager) {
		this.sessionManager = sessionManager;
	}
}
