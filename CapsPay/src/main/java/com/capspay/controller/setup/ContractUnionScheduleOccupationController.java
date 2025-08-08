package com.capspay.controller.setup;

import java.util.List;

import com.capspay.utils.CommonUtil;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.combo.ContractUnionScheduleOccupationComboDto;
import com.capspay.dto.setup.ContractUnionScheduleOccupationDto;
import com.capspay.dto.timecard.TimecardOccupationComboDto;
import com.capspay.service.setup.ContractUnionScheduleOccupationService;
import com.fasterxml.jackson.core.type.TypeReference;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class ContractUnionScheduleOccupationController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ContractUnionScheduleOccupationController.class);

	@Autowired
	ContractUnionScheduleOccupationService contractUnionScheduleOccupationService;

	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationList(final Integer contractUnionScheduleId, final int isActive) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationList");
		return contractUnionScheduleOccupationService.getContractUnionScheduleOccupationList(contractUnionScheduleId, isActive);
	}

	@RequestMapping(value = "/contractUnionScheduleOccupationController/saveOrUpdateContractUnionScheduleOccupation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ContractUnionScheduleOccupationDto saveOrUpdateContractUnionScheduleOccupation(@RequestBody ContractUnionScheduleOccupationDto contractUnionScheduleOccupationDto) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> saveOrUpdateContractUnionScheduleOccupation");
		contractUnionScheduleOccupationDto = encodeClass(ContractUnionScheduleOccupationDto.class, contractUnionScheduleOccupationDto);
		contractUnionScheduleOccupationDto.setOccupationCode(CommonUtil.emptyIfNullOrLiteralNull(contractUnionScheduleOccupationDto.getOccupationCode()));
		contractUnionScheduleOccupationDto.setDescription(CommonUtil.emptyIfNullOrLiteralNull(contractUnionScheduleOccupationDto.getDescription()));
		contractUnionScheduleOccupationDto.setUnionOccupationCode(CommonUtil.emptyIfNullOrLiteralNull(contractUnionScheduleOccupationDto.getUnionOccupationCode()));
		contractUnionScheduleOccupationDto.setEeo1Code(CommonUtil.emptyIfNullOrLiteralNull(contractUnionScheduleOccupationDto.getEeo1Code()));
		return contractUnionScheduleOccupationService.saveOrUpdateContractUnionScheduleOccupation(contractUnionScheduleOccupationDto);
	}

	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationComboListByScheduleId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionScheduleOccupationComboDto> getContractUnionScheduleOccupationComboListByScheduleId(Integer contractUnionScheduleId) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationComboListByScheduleId");
		return this.contractUnionScheduleOccupationService.getContractUnionScheduleOccupationComboListByScheduleId(contractUnionScheduleId);
	}
	
	@RequestMapping(value = "/contractUnionScheduleOccupationController/getOccupationComboListForTimecard", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TimecardOccupationComboDto> getOccupationComboListForTimecard(Integer clientId, Integer projectId, String unionId, Integer locationId, String contractType, Integer isHRCSchedules) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getOccupationComboListForTimecard");
		unionId = escapeHtml(unionId);
		contractType = escapeHtml(contractType);
		return this.contractUnionScheduleOccupationService.getOccupationComboListForTimecard(clientId, projectId, unionId, locationId, contractType, isHRCSchedules);
	}

	@RequestMapping(value = "/contractUnionScheduleOccupationController/getContractUnionScheduleOccupationListByColumns", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ContractUnionScheduleOccupationDto> getContractUnionScheduleOccupationListByColumns(String occupationCode, String occupationType) throws Exception {
		logger.info("ContractUnionScheduleOccupationController -> getContractUnionScheduleOccupationListByColumns");
		occupationCode = escapeHtml(occupationCode);
		occupationType = escapeHtml(occupationType);
		return contractUnionScheduleOccupationService.getContractUnionScheduleOccupationListByColumns(occupationCode, occupationType);
	}
	@RequestMapping(value = "contractUnionScheduleOccupationController/deleteContractUnionScheduleOccupation", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public String deleteContractUnionScheduleOccupation(@RequestBody List<ContractUnionScheduleOccupationDto> contractUnionScheduleOccupationDto)throws Exception{
		logger.info("contractUnionScheduleOccupationController -> deleteContractUnionScheduleOccupation");
		contractUnionScheduleOccupationDto = encodeClassList(new TypeReference<List<ContractUnionScheduleOccupationDto>>(){}, contractUnionScheduleOccupationDto);
		String deleteStatus=this.contractUnionScheduleOccupationService.deleteContractUnionScheduleOccupation(contractUnionScheduleOccupationDto);
		return escapeHtml(deleteStatus);
		
	}

	public void setContractUnionScheduleOccupationService(ContractUnionScheduleOccupationService contractUnionScheduleOccupationService) {
		this.contractUnionScheduleOccupationService = contractUnionScheduleOccupationService;
	}

}
