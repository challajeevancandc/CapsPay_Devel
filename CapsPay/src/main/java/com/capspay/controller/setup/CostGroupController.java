package com.capspay.controller.setup;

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
import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.service.setup.CostGroupService;
import com.capspay.utils.ResponseList;

/**
 * 
 * @author svangara
 * 
 */

@RestController
public class CostGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupController.class);

	@Autowired
	private CostGroupService costGroupService;

	@RequestMapping(value = "/costGroupController/getCostGroupList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<CostGroupDto>> getCostGroupList(@RequestParam Integer eorId,@RequestParam Integer page, @RequestParam Integer startIndex, @RequestParam Integer pageSize, @RequestParam String sortColumn, @RequestParam String sortDirection, String filter) throws Exception {
		logger.info("CostGroupController -> getCostGroupList");
		sortColumn = escapeHtml(sortColumn);
		sortDirection = escapeHtml(sortDirection);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		try {
			List<CostGroupDto> costGroupDtos = costGroupService.getCostGroupList(eorId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Integer totalRecords = costGroupService.getTotalCostGroup(eorId, filter);
			ResponseList<List<CostGroupDto>> response = new ResponseList<List<CostGroupDto>>(costGroupDtos, totalRecords, true);
			return response;

		} catch (Exception e) {
			return new ResponseList<List<CostGroupDto>>(null, 0, false);
		}
	}

	@RequestMapping(value = "/costGroupController/saveOrUpdateCostGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupDto saveOrUpdateCostGroup(@RequestBody CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupController -> saveOrUpdateCostGroup");
		try {
			costGroupDto = encodeClass(CostGroupDto.class, costGroupDto);
			costGroupDto = this.costGroupService.saveOrUpdateCostGroup(costGroupDto);
			return costGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/costGroupController/getCostGroupComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<CostGroupComboDto> getCostGroupComboList(Integer eorId, String costGroup,
			Integer costGroupId) throws Exception {
		List<CostGroupComboDto> costGroupComboDtoList = new ArrayList<CostGroupComboDto>();
		logger.info("CostGroupController -> getCostGroupComboList");
		costGroup = escapeHtml(costGroup);
		try {
			costGroupComboDtoList = this.costGroupService.getCostGroupComboList(eorId, costGroup, costGroupId);
			return costGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setCostGroupService(CostGroupService costGroupService) {
		this.costGroupService = costGroupService;
	}

}
