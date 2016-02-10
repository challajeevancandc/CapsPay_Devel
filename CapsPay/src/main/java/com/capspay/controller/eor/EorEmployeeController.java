package com.capspay.controller.eor;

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
import com.capspay.service.eor.EorEmployeeService;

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
	@ResponseBody
	public List<EorEmployeeDto> getEorEmpolyeeSearchList(Integer eorId,
			String searchType, String ssn, String lastName, Integer employeeId,
			String phone, String corporation, String corporationFedId,
			String firstName, Integer page, Integer startIndex,
			Integer pageSize, String sortColumn, String sortDirection,
			String filter) throws Exception {
		logger.info("EorEmployeeController -> getEorEmpolyeeSearchList");
		try {
			List<EorEmployeeDto> eorEmployeeDto = eorEmployeeService.getEorEmpolyeeSearchList(eorId, searchType, ssn, lastName, employeeId, phone, corporation, corporationFedId, firstName, page, startIndex, pageSize, sortColumn, sortDirection, filter);
//			Integer totalRecords = glAccountService.getTotalGLAccount(filter);

//			ResponseList<List<GLAccountDto>> response = new ResponseList<List<GLAccountDto>>(glAccountDtos, totalRecords, true);

			return eorEmployeeDto;

		} catch (Exception e) {
			throw e;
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
