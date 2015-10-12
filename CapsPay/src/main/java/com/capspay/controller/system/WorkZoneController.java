package com.capspay.controller.system;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.WorkZoneDto;
import com.capspay.service.system.WorkZoneService;



/**
 * Work Zone Controller
 * @author svangara
 *
 */

@RestController
public class WorkZoneController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(WorkZoneController.class);
	
	@Autowired
	private WorkZoneService workZoneService;
	
	/**
	 * get all Work Zone list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/workZoneController/getWorkZoneList", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkZoneDto> getWorkZoneList(@RequestParam String contractType, @RequestParam Long unionLocalId) throws Exception {
		logger.info("WorkZoneController -> getWorkZoneList");
		List<WorkZoneDto> workZoneDtoList = new ArrayList<WorkZoneDto>();
		try {
			workZoneDtoList = this.workZoneService.getWorkZoneList(contractType, unionLocalId);
			return workZoneDtoList;

		} catch (Exception e) {
			throw e;
		}
		
	}
	
	/**
	 * For adding/Updating/Deleting Work Zone
	 * 
	 */
	@RequestMapping(value = "/workZoneController/saveOrUpdateWorkZone", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WorkZoneDto saveOrUpdateWorkZone(@RequestBody WorkZoneDto workZoneDto) throws Exception {
		try {
			logger.info("WorkZoneController -> saveOrUpdateWorkZone");
			workZoneDto = this.workZoneService.saveOrUpateWorkZone(workZoneDto);
			return workZoneDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/workZoneController/getWorkZoneComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkZoneDto> getWorkZoneComboList(String contractType, Long unionLocalId) throws Exception {
		logger.info("WorkZoneController -> getWorkZoneComboList");
		List<WorkZoneDto> WorkZoneDtoList = new ArrayList<WorkZoneDto>();
		try {
			WorkZoneDtoList = workZoneService.getWorkZoneComboList(contractType, unionLocalId);
			return WorkZoneDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setWorkZoneService(WorkZoneService workZoneService) {
		this.workZoneService = workZoneService;
	}
	
}
