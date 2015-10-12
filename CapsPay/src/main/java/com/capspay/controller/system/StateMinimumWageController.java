package com.capspay.controller.system;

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
import com.capspay.dto.system.StateMinimumWageDto;
import com.capspay.service.system.StateMinimumWageService;




/**
 * State Minimum Wage Controller
 * @author svangara
 *
 */

@RestController
public class StateMinimumWageController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(StateMinimumWageController.class);
	
	@Autowired
	private StateMinimumWageService stateMinimumWageService;
	
	/**
	 * get all State Minimum Wage list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/stateMinimumWageController/getStateMinimumWageList", method = RequestMethod.GET)
	public @ResponseBody
	

	List<StateMinimumWageDto> getStateMinimumWageList() throws Exception {
		
		logger.info("StateMinimumWageController -> getStateMinimumWageList");
		List<StateMinimumWageDto> stateMinimumWageDtos  = new ArrayList<StateMinimumWageDto>();
		stateMinimumWageDtos = stateMinimumWageService.getStateMinimumWageList();
		return stateMinimumWageDtos;
		
	}
	
	/**
	 * For adding/Updating/Deleting State Minimum Wage
	 * 
	 */
	@RequestMapping(value = "/stateMinimumWageController/saveOrUpdateStateMinimumWage", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	StateMinimumWageDto saveOrUpdateStateMinimumWage(@RequestBody StateMinimumWageDto stateMinimumWageDto) throws Exception {
		try {
			logger.info("StateMinimumWageController -> saveOrUpdateStateMinimumWage");
			stateMinimumWageDto = this.stateMinimumWageService.saveOrUpdateStateMinimumWage(stateMinimumWageDto);
			stateMinimumWageDto.setSuccess(true);
			return stateMinimumWageDto;
			
		} catch (Exception e) {
			throw e;
		}
		
	}
}
