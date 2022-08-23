package com.capspay.controller.inquiry;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.inquiry.PayrollHistoryDetailDto;
import com.capspay.service.inquiry.PayrollHistoryService;

@RestController
public class PayrollHistoryController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(PayrollHistoryController.class);
	
	@Autowired
	private PayrollHistoryService payrollHistoryService;
	
	@RequestMapping(value = "/payrollHistoryController/getPayrollHistoryDetails", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody PayrollHistoryDetailDto getPayrollHistoryDetails(Integer eorEmployeeId, Long paySheetId, Integer checkNumber, Integer isAllCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, Integer quarter) throws Exception {
		logger.info("PayrollHistoryController -> getPayrollHistoryDetails");
		checkDateFrom = escapeHtml(checkDateFrom);
		checkDateTo = escapeHtml(checkDateTo);
		return this.payrollHistoryService.getPayrollHistoryDetails(eorEmployeeId, null, checkNumber, isAllCheckDates, checkDateFrom, checkDateTo, taxYear, quarter);
	}

}
