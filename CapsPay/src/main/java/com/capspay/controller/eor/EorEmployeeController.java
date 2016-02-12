package com.capspay.controller.eor;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.EorEmployeeDto;
import com.capspay.dto.eor.EorEmployeeSearchDto;
import com.capspay.service.eor.EorEmployeeService;
import com.capspay.utils.ResponseList;

/**
 * EOR controller
 * 
 * @author svangara
 *
 */

@RestController
public class EorEmployeeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EorEmployeeController.class);

	@Autowired
	private EorEmployeeService eorEmployeeService;
	
	/**
	 * get all Eor employee search list 
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorEmployeeController/getEorEmpolyeeSearchList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<EorEmployeeSearchDto>> getEorEmpolyeeSearchList(
			Integer eorId, String searchType, String searchBy, Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection) throws Exception {
		logger.info("EorEmployeeController -> getEorEmpolyeeSearchList");
		Integer totalRecords = 0;
		try {
			List<EorEmployeeSearchDto> employeeSearchList = new ArrayList<EorEmployeeSearchDto>();
			EorEmployeeSearchDto eorEmployeeSearchDto = new EorEmployeeSearchDto();
			employeeSearchList = eorEmployeeService.getEorEmpolyeeSearchList(eorId, searchType, searchBy, page, startIndex, pageSize, sortColumn, sortDirection);
			eorEmployeeSearchDto = employeeSearchList.get(employeeSearchList.size() - 1);
			employeeSearchList.remove(employeeSearchList.size() - 1);
			totalRecords = eorEmployeeSearchDto.getTotalCount();
			ResponseList<List<EorEmployeeSearchDto>> responseEorEmployeeList = new ResponseList<List<EorEmployeeSearchDto>>(employeeSearchList, totalRecords, true);
			return responseEorEmployeeList;
		} catch (Exception e) {
			e.printStackTrace();
			return new ResponseList<List<EorEmployeeSearchDto>>(null, 0, false);
		}
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * eo_eor_employee(Eor employee) table data
	 * 
	 */
	@RequestMapping(value = "/eorEmployeeController/saveOrUpdateEorEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	EorEmployeeDto saveOrUpdateEorEmployee(@RequestBody EorEmployeeDto eorEmployeeDto) throws Exception {
		logger.info("eorEmployeeController -> saveOrUpdateEorEmployee");
		try {
			return null;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setEorEmployeeService(EorEmployeeService eorEmployeeService) {
		this.eorEmployeeService = eorEmployeeService;
	}
		
}
