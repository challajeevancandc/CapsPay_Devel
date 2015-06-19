package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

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
	private static final Logger logger = LoggerFactory
			.getLogger(LookupTableController.class);

	@Autowired
	private WcTypeService wcTypeService;
	
	@RequestMapping(value = "/wcTypeController/getAllWcTypeList", method = RequestMethod.GET)
	@ResponseBody
	public List<WcTypeDto> getAllWcTypeList(String value) {
		logger.info("wcTypeController -> getAllWcTypeList");
		List<WcTypeDto> wcTypeDtos = wcTypeService.getAllWcTypeList(value);
		return wcTypeDtos;
	}
	
	public void setWcTypeService(WcTypeService wcTypeService) {
		this.wcTypeService = wcTypeService;
	}
}
