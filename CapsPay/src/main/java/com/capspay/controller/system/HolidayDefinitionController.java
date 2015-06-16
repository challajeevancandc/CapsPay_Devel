package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.service.system.HolidayDefinitionService;

/**
 * This controller is used to perform CRUD operation on Holiday Definition.
 * 
 * @author svangara
 *
 */

@RestController
public class HolidayDefinitionController {
	private static final Logger logger = LoggerFactory
			.getLogger(HolidayDefinitionController.class);

	@Autowired
	private HolidayDefinitionService holidayDefinitionService;

	@RequestMapping(value = "/holidayDefinitionController/getAllHolidayList", method = RequestMethod.GET)
	@ResponseBody
	public List<HolidayDefinitionDto> getAllHolidayList() {
		logger.info("HolidayDefinitionController -> getAllHolidayList");
		List<HolidayDefinitionDto> holidayDefinitionDtos = holidayDefinitionService
				.getAllHolidayDetails();
		return holidayDefinitionDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column) LookUp
	// table data
	@RequestMapping(value = "/holidayDefinitionController/addHolidayDefinition", method = RequestMethod.POST)
	public @ResponseBody HolidayDefinitionDto addHolidayDefinition(
			@ModelAttribute HolidayDefinitionDto holidayDefinitionDto) {
		try {
			logger.info("holidayDefinitionController -> addHolidayDefinition");
			holidayDefinitionDto = this.holidayDefinitionService
					.addHolidayDefinition(holidayDefinitionDto);
			holidayDefinitionDto.setSuccess(true);
			return holidayDefinitionDto;
		} catch (Exception e) {
			return holidayDefinitionDto;
		}

	}

	public void setHolidayDefinitionService(
			HolidayDefinitionService holidayDefinitionService) {
		this.holidayDefinitionService = holidayDefinitionService;
	}

}
