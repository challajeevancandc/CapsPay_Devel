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
import com.capspay.dto.combo.UnionComboDto;
import com.capspay.dto.setup.UnionDto;
import com.capspay.service.setup.UnionService;
import com.capspay.utils.ApplicationConstants;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class UnionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(UnionController.class);

	@Autowired
	private UnionService unionService;

	@RequestMapping(value = "/unionController/getUnionList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<UnionDto> getUnionList() throws Exception {
		logger.info("UnionController -> getUnionList");
		List<UnionDto> unionDtos = new ArrayList<UnionDto>();
		try {
			unionDtos = unionService.getUnionList();
			return unionDtos;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/unionController/saveOrUpdateUnion", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	UnionDto saveOrUpdateUnion(@RequestBody UnionDto unionDto) throws Exception {
		logger.info("UnionController -> saveOrUpdateUnion");
		try {
			unionDto = encodeClass(UnionDto.class, unionDto);
			unionDto = this.unionService.saveOrUpdateUnion(unionDto);
			if (unionDto.getUpdateCount() == -1) {
				unionDto.setMessage("The union already exists in the union list - can not add.");
			} else if (unionDto.getUpdateCount() == -2) {
				unionDto.setMessage("Can not delete Union- it is assigned to some employee");
			} else if (unionDto.getUpdateCount() == -3) {
				unionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				unionDto.setMessage(ApplicationConstants.EMPTY_STRING);
			}
			return unionDto;

		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/unionController/getUnionComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UnionComboDto> getUnionComboList(String filterParam) throws Exception {
		logger.info("UnionController -> getUnionComboList");
		filterParam = escapeHtml(filterParam);
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoList = this.unionService.getUnionComboList(filterParam);
			return unionComboDtoList;
		} catch (Exception e) {
			throw e;
		}

	}

	@RequestMapping(value = "/unionController/getUnionComboListByContractType", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UnionComboDto> getUnionComboListByContractType(String contractType) throws Exception {
		logger.info("UnionController -> getUnionComboListByContractType");
		contractType = escapeHtml(contractType);
		List<UnionComboDto> unionComboDtoListByContractType = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoListByContractType = this.unionService.getUnionComboListByContractType(contractType);
			return unionComboDtoListByContractType;
		} catch (Exception e) {
			throw e;
		}

	}
	
	@RequestMapping(value = "/unionController/getUnionComboListForDeductions", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	 List<UnionComboDto> getUnionComboListForDeductions(String unionId) throws Exception {
		logger.info("UnionController -> getUnionComboListByContractType");
		unionId = escapeHtml(unionId);
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoList = this.unionService.getUnionComboListForDeductions(unionId);
			return unionComboDtoList;
		} catch (Exception e) {
			throw e;
		}

	}
	@RequestMapping(value = "/unionController/getUnionLocalComboListForTimecard", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<UnionComboDto> getUnionLocalComboListForTimecard(final Integer clientId, final Integer projectId, final Integer locationId, String contractType, final Integer isHRCSchedules) throws Exception {
		logger.info("UnionController -> getUnionLocalComboListForTimecard");
		contractType = escapeHtml(contractType);
		List<UnionComboDto> unionComboDtoList = new ArrayList<UnionComboDto>();
		try {
			unionComboDtoList = this.unionService.getUnionLocalComboListForTimecard(clientId, projectId, locationId, contractType, isHRCSchedules);
			return unionComboDtoList;
		} catch (Exception e) {
			throw e;
		}

	}

	public void setUnionService(UnionService unionService) {
		this.unionService = unionService;
	}

}
