package com.capspay.dao.inquiry.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.inquiry.MonthlyWageCountDao;
import com.capspay.dto.inquiry.MonthlyWageCountDto;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;;

@Repository
public class MonthlyWageCountDaoImpl implements MonthlyWageCountDao {
	
	private static final Logger logger = LoggerFactory.getLogger(MonthlyWageCountDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate rptSessionTemplate;

	@Override
	public List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) {
		logger.info("MonthlyWageCountDaoImpl -> getMonthlyWageCountList");
		
		Map<String, Object> parameter = new HashMap<String, Object>();
		
		parameter.put("eorId", eorId);
		parameter.put("workStartDate", (workStartDate == null || workStartDate.equals(EMPTY_STRING)) ? null : workStartDate);
		parameter.put("workEndDate", (workEndDate == null || workEndDate.equals(EMPTY_STRING)) ? null : workEndDate);
		parameter.put("isAllWorkDates", isAllWorkDates);
		parameter.put("checkDateFrom", (checkDateFrom == null || checkDateFrom.equals(EMPTY_STRING))  ? null : checkDateFrom);
		parameter.put("checkDateTo", (checkDateTo == null || checkDateTo.equals(EMPTY_STRING)) ? null : checkDateTo);
		parameter.put("isAllCheckDates", isAllCheckDates);
		
		List<MonthlyWageCountDto> monthlyWageCountList = rptSessionTemplate.selectList("monthlyWageCountSqlMap.getMonthlyWageCountList", parameter);
		return monthlyWageCountList;
	}

}
