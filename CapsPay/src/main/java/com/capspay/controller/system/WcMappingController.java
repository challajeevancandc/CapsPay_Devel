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
import com.capspay.dto.system.WcMappingDto;
import com.capspay.service.system.WcMappingService;

/**
 * 
 * @author svangara
 * 
 */
@RestController
public class WcMappingController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(WcMappingController.class);

	@Autowired
	private WcMappingService wcMappingService;

	@RequestMapping(value = "/wcMappingController/getAllWcMappingList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<WcMappingDto> getAllWcMappingList(Integer workersCompensationId) throws Exception {
		logger.info("WcMappingController -> getAllWcMappingList");
		List<WcMappingDto> wcMappingDtos = wcMappingService.getAllWcMappingList(workersCompensationId);
		return wcMappingDtos;
	}

	@RequestMapping(value = "/wcMappingController/saveOrUpdateWcMapping", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcMappingDto saveOrUpdateWcMapping(@RequestBody WcMappingDto wcMappingDto) throws Exception {
		try {
			logger.info("WcTypeController -> saveOrUpdateWcMapping");
			wcMappingDto = encodeClass(WcMappingDto.class, wcMappingDto);
			wcMappingDto = this.wcMappingService.saveOrUpdateWcMapping(wcMappingDto);
			return wcMappingDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setWcMappingService(WcMappingService wcMappingService) {
		this.wcMappingService = wcMappingService;
	}

}
