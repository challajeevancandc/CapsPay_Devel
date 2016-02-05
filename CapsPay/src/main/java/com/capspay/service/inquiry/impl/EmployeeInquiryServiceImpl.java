package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.EmployeeInquiryDao;
import com.capspay.dto.inquiry.EmployeeInquiryDto;
import com.capspay.service.inquiry.EmployeeInquiryService;

@Transactional
@Service(value = "employeeInquiryService")
public class EmployeeInquiryServiceImpl implements EmployeeInquiryService {
	
	private static final Logger logger = LoggerFactory.getLogger(EmployeeInquiryServiceImpl.class);
	
	@Autowired
	private EmployeeInquiryDao employeeInquiryDao;

	@Override
	public List<EmployeeInquiryDto> getEmployeeInquiryList(String ssn, Integer clientId, Integer projectId, Integer unionId, Integer occupationId, String payType, Long batchId, String voucherNumber, String checkNumber, Integer isAllWorkDates 
			, String workStartDateFrom, String workStartDateTo, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer consolidatedBy, Integer paymentStatus, Integer startIndex 
			, String sortColumn, String sortOrder, Integer pageSize) {
		logger.info("EmployeeInquiryServiceImpl -> getEmployeeInquiryList");
		return this.employeeInquiryDao.getEmployeeInquiryList(ssn, clientId, projectId, unionId, occupationId, payType, batchId, voucherNumber, checkNumber, isAllWorkDates, workStartDateFrom, workStartDateTo, isAllCheckDates, checkDateFrom, checkDateTo, consolidatedBy, paymentStatus, startIndex, sortColumn, sortOrder, pageSize);
	}
	public void setEmployeeInquiryDao(EmployeeInquiryDao employeeInquiryDao) {
		this.employeeInquiryDao = employeeInquiryDao;
	}
}
