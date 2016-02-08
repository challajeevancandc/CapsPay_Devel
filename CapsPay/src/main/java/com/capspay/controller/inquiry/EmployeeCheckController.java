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
import com.capspay.dto.inquiry.EmployeeCheckDto;
import com.capspay.service.inquiry.EmployeeCheckService;
import com.capspay.utils.ResponseList;

@RestController
public class EmployeeCheckController extends ErrorHandlingController {
private static final Logger logger = LoggerFactory.getLogger(EmployeeCheckController.class);
	
	@Autowired
	EmployeeCheckService employeeCheckService; 
	
	
	@RequestMapping(value = "/employeeCheckController/getEmployeeCheckList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<EmployeeCheckDto> getEmployeeCheckList(Integer eorId, Integer eorEmployeeId, String checkNumber, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer taxYear, String quarter, String checkStatus, String sortColumn, String sortOrder, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("EmployeeCheckController -> getEmployeeCheckList");
		List<EmployeeCheckDto> employeeCheckList = employeeCheckService.getEmployeeCheckList(eorId, eorEmployeeId, checkNumber, allCheckDates, checkDateFrom, checkDateTo, taxYear, quarter, checkStatus, sortColumn, sortOrder, startIndex, pageSize);
		EmployeeCheckDto employeeCheckDto = new EmployeeCheckDto();
		employeeCheckDto = employeeCheckList.get(employeeCheckList.size() - 1);
		employeeCheckList.remove(employeeCheckList.size() - 1);
		ResponseList<EmployeeCheckDto> response = new ResponseList<EmployeeCheckDto>(employeeCheckList, employeeCheckDto.getOffsetRecordsCount(), employeeCheckDto, true);
		return response;
	}

}
