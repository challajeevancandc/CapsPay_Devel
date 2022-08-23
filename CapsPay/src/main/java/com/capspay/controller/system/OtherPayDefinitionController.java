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

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.OtherPayDefinitionComboDto;
import com.capspay.dto.system.OtherPayDefinitionDto;
import com.capspay.service.system.OtherPayDefinitionService;

/**
 * 
 * @author kshahu
 * 
 */

@RestController
public class OtherPayDefinitionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(OtherPayDefinitionController.class);

	@Autowired
	private OtherPayDefinitionService otherPayDefinitionService;

	@RequestMapping(value = "/otherPayDefinitionController/getOtherPayDefinitionList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<OtherPayDefinitionDto> getOtherPayDefinitionList() throws Exception {
		logger.info("OtherPayDefinitionController -> getOtherPayDefinitionList");
		return otherPayDefinitionService.getOtherPayDefinitionList();
	}

	@RequestMapping(value = "/otherPayDefinitionController/saveOrUpdateOtherPayDefinition", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	OtherPayDefinitionDto saveOrUpdateOtherPayDefinition(@RequestBody OtherPayDefinitionDto otherPayDefinitionDto) throws Exception {
		logger.info("OtherPayDefinitionController -> saveOrUpdateOtherPayDefinition");
		otherPayDefinitionDto = encodeClass(OtherPayDefinitionDto.class, otherPayDefinitionDto);
		return this.otherPayDefinitionService.saveOrUpdateOtherPayDefinition(otherPayDefinitionDto);
	}

	@RequestMapping(value = "/otherPayDefinitionController/getOtherPayDefinitionComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<OtherPayDefinitionComboDto> getOtherPayDefinitionComboList() throws Exception {
		logger.info("OtherPayDefinitionServiceImpl -> getOtherPayDefinitionComboList");
		return otherPayDefinitionService.getOtherPayDefinitionComboList();
	}

	public void setOtherPayDefinitionService(OtherPayDefinitionService otherPayDefinitionService) {
		this.otherPayDefinitionService = otherPayDefinitionService;
	}
}
