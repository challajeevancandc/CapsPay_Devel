package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.LockModeType;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.EmployeeCheckDao;
import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.model.eor.EmployeeCheck;
import com.capspay.utils.ApplicationConstants;

@Repository
public class EmployeeCheckDaoImpl implements EmployeeCheckDao {
	private static final Logger logger = LoggerFactory.getLogger(EmployeeCheckDaoImpl.class);
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Autowired
	SqlSessionTemplate sessionTemplate;
	
	@PersistenceContext
	EntityManager entityManager;
	
	@Override
	public List<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checks, String sortColumn, String sortOrder,Integer pageOffset, Integer pageLimit){
		
		logger.info("EmployeeCheckDaoImpl -> getEmployeeCheckList");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorId", eorId);
		parameters.put("eorEmployeeId", eorEmployeeId);
		parameters.put("checkNumber", (checkNumber == null || checkNumber.equals(ApplicationConstants.EMPTY_STRING)) ? null : checkNumber);
		parameters.put("allCheckDates", allCheckDates);
		parameters.put("checkDateFrom", (checkDateFrom == null || checkDateFrom.equals(ApplicationConstants.EMPTY_STRING)) ? null : checkDateFrom);
		parameters.put("checkDateTo", (checkDateTo == null || checkDateTo.equals(ApplicationConstants.EMPTY_STRING)) ? null : checkDateTo);
		parameters.put("taxYear", taxYear);
		parameters.put("quarter", quarter);
		parameters.put("checks", (checks == null || checks.equals(ApplicationConstants.EMPTY_STRING)) ? null : checks);
		parameters.put("sortCol", sortColumn +" "+sortOrder);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		List<EmployeeCheckDto> employeeCheckList = sessionTemplate.selectList("employeeCheckSqlMap.getEmployeeCheckSqlMapList", parameters);
		return employeeCheckList;
	}
	
	public void stopPaymentRequest(String checkNumber, String stopPaymentActionType, Integer userId) {
		logger.info("EmployeeCheckServiceImpl -> stopPaymentRequest checkNumber: "+checkNumber+" stopPaymentActionType: "+stopPaymentActionType);
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("checkNumber", checkNumber);
		parameters.put("stopPaymentActionType", stopPaymentActionType);
		parameters.put("userId", userId);
		sessionTemplate.insert("employeeCheckSqlMap.stopPaymentRequest", parameters);
	}

	@Override
	public EmployeeCheck isStopPayment(String chekcNumber) throws Exception {
		Long chknbr=Long.valueOf(chekcNumber);
		EmployeeCheck empchk=	entityManager.find(EmployeeCheck.class,chknbr,LockModeType.PESSIMISTIC_READ);
		//return rptSessionTemplate.selectOne("employeeCheckSqlMap.isStopPayment", chekcNumber);
		return empchk;
	}
}
