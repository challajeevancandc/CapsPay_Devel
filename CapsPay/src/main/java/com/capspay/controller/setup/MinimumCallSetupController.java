package com.capspay.controller.setup;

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
import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.service.setup.MinimumCallSetupService;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class MinimumCallSetupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory
			.getLogger(MinimumCallSetupController.class);

	@Autowired
	private MinimumCallSetupService minimumCallSetupService;

	@RequestMapping(value = "/minimumCallSetupController/getMinimumCallSetupList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<MinimumCallSetupDto> getMinimumCallSetupList(Integer contractId) throws Exception {
		logger.info("MinimumCallSetupController -> getMinimumCallSetupList");
		List<MinimumCallSetupDto> minimumCallSetupDto = new ArrayList<MinimumCallSetupDto>();
		try {
			minimumCallSetupDto = minimumCallSetupService.getMinimumCallSetupList(contractId);
			return minimumCallSetupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/minimumCallSetupController/saveOrUpdateMinimumCallSetup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MinimumCallSetupDto saveOrUpdateMinimumCallSetup(@RequestBody MinimumCallSetupDto minimumCallSetupDto) throws Exception {
		logger.info("MinimumCallSetupController -> saveOrUpdateMinimumCallSetup");
		try {
			minimumCallSetupDto = encodeClass(MinimumCallSetupDto.class, minimumCallSetupDto);
			minimumCallSetupDto = this.minimumCallSetupService.saveOrUpdateMinimumCallSetup(minimumCallSetupDto);
			return minimumCallSetupDto;
		} catch (Exception e) {
			throw e;
		}

	}
	@RequestMapping(value = "contractUnionScheduleOccupationController/deleteMinCallSetup", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteMinCallSetup(@RequestBody List<MinimumCallSetupDto> minimumCallSetupDto)throws Exception{
		logger.info("MinimumCallSetupController -> deleteMinCallSetup");
		minimumCallSetupDto = encodeClassList(new TypeReference<List<MinimumCallSetupDto>>(){}, minimumCallSetupDto);
		String deleteStatus=this.minimumCallSetupService.deleteMinCallSetup(minimumCallSetupDto);
		return escapeHtml(deleteStatus);
		
	}
}
