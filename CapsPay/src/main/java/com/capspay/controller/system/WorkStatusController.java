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

import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.service.system.WorkStatusService;

/**
 * This controller is used to perform CRUD operation on Work Status.
 * 
 * @author svangara
 * 
 */

@RestController
public class WorkStatusController {
	private static final Logger logger = LoggerFactory.getLogger(WorkStatusController.class);

	@Autowired
	private WorkStatusService workStatusService;

	/**
	 * get all Work Status list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/workStatusController/getWorkStatusList", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusDto> getWorkStatusList(@RequestParam String contractType, @RequestParam Long unionLocalId) {
		logger.info("WorkStatusController -> getWorkStatusList");
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		try {
			workStatusDtoList = this.workStatusService.getWorkStatusList(contractType, unionLocalId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusDtoList;
	}
	
	/**
	 * For adding/Updating/Deleting Work Status
	 * 
	 */
	@RequestMapping(value = "/workStatusController/saveOrUpdateWorkStatus", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WorkStatusDto saveOrUpdateWorkStatus(@RequestBody WorkStatusDto workStatusDto) {
		try {
			logger.info("WorkStatusController -> saveOrUpdateWorkStatus");
			workStatusDto = this.workStatusService.saveOrUpateWorkStatus(workStatusDto);
			return workStatusDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusDto;
	}
	
	/**
	 * this return all Work Status Combo List By Distinct Status
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListByDistinctStatus", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) {
		logger.info("WorkStatusController -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoDistinctList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoDistinctList = workStatusService.getWorkStatusComboListByDistinctStatus(filterParam);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoDistinctList;
	}
	
	@RequestMapping(value = "/workStatusController/getWorkStatusComboListForDayType", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListForDayType() {
		logger.info("WorkStatusController -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusService.getWorkStatusComboListForDayType();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoList;
	}
	
	@RequestMapping(value = "/workStatusController/getWorkStatusComboListAddPayCode", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() {
		logger.info("WorkStatusController -> getWorkStatusComboListAddPayCode");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusService.getWorkStatusComboListAddPayCode();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workStatusComboDtoList;
	}

	public void setWorkStatusService(WorkStatusService workStatusService) {
		this.workStatusService = workStatusService;
	}

}
