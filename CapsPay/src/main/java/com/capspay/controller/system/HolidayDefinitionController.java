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
import com.capspay.dto.combo.HolidayDefinitionComboDto;
import com.capspay.dto.system.HolidayDefinitionDto;
import com.capspay.service.system.HolidayDefinitionService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class HolidayDefinitionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDefinitionController.class);

	@Autowired
	private HolidayDefinitionService holidayDefinitionService;

	@RequestMapping(value = "/holidayDefinitionController/getAllHolidayList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<HolidayDefinitionDto> getAllHolidayList() throws Exception {
		logger.info("HolidayDefinitionController -> getAllHolidayList");
		List<HolidayDefinitionDto> holidayDefinitionDtos = new ArrayList<HolidayDefinitionDto>();
		holidayDefinitionDtos = holidayDefinitionService.getAllHolidayDetails();
		return holidayDefinitionDtos;
	}

	@RequestMapping(value = "/holidayDefinitionController/saveOrUpdateHolidayDefinition", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	HolidayDefinitionDto saveOrUpdateHolidayDefinition(@RequestBody HolidayDefinitionDto holidayDefinitionDto) throws Exception {
		logger.info("HolidayDefinitionController -> saveOrUpdateHolidayDefinition");
		try {
			holidayDefinitionDto = encodeClass(HolidayDefinitionDto.class, holidayDefinitionDto);
			holidayDefinitionDto = this.holidayDefinitionService.saveOrUpdateHolidayDefinition(holidayDefinitionDto);
			return holidayDefinitionDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/holidayDefinitionController/getHolidayDefinitionComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<HolidayDefinitionComboDto> getHolidayDefinitionComboList(String filterParam) throws Exception {
		logger.info("HolidayDefinitionController -> getHolidayDefinitionComboList");
		List<HolidayDefinitionComboDto> holidayDefinitionComboDtos = new ArrayList<HolidayDefinitionComboDto>();
		holidayDefinitionComboDtos = this.holidayDefinitionService.getHolidayDefinitionComboList(filterParam);
		return holidayDefinitionComboDtos;
	}

	public void setHolidayDefinitionService(
			HolidayDefinitionService holidayDefinitionService) {
		this.holidayDefinitionService = holidayDefinitionService;
	}

}
