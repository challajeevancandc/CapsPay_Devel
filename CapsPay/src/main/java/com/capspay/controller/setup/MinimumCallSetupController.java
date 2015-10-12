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



/**
 * Minimum Call Setup Controller
 * @author svangara
 *
 */

@RestController
public class MinimumCallSetupController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupController.class);

	@Autowired
	private MinimumCallSetupService minimumCallSetupService;
	
	/**
	 * get all Minimum Call Setup list of Setup section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/minimumCallSetupController/getMinimumCallSetupList", method = RequestMethod.GET)
	public @ResponseBody
	List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId) throws Exception {
		logger.info("MinimumCallSetupController -> getMinimumCallSetupList");
		List<MinimumCallSetupDto> minimumCallSetupDto = new ArrayList<MinimumCallSetupDto>();
		try {
			minimumCallSetupDto = minimumCallSetupService.getMinimumCallSetupList(contractId);
			return minimumCallSetupDto;

		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Minimum Call Setup
	 * 
	 */
	@RequestMapping(value = "/minimumCallSetupController/saveOrUpdateMinimumCallSetup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	MinimumCallSetupDto saveOrUpdateMinimumCallSetup(@RequestBody MinimumCallSetupDto minimumCallSetupDto) throws Exception {
		logger.info("MinimumCallSetupController -> saveOrUpdateMinimumCallSetup");
		try {
			minimumCallSetupDto = this.minimumCallSetupService.saveOrUpdateMinimumCallSetup(minimumCallSetupDto);
			return minimumCallSetupDto;
		}
		catch (Exception e) {
			throw e;
		}
		
	}
}

