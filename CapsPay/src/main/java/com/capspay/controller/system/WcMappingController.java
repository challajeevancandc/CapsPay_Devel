package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.system.WcMappingDto;
import com.capspay.service.system.WcMappingService;

/**
 * This controller is used to perform CRUD operation on wc mapping.
 * 
 * @author svangara
 * 
 */
@RestController
public class WcMappingController {
	private static final Logger logger = LoggerFactory
			.getLogger(WcMappingController.class);

	@Autowired
	private WcMappingService wcMappingService;

	@RequestMapping(value = "/wcMappingController/getAllWcMappingList", method = RequestMethod.GET)
	@ResponseBody
	public List<WcMappingDto> getAllWcMappingList(Long id) {
		logger.info("wcMappingController -> getAllWcMappingList");
		List<WcMappingDto> wcMappingDtos = wcMappingService
				.getAllWcMappingList(id);
		return wcMappingDtos;
	}

	public void setWcMappingService(WcMappingService wcMappingService) {
		this.wcMappingService = wcMappingService;
	}

}
