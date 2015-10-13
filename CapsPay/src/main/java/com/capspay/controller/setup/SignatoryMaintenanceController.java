package com.capspay.controller.setup;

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
 * This controller is used to perform CRUD operation on aa_signatory(setup
 * SignatoryMaintenance) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class SignatoryMaintenanceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SignatoryMaintenanceController.class);

	@Autowired
	private SignatoryMaintenanceService signatoryMaintenanceService;

	/**
	 * get all SignatoryMaintenance list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/signatoryMaintenanceController/getSignatoryMaintenanceList", method = RequestMethod.GET)
	@ResponseBody
	public List<SignatoryMaintenanceDto> getSignatoryMaintenanceList(Long ideor) throws Exception {
		logger.info("SignatoryMaintenanceController -> getSignatoryMaintenanceList");
		List<SignatoryMaintenanceDto> signatoryMaintenanceDtos = signatoryMaintenanceService.getSignatoryMaintenanceList(ideor);
		return signatoryMaintenanceDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// aa_signatory(SignatoryMaintenance) table data
	@RequestMapping(value = "/signatoryMaintenanceController/saveOrUpdateSignatoryMaintenance", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SignatoryMaintenanceDto saveOrUpdateSignatoryMaintenance(@RequestBody SignatoryMaintenanceDto signatoryMaintenanceDto) throws Exception {
		try {
			logger.info("SignatoryMaintenanceController -> saveOrUpdateSignatoryMaintenance");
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
