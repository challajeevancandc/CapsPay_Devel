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

import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.service.system.OtherPayDefinitionService;

/**
 * This controller is used to perform CRUD operation on
 * as_other_pay_definition(Other Pay Definition) table.
 * 
 * @author kshahu
 * 
 */

@RestController
public class OtherPayDefinitionController {
	
	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionController.class);

	@Autowired
	private OtherPayDefinitionService otherPayDefinitionService;

	@RequestMapping(value = "/otherPayDefinitionController/getOtherPayDefinitionList", method = RequestMethod.GET)
	@ResponseBody
	public List<OtherPayDefinitionDto> getOtherPayDefinitionList() {
		List<OtherPayDefinitionDto> otherPayDefinitionDtoList = new ArrayList<OtherPayDefinitionDto>();
		logger.info("OtherPayDefinitionController -> getOtherPayDefinitionList");
		try {
			otherPayDefinitionDtoList = otherPayDefinitionService.getOtherPayDefinitionList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionDtoList;
	}

	/**
	 * adding/Updating/Deleting(means just update deleted column) OtherPayDefinition
	 * @param otherPayDefinitionDto
	 * @return
	 */
	@RequestMapping(value = "/otherPayDefinitionController/saveOrUpdateOtherPayDefinition", method = RequestMethod.POST)
	public @ResponseBody
	OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(@RequestBody OtherPayDefinitionDto otherPayDefinitionDto) {
		logger.info("OtherPayDefinitionController -> saveOrUpdateOtherPayDefinition");
		try {
			otherPayDefinitionDto = this.otherPayDefinitionService.saveOrUpdateOtherPayDefinition(otherPayDefinitionDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionDto;
	}
	

	/**
	 * To Get OtherPayDefinition Combo List
	 * @return
	 */
	@RequestMapping(value = "/otherPayDefinitionController/getOtherPayDefinitionComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() {
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionComboList");
		List<OtherPayDefinitionComboDto> otherPayDefinitionComboDto = new ArrayList<OtherPayDefinitionComboDto>();
		try {
			otherPayDefinitionComboDto = otherPayDefinitionService.getOtherPayDefinitionComboList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return otherPayDefinitionComboDto;
	}

	public void setOtherPayDefinitionService(OtherPayDefinitionService otherPayDefinitionService) {
		this.otherPayDefinitionService = otherPayDefinitionService;
	}
}
