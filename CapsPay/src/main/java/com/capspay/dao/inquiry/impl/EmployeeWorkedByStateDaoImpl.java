package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.EmployeeWorkedByStateDao;
import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;
import static com.capspay.utils.ApplicationConstants.EMPTY_SPACE;

@Repository
public class EmployeeWorkedByStateDaoImpl implements EmployeeWorkedByStateDao {
	private static final Logger logger = LoggerFactory.getLogger(EmployeeWorkedByStateDaoImpl.class);
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;
	
	@Override
	public List<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String workState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidatedBy,
			Integer weekStartDay, Integer pageOffset, Integer pageLimit) {
		
		logger.info("EmployeeWorkedByStateDaoImpl -> getEmployeeWorkedByStateList");
		if (officeId == null || officeId == 0) {
			officeId = null;
		}
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("eorEmployeeId", eorEmployeeId);
		parameters.put("officeId", officeId);
		parameters.put("workState", (workState == null || workState.equals(EMPTY_STRING)) ? null : workState);
		parameters.put("allCheckDates", allCheckDates);
		parameters.put("checkDateFrom", (checkDateFrom == null || checkDateFrom.equals(EMPTY_STRING)) ? null : checkDateFrom);
		parameters.put("checkDateTo", (checkDateTo == null || checkDateTo.equals(EMPTY_STRING)) ? null : checkDateTo);
		parameters.put("allWorkDates", allWorkDates);
		parameters.put("workDateFrom", (workDateFrom == null || workDateFrom.equals(EMPTY_STRING)) ? null : workDateFrom);
		parameters.put("workDateTo", (workDateTo == null || workDateTo.equals(EMPTY_STRING)) ? null : workDateTo);
		parameters.put("sortCol", sortColumn + EMPTY_SPACE + sortOrder);
		parameters.put("consolidatedBy", consolidatedBy);
		parameters.put("weekStartDay", weekStartDay);
		parameters.put("pageOffset", pageOffset);
		parameters.put("pageLimit", pageLimit);
		
		List<EmployeeWorkedByStateDto> employeeWorkedByStateList = rptSessionTemplate.selectList("employeeWorkedByStateSqlMap.getEmployeeWorkedByStateSqlMapList", parameters);
		return employeeWorkedByStateList;
	}
	
}
