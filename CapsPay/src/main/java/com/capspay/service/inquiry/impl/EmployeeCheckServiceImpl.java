package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.EmployeeCheckDao;
import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.model.eor.EmployeeCheck;
import com.capspay.service.inquiry.EmployeeCheckService;
import com.capspay.utils.CommonUtil;
import java.util.concurrent.locks.ReentrantLock;


@Transactional (timeout = 3600)
@Service(value = "employeeCheckService")
public class EmployeeCheckServiceImpl implements EmployeeCheckService {

	private static final Logger logger = LoggerFactory.getLogger(EmployeeWorkedByStateServiceImpl.class);

	@Autowired
	EmployeeCheckDao employeeCheckDao;

	@Override
	public List<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checks, String sortColumn, String sortOrder, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("EmployeeCheckServiceImpl -> getEmployeeCheckList");
		try {
			List<EmployeeCheckDto> EmployeeCheckList = employeeCheckDao.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checks, sortColumn, sortOrder, pageOffset, pageLimit);
			return EmployeeCheckList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public void stopPaymentRequest(String checkNumber, String stopPaymentActionType, Integer userId) throws Exception {
		logger.info("EmployeeCheckServiceImpl -> stopPaymentRequest checkNumber: "+checkNumber+" stopPaymentActionType: "+stopPaymentActionType);
		try {
			EmployeeCheck empcheck = employeeCheckDao.isStopPayment(checkNumber);
			
			if("A".equals(CommonUtil.nullCheck(empcheck.getPaymentActionType()))) {
				throw new Exception("Create Stop Payment request is already submitted for the check number: "+checkNumber+".");
			}else{
				employeeCheckDao.stopPaymentRequest(checkNumber, stopPaymentActionType, userId);
			}
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}	
}
