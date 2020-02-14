package com.capspay.controller.fms;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.EorEmployeeDataDto;
import com.capspay.service.eor.EorEmployeeService;

@RestController
public class FmsController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FmsController.class);
	
	@Autowired
    private EorEmployeeService eorEmployeeService;
	
	@RequestMapping(value = "/fmsController/saveEorEmployeeDraftData", method = RequestMethod.POST, headers = "Accept=application/json")
    public @ResponseBody
	EorEmployeeDataDto saveEorEmployeeDraftData(@RequestBody EorEmployeeDataDto eorEmployeeDataDto) throws Exception {
		try {
			logger.info("FmsController -> saveEorEmployeeDraftData");
//			eorEmployeeDataDto = encodeClass(EorEmployeeDataDto.class, eorEmployeeDataDto);
			eorEmployeeDataDto = this.eorEmployeeService.saveEorEmployeeDraftData(eorEmployeeDataDto);
			return eorEmployeeDataDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
}
