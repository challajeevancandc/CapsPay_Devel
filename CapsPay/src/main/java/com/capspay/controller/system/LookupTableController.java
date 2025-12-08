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
import com.capspay.dto.combo.LookupComboDto;
import com.capspay.dto.system.LookupDto;
import com.capspay.service.system.LookupService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class LookupTableController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(LookupTableController.class);

	@Autowired
	private LookupService lookupService;

	@RequestMapping(value = "/lookupController/getAllLookupValues", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<LookupDto> getAllLookupValues() throws Exception {
		logger.info("LookupTableController -> getAllLookupValues");
		List<LookupDto> lookupDtos = lookupService.getAllLookupDetails();
		return lookupDtos;
	}

	@RequestMapping(value = "/lookupController/addLookupValue", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	LookupDto addLookupForm(@RequestBody LookupDto lookupDto) throws Exception {
		logger.info("LookupTableController -> addLookupForm");
		lookupDto = encodeClass(LookupDto.class, lookupDto);
		lookupDto = this.lookupService.addLookupForm(lookupDto);
		return lookupDto;
	}

	@RequestMapping(value = "/lookupController/getContractTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<LookupComboDto> getLookupComboList(String lookupName) throws Exception {
		logger.info("LookupTableController -> getLookupComboList");
		lookupName = escapeHtml(lookupName);
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = this.lookupService.getLookupComboList(lookupName);
		} catch (Exception e) {
			throw e;
		}
		return lookupComboList;
	}

	@RequestMapping(value = "/lookupController/getProjectSpecialRuleList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<LookupComboDto> getProjectSpecialRuleList(Integer clientId,Integer projectId) throws Exception {
		logger.info("LookupTableController -> getProjectSpecialRuleList");
		List<LookupComboDto> lookupComboList = new ArrayList<LookupComboDto>();
		try {
			lookupComboList = this.lookupService.getProjectSpecialRuleList(clientId, projectId);
		} catch (Exception e) {
			throw e;
		}
		return lookupComboList;
	}

	public void setLookupService(LookupService lookupService) {
		this.lookupService = lookupService;
	}

}
