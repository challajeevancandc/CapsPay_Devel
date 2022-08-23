package com.capspay.controller.setup;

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
import com.capspay.dto.setup.SignatoryMaintenanceDto;
import com.capspay.service.setup.SignatoryMaintenanceService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class SignatoryMaintenanceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SignatoryMaintenanceController.class);

	@Autowired
	private SignatoryMaintenanceService signatoryMaintenanceService;

	@RequestMapping(value = "/signatoryMaintenanceController/getSignatoryMaintenanceList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Integer eorId) throws Exception {
		logger.info("SignatoryMaintenanceController -> getSignatoryMaintenanceList");
		List<SignatoryMaintenanceDto> signatoryMaintenanceDtoList = new ArrayList<SignatoryMaintenanceDto>();
		try {
			signatoryMaintenanceDtoList = signatoryMaintenanceService.getSignatoryMaintenanceList(eorId);
			return signatoryMaintenanceDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/signatoryMaintenanceController/saveOrUpdateSignatoryMaintenance", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(@RequestBody SignatoryMaintenanceDto signatoryMaintenanceDto) throws Exception {
		logger.info("SignatoryMaintenanceController -> saveOrUpdateSignatoryMaintenance");
		try {
			signatoryMaintenanceDto = encodeClass(SignatoryMaintenanceDto.class, signatoryMaintenanceDto);	
			signatoryMaintenanceDto = this.signatoryMaintenanceService.saveOrUpdateSignatoryMaintenance(signatoryMaintenanceDto);
			signatoryMaintenanceDto.setSuccess(true);
			return signatoryMaintenanceDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setSignatoryMaintenanceService(SignatoryMaintenanceService signatoryMaintenanceService) {
		this.signatoryMaintenanceService = signatoryMaintenanceService;
	}

}
