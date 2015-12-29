package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.EorEmployeeDto;

/**
 * EOR controller
 * 
 * @author svangara
 *
 */

@RestController
public class EorEmployeeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(EorEmployeeController.class);

	
	
	/**
	 * get all Eor employee list 
	 * 
	 * @return
	 */
	@RequestMapping(value = "/eorEmployeeController/getEorEmpolyeeSearchList", method = RequestMethod.GET)
	@ResponseBody
	public List<EorEmployeeDto> getEorEmpolyeeSearchList(@RequestParam Integer eorId, @RequestParam String searchType, @RequestParam String ssn, @RequestParam String lastName, @RequestParam Integer employeeId, @RequestParam String phone, @RequestParam String corporation, @RequestParam String corporationFedId, @RequestParam String firstName, @RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection) throws Exception {
		logger.info("EorEmployeeController -> getEorEmpolyeeSearchList");
		return null;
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
	
}
