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
	private SqlSessionTemplate rptSessionTemplate;

	@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryList(Integer eorEmployeeId, Integer clientId, Integer projectId, Integer unionLocalId, String occupationCode, Integer payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates, 
			String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize, String batchType,Integer isTaxable,Integer isWorkedHours) {
		
		logger.info("EmployeeInquiryDaoImpl -> getEmployeeInquiryList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("unionLocalId", unionLocalId);
		params.put("occupationCode", (occupationCode == null || occupationCode.equals(EMPTY_STRING)) ? null : occupationCode);
		params.put("payType", payType);
		params.put("batchId", batchId);
		params.put("voucherNumber", (voucherNumber == null || voucherNumber.equals(EMPTY_STRING)) ? null : voucherNumber);
		params.put("checkNumber", (checkNumber == null || checkNumber.equals(EMPTY_STRING)) ? null : checkNumber);
		params.put("isAllWorkDates", isAllWorkDates);
		params.put("workStartDateFrom", (workStartDateFrom == null || workStartDateFrom.equals(EMPTY_STRING)) ? null : workStartDateFrom);
		params.put("workStartDateTo", (workStartDateTo == null || workStartDateTo.equals(EMPTY_STRING)) ? null : workStartDateTo);
		params.put("isAllCheckDates", isAllCheckDates);
		params.put("checkDateFrom", (checkDateFrom == null || checkDateFrom .equals(EMPTY_STRING))  ? null : checkDateFrom);
		params.put("checkDateTo", (checkDateTo == null || checkDateTo .equals(EMPTY_STRING)) ? null : checkDateTo);
		params.put("consolidatedBy", consolidatedBy);
		params.put("paymentStatus", paymentStatus);
		params.put("orderBy", sortColumn + " " + sortOrder);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		params.put("batchType", batchType);
		params.put("isTaxable", (isTaxable != null ? isTaxable : 0));
		params.put("isWorkedHours", (isWorkedHours != null ? isWorkedHours : 0));
		return rptSessionTemplate.selectList("employeeInquirySqlMap.getEmployeeInquiryDetails", params);
	}

	@Override
	public List<ClientInquiryDto> getClientListOfEmployee(Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getClientListOfEmployee");
		return rptSessionTemplate.selectList("employeeInquirySqlMap.getClientListOfEmployee", eorEmployeeId);
	}

	@Override
	public List<ProjectInquiryDto> getProjectListOfEmployee(Integer eorEmployeeId, Integer clientId) {
		logger.info("EmployeeInquiryDaoImpl -> getProjectListOfEmployee");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		return rptSessionTemplate.selectList("employeeInquirySqlMap.getProjectListOfEmployee", params);
	}

	@Override
	public List<EmployeeBatchInquiryDto> getBatchListOfEmployee(Integer eorEmployeeId, Integer clientId, Integer projectId) {
		logger.info("EmployeeInquiryDaoImpl -> getBatchListOfEmployee");
		
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorEmployeeId", eorEmployeeId);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		return rptSessionTemplate.selectList("employeeInquirySqlMap.getBatchListOfEmployee", params);
	}
	
	@Override
	public List<UnionComboDto> getUnionComboDetails(String contractType, Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getUnionComboDetails");
		List<UnionComboDto> unionLocalComboList = new ArrayList<UnionComboDto>();
		if (eorEmployeeId != null) {
			unionLocalComboList = rptSessionTemplate.selectList("employeeInquirySqlMap.unionLocalComboByEorEmployeeId", eorEmployeeId);
		} else if (contractType != null && contractType.length() > 0) {
			unionLocalComboList = rptSessionTemplate.selectList("employeeInquirySqlMap.unionLocalComboByContractType", contractType);
		} else {
			unionLocalComboList = rptSessionTemplate.selectList("employeeInquirySqlMap.unionLocalCombo");
		}
		return unionLocalComboList;
	}

	@Override
	public List<OccupationcodeComboDto> getPerformanceTypeComboDetails(Integer eorEmployeeId) {
		logger.info("EmployeeInquiryDaoImpl -> getPerformanceTypeComboDetails");
		List<OccupationcodeComboDto> occupationCodeList = new ArrayList<OccupationcodeComboDto>();
		occupationCodeList = rptSessionTemplate.selectList("employeeInquirySqlMap.performanceComboListBasedOnScheduleOccupation", eorEmployeeId);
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
			payTypeComboList = rptSessionTemplate.selectList("employeeInquirySqlMap.payTypeComboListByEorEmployeeId", params);
		} else {
			payTypeComboList = rptSessionTemplate.selectList("employeeInquirySqlMap.payTypeComboList", description);
		}
		return payTypeComboList;
	}
}
