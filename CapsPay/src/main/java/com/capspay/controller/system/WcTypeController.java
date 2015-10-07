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

import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.service.system.WcTypeService;

/**
 * This controller is used to perform CRUD operation on wc type.
 * 
 * @author svangara
 * 
 */

@RestController
public class WcTypeController {
	private static final Logger logger = LoggerFactory.getLogger(WcTypeController.class);

	@Autowired
	private WcTypeService wcTypeService;

	@RequestMapping(value = "/wcTypeController/getAllWcTypeList", method = RequestMethod.GET)
	@ResponseBody
	public List<WcTypeDto> getAllWcTypeList(String value) {
		logger.info("WcTypeController -> getAllWcTypeList");
		List<WcTypeDto> wcTypeDtos = wcTypeService.getAllWcTypeList(value);
		return wcTypeDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_work_comp_def(wctype) table data
	@RequestMapping(value = "/wcTypeController/saveOrUpdateWcType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcTypeDto saveOrUpdateWcType(@RequestBody WcTypeDto wcTypeDto) {
		try {
			logger.info("WcTypeController -> saveOrUpdateWcType");
			wcTypeDto = this.wcTypeService.saveOrUpdateWcType(wcTypeDto);
			return wcTypeDto;
		} catch (Exception e) {
			e.printStackTrace();
			return wcTypeDto;
		}
	}

	@RequestMapping(value = "/wcTypeController/getWcTypeComboListByContractType", method = RequestMethod.GET)
	public @ResponseBody
	List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) {
		logger.info("WcTypeController -> getWcTypeComboListByContractType");
		List<WcTypeComboDto> wcTypeComboDtoList = new ArrayList<WcTypeComboDto>();
		try {
			wcTypeComboDtoList = wcTypeService.getWcTypeComboListByContractType(contractType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return wcTypeComboDtoList;
	}
	
	public void setWcTypeService(WcTypeService wcTypeService) {
		this.wcTypeService = wcTypeService;
	}
}
