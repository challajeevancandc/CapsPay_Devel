package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.EmployeeWorkedByStateDao;
import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import com.capspay.service.inquiry.EmployeeWorkedByStateService;

@Transactional (timeout = 3600)
@Service(value = "employeeWorkedByStateService")
public class EmployeeWorkedByStateServiceImpl implements EmployeeWorkedByStateService {
	private static final Logger logger = LoggerFactory.getLogger(EmployeeWorkedByStateServiceImpl.class);

	@Autowired
	EmployeeWorkedByStateDao employeeWorkedByStateDao;

	@Override
	public List<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String workState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidatedBy,
			Integer weekStartDay, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("EmployeeWorkedByStateServiceImpl -> getEmployeeWorkedByStateList");
		try {
			List<EmployeeWorkedByStateDto> employeeWorkedByStateList = employeeWorkedByStateDao.getEmployeeWorkedByStateList(eorEmployeeId, officeId, workState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidatedBy, weekStartDay, pageOffset, pageLimit);
			return employeeWorkedByStateList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
}
