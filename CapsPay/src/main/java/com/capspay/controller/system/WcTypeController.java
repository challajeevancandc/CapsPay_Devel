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
import com.capspay.dto.combo.WcTypeComboDto;
import com.capspay.dto.system.WcTypeDto;
import com.capspay.service.system.WcTypeService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class WcTypeController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(WcTypeController.class);

	@Autowired
	private WcTypeService wcTypeService;

	@RequestMapping(value = "/wcTypeController/getAllWcTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<WcTypeDto> getAllWcTypeList(String contractType) throws Exception {
		logger.info("WcTypeController -> getAllWcTypeList");
		try {
			contractType = escapeHtml(contractType);
			List<WcTypeDto> wcTypeDtos = wcTypeService.getAllWcTypeList(contractType);
			return wcTypeDtos;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/wcTypeController/saveOrUpdateWcType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcTypeDto saveOrUpdateWcType(@RequestBody WcTypeDto wcTypeDto) throws Exception {
		try {
			logger.info("WcTypeController -> saveOrUpdateWcType");
			wcTypeDto = encodeClass(WcTypeDto.class, wcTypeDto);	
			wcTypeDto = this.wcTypeService.saveOrUpdateWcType(wcTypeDto);
			return wcTypeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@RequestMapping(value = "/wcTypeController/getWcTypeComboListByContractType", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WcTypeComboDto> getWcTypeComboListByContractType(String contractType) throws Exception {
		logger.info("WcTypeController -> getWcTypeComboListByContractType");
		List<WcTypeComboDto> wcTypeComboDtoList = new ArrayList<WcTypeComboDto>();
		try {
			contractType = escapeHtml(contractType);
			wcTypeComboDtoList = wcTypeService.getWcTypeComboListByContractType(contractType);
			return wcTypeComboDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	public void setWcTypeService(WcTypeService wcTypeService) {
		this.wcTypeService = wcTypeService;
	}
}
