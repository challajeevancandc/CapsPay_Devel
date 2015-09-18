package com.capspay.controller.system;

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
import com.capspay.service.system.WorkStatusService;

/**
 * This controller is used to perform CRUD operation on Work Status.
 * 
 * @author svangara
 * 
 */

@RestController
public class WorkStatusController {
	private static final Logger logger = LoggerFactory
			.getLogger(WorkStatusController.class);

	@Autowired
	private WorkStatusService workStatusService;

	/**
	 * get all Work Status list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/workStatusController/getWorkStatusList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getWorkStatusList(@RequestParam Long contractType) {
		try {
			logger.info("WorkStatusController -> getWorkStatusList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Work Status
	 * 
	 */
	@RequestMapping(value = "/workStatusController/saveOrUpdateWorkStatus", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateWorkStatus(@RequestBody Object object) {
		try {
			logger.info("WorkStatusController -> saveOrUpdateWorkStatus");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * this return all Work Status Combo List By Distinct Status
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListByDistinctStatus", method = RequestMethod.GET)
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(
			String filterParam) {
		logger.info("WorkStatusController -> getWorkStatusComboListByDistinctStatus");
		List<WorkStatusComboDto> workStatusComboDtoList = this.workStatusService
				.getWorkStatusComboListByDistinctStatus(filterParam);
		return workStatusComboDtoList;
	}

	public void setWorkStatusService(WorkStatusService workStatusService) {
		this.workStatusService = workStatusService;
	}

}
