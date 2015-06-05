package com.capspay.controller;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.LookupDto;
import com.capspay.service.LookupService;

/**
 * This controller is used to perform CRUD operation on look up table. 
 * @author bpatil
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

	
	//For adding LookUp
	@RequestMapping(value = "/lookupController/addLookupValue", method = RequestMethod.POST)
	public String addLookupForm(@ModelAttribute LookupDto lookupDto)
	{
		this.lookupService.addLookupForm(lookupDto);
		return "Saved Successfully";
	}
	
	public void setLookupService(LookupService lookupService) {
		this.lookupService = lookupService;
	}
	
	
}
