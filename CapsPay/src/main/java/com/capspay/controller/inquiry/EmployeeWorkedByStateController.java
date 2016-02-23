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
import com.capspay.dto.inquiry.EmployeeWorkedByStateDto;
import com.capspay.service.inquiry.EmployeeWorkedByStateService;
import com.capspay.utils.ResponseList;

@RestController
public class EmployeeWorkedByStateController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(EmployeeWorkedByStateController.class);
	
	@Autowired
	EmployeeWorkedByStateService employeeWorkedByStateService; 
	
	
	@RequestMapping(value = "/employeeWorkedByStateController/getEmployeeWorkedByStateList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<EmployeeWorkedByStateDto> getEmployeeWorkedByStateList(Integer eorEmployeeId, Integer officeId, String searchState, Integer allCheckDates, String checkDateFrom, String checkDateTo, Integer allWorkDates, String workDateFrom, String workDateTo, String sortColumn, String sortOrder, Integer consolidateBy,
			Integer weekStartDay, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("EmployeeWorkedByStateController -> getEmployeeWorkedByStateList");
		List<EmployeeWorkedByStateDto> employeeWorkedByStateDtoList = employeeWorkedByStateService.getEmployeeWorkedByStateList(eorEmployeeId, officeId, searchState, allCheckDates, checkDateFrom, checkDateTo, allWorkDates, workDateFrom, workDateTo, sortColumn, sortOrder, consolidateBy, weekStartDay, startIndex, pageSize);
		EmployeeWorkedByStateDto employeeWorkedByStateDto = new EmployeeWorkedByStateDto();
		employeeWorkedByStateDto = employeeWorkedByStateDtoList.get(employeeWorkedByStateDtoList.size() - 1);
		employeeWorkedByStateDtoList.remove(employeeWorkedByStateDtoList.size() - 1);
		ResponseList<EmployeeWorkedByStateDto> response = new ResponseList<EmployeeWorkedByStateDto>(employeeWorkedByStateDtoList, employeeWorkedByStateDto.getOffsetRecordsCount(), employeeWorkedByStateDto, true);
		return response;
	}
}
