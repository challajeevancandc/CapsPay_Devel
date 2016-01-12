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

@Repository
public class MonthlyWageCountDaoImpl implements MonthlyWageCountDao {
	
	private static final Logger logger = LoggerFactory.getLogger(MonthlyWageCountDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) {
		logger.info("MonthlyWageCountDaoImpl -> getMonthlyWageCountList");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("eorId", eorId);
		parameter.put("workStartDate", workStartDate);
		parameter.put("workEndDate", workEndDate);
		parameter.put("isAllWorkDates", isAllWorkDates);
		parameter.put("checkDateFrom", checkDateFrom);
		parameter.put("checkDateTo", checkDateTo);
		parameter.put("isAllCheckDates", isAllCheckDates);
		
		System.out.println("eorId :: "+eorId);
		System.out.println("workStartDate :: "+workStartDate);
		System.out.println("workEndDate :: "+workEndDate);
		System.out.println("isAllWorkDates :: "+isAllWorkDates);
		System.out.println("checkDateFrom :: "+checkDateFrom);
		System.out.println("checkDateTo :: "+checkDateTo);
		System.out.println("isAllCheckDates :: "+isAllCheckDates);
		
		List<MonthlyWageCountDto> monthlyWageCountList = sessionTemplate.selectList("monthlyWageCountSqlMap.getMonthlyWageCountList", parameter);
		return monthlyWageCountList;
	}

}
