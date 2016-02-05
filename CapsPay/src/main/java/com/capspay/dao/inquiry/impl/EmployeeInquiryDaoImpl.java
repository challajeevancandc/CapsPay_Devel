package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.EmployeeInquiryDao;
import com.capspay.dto.inquiry.EmployeeInquiryDto;

@Repository
public class EmployeeInquiryDaoImpl implements EmployeeInquiryDao {
	
	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryDaoImpl.class);
	
	@Autowired
	private SqlSessionTemplate sessionManager;

	@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryList(String ssn, Integer clientId, Integer projectId, Integer unionId, Integer occupationId, String payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates, 
			String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize) {
		
		logger.info("EmployeeInquiryDaoImpl -> getEmployeeInquiryList");
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		params.put("ssn", ssn);
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		params.put("unionId", unionId);
		params.put("occupationId", occupationId);
		params.put("payType", payType == "" ? null : payType);
		params.put("batchId", batchId);
		params.put("voucherNumber", voucherNumber == "" ? null : voucherNumber);
		params.put("checkNumber", checkNumber == "" ? null : checkNumber);
		params.put("isAllWorkDates", isAllWorkDates);
		params.put("workStartDateFrom", workStartDateFrom);
		params.put("workStartDateTo", workStartDateTo);
		params.put("isAllCheckDates", isAllCheckDates);
		params.put("checkDateFrom", checkDateFrom);
		params.put("checkDateTo", checkDateTo);
		params.put("consolidatedBy", consolidatedBy);
		params.put("paymentStatus", paymentStatus);
		params.put("orderBy", sortColumn+" "+sortOrder);
		params.put("startIndex", startIndex);
		params.put("pageSize", pageSize);
		
		return sessionManager.selectList("employeeInquirySqlMap.getEmployeeInquiryDetails", params);
	}

	public void setSessionManager(SqlSessionTemplate sessionManager) {
		this.sessionManager = sessionManager;
	}
}
