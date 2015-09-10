package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.service.system.LookupService;

/**
 * This controller is used to perform CRUD operation on look up table.
 * 
 * @author svangara
 * 
 */

@RestController
public class LookupTableController {
	private static final Logger logger = LoggerFactory.getLogger(LookupTableController.class);

	@Autowired
	private LookupService lookupService;

	@RequestMapping(value = "/lookupController/getAllLookupValues", method = RequestMethod.GET)
	@ResponseBody
	public List<LookupDto> getAllLookupValues() {
		logger.info("LookupTableController -> getAllLookupValues");
		List<LookupDto> lookupDtos = lookupService.getAllLookupDetails();
		return lookupDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column) LookUp
	// table data
	@RequestMapping(value = "/lookupController/addLookupValue", method = RequestMethod.POST)
	public @ResponseBody
	LookupDto addLookupForm(@RequestBody LookupDto lookupDto) {
		try {
			logger.info("LookupTableController -> addLookupForm");
			lookupDto = this.lookupService.addLookupForm(lookupDto);
			lookupDto.setSuccess(true);
			return lookupDto;
		} catch (Exception e) {
			return lookupDto;
		}
	}

	/**
	 * this return all contract type combo list in rules and setup
	 * 
	 * @author kshahu
	 * @return
	 */

	@RequestMapping(value = "/lookupController/getContractTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<LookupComboDto> getLookupComboList(String lookupName) {
		List<LookupComboDto> lookupComboList = null;
		try {
			logger.info("LookupTableController -> getLookupComboList");
			lookupComboList = this.lookupService.getLookupComboList(lookupName);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return lookupComboList;
	}

	public void setLookupService(LookupService lookupService) {
		this.lookupService = lookupService;
	}

}
