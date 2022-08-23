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
import com.capspay.dto.combo.TCWorkStatusComboDto;
import com.capspay.dto.combo.WorkStatusComboDto;
import com.capspay.dto.system.WorkStatusDto;
import com.capspay.service.system.WorkStatusService;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class WorkStatusController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(WorkStatusController.class);

	@Autowired
	private WorkStatusService workStatusService;

	@RequestMapping(value = "/workStatusController/getWorkStatusList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WorkStatusDto> getWorkStatusList(String contractType,  Integer unionLocalId) throws Exception {
		logger.info("WorkStatusController -> getWorkStatusList");
		contractType = escapeHtml(contractType);
		List<WorkStatusDto> workStatusDtoList = new ArrayList<WorkStatusDto>();
		try {
			workStatusDtoList = this.workStatusService.getWorkStatusList(contractType, unionLocalId);
		} catch (Exception e) {
			throw e;
		}
		return workStatusDtoList;
	}

	@RequestMapping(value = "/workStatusController/saveOrUpdateWorkStatus", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WorkStatusDto saveOrUpdateWorkStatus(@RequestBody WorkStatusDto workStatusDto) throws Exception {
		try {
			logger.info("WorkStatusController -> saveOrUpdateWorkStatus");
			workStatusDto = encodeClass(WorkStatusDto.class, workStatusDto);
			workStatusDto = this.workStatusService.saveOrUpateWorkStatus(workStatusDto);
			return workStatusDto;
		} catch (Exception e) {
			throw e;
		}

	}

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListByDistinctStatus", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListByDistinctStatus(String filterParam) throws Exception {
		logger.info("WorkStatusController -> getWorkStatusComboListByDistinctStatus");
		filterParam = escapeHtml(filterParam);
		List<WorkStatusComboDto> workStatusComboDtoDistinctList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoDistinctList = workStatusService.getWorkStatusComboListByDistinctStatus(filterParam);
		} catch (Exception e) {
			throw e;
		}
		return workStatusComboDtoDistinctList;
	}
	
	@RequestMapping(value = "/workStatusController/getWorkStatusComboListByUnionId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TCWorkStatusComboDto> getWorkStatusComboListByUnionId(String contractType, String unionId, Integer isInternalUser) throws Exception {
		logger.info("WorkStatusController -> getWorkStatusComboListByUnionId");
		contractType = escapeHtml(contractType);
		unionId = escapeHtml(unionId);
		List<TCWorkStatusComboDto> workStatusComboDtoList = new ArrayList<TCWorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusService.getWorkStatusComboListByUnionId(contractType, unionId, isInternalUser);
		} catch (Exception e) {
			throw e;
		}
		return workStatusComboDtoList;
	}

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListForDayType", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListForDayType() throws Exception {
		logger.info("WorkStatusController -> getWorkStatusComboListForDayType");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusService.getWorkStatusComboListForDayType();
		} catch (Exception e) {
			throw e;
		}
		return workStatusComboDtoList;
	}

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListAddPayCode", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListAddPayCode() throws Exception {
		logger.info("WorkStatusController -> getWorkStatusComboListAddPayCode");
		List<WorkStatusComboDto> workStatusComboDtoList = new ArrayList<WorkStatusComboDto>();
		try {
			workStatusComboDtoList = workStatusService.getWorkStatusComboListAddPayCode();
		} catch (Exception e) {
			throw e;
		}
		return workStatusComboDtoList;
	}

	@RequestMapping(value = "/workStatusController/getWorkStatusComboListByStatus", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<WorkStatusComboDto> getWorkStatusComboListByStatus(String contractType, String workStatus) throws Exception {
		logger.info("WorkStatusController -> getWorkStatusComboListByStatus");
		contractType = escapeHtml(contractType);
		workStatus = escapeHtml(workStatus);
		return workStatusService.getWorkStatusComboListByStatus(contractType,workStatus);
	}

	public void setWorkStatusService(WorkStatusService workStatusService) {
		this.workStatusService = workStatusService;
	}

}
