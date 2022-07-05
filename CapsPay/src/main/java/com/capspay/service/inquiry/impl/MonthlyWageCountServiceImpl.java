package com.capspay.service.inquiry.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.inquiry.MonthlyWageCountDao;
import com.capspay.dto.inquiry.MonthlyWageCountDto;
import com.capspay.service.inquiry.MonthlyWageCountService;

@Transactional
@Service(value = "monthlyWageCountService")
public class MonthlyWageCountServiceImpl implements MonthlyWageCountService {
	
	private static final Logger logger = LoggerFactory.getLogger(MonthlyWageCountServiceImpl.class);
	
	@Autowired
	MonthlyWageCountDao monthlyWageCountDao;

	@Override
	public List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) throws Exception {
		logger.info("MonthlyWageCountServiceImpl -> getMonthlyWageCountList");
		try {
			return monthlyWageCountDao.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
