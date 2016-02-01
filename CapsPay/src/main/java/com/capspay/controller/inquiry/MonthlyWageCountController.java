package com.capspay.controller.inquiry;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.inquiry.MonthlyWageCountDto;
import com.capspay.service.inquiry.MonthlyWageCountService;

@RestController
public class MonthlyWageCountController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MonthlyWageCountController.class);
	
	@Autowired
	MonthlyWageCountService monthlyWageCountService;
	
	@RequestMapping(value = "/monthlyWageCountController/getMonthlyWageCountList", method = RequestMethod.GET)
	public @ResponseBody List<MonthlyWageCountDto> getMonthlyWageCountList(Integer eorId, String workStartDate, String workEndDate, Integer isAllWorkDates, String checkDateFrom, String checkDateTo, Integer isAllCheckDates) throws Exception {
		logger.info("MonthlyWageCountController -> getMonthlyWageCountList");
		return this.monthlyWageCountService.getMonthlyWageCountList(eorId, workStartDate, workEndDate, isAllWorkDates, checkDateFrom, checkDateTo, isAllCheckDates);
	}

	public void setMonthlyWageCountService(MonthlyWageCountService monthlyWageCountService) {
		this.monthlyWageCountService = monthlyWageCountService;
	}

	
}
