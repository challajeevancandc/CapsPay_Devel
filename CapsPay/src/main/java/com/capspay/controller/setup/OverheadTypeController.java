package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.OverheadTypeDto;
import com.capspay.service.setup.OverheadTypeService;

/**
 * This controller is used to perform CRUD operation on cc_overhead_type(setup
 * OverheadType) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class OverheadTypeController {

	private static final Logger logger = LoggerFactory
			.getLogger(OverheadTypeController.class);

	@Autowired
	private OverheadTypeService overheadTypeService;

	/**
	 * get all OverheadType list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/overheadTypeController/getOverheadTypeList", method = RequestMethod.GET)
	@ResponseBody
	public List<OverheadTypeDto> getOverheadTypeList(Long ideor) {
		logger.info("overheadTypeController -> getOverheadTypeList");
		List<OverheadTypeDto> overheadTypeDtos = overheadTypeService.getOverheadTypeList(ideor); 
		return overheadTypeDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// cc_overhead_type(OverheadType) table data
	@RequestMapping(value = "/overheadTypeController/saveOrUpdateOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody OverheadTypeDto saveOrUpdateOverheadType(
			@RequestBody OverheadTypeDto overheadTypeDto) {
		try {
			logger.info("overheadTypeController -> saveOrUpdateOverheadType");
			overheadTypeDto = this.overheadTypeService.saveOrUpdateOverheadType(overheadTypeDto);
			overheadTypeDto.setSuccess(true);
			return overheadTypeDto;
		} catch (Exception e) {
			return overheadTypeDto;
		}
	}
	
	public void setOverheadTypeService(OverheadTypeService overheadTypeService) {
		this.overheadTypeService = overheadTypeService;
	}
	
}
