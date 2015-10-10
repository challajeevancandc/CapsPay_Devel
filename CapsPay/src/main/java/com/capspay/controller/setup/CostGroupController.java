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

import com.capspay.dto.combo.CostGroupComboDto;
import com.capspay.dto.setup.CostGroupDto;
import com.capspay.service.setup.CostGroupService;

/**
 * This controller is used to perform CRUD operation on cc_cost_group(setup
 * CostGroup) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class CostGroupController {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupController.class);

	@Autowired
	private CostGroupService costGroupService;

	/**
	 * get all CostGroup list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/costGroupController/getCostGroupList", method = RequestMethod.GET)
	@ResponseBody
	public List<CostGroupDto> getCostGroupList(Long eorId) {
		logger.info("CostGroupController -> getCostGroupList");
		List<CostGroupDto> costGroupDtos = costGroupService.getCostGroupList(eorId);
		return costGroupDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// cc_cost_group(CostGroup) table data
	@RequestMapping(value = "/costGroupController/saveOrUpdateCostGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupDto saveOrUpdateCostGroup(@RequestBody CostGroupDto costGroupDto) {
		try {
			logger.info("CostGroupController -> saveOrUpdateCostGroup");
			costGroupDto = this.costGroupService.saveOrUpdateCostGroup(costGroupDto);
			costGroupDto.setSuccess(true);
			return costGroupDto;
		} catch (Exception e) {
			return costGroupDto;
		}
	}
	
	/**
	 * this return all CostGroup Combo list based on eor id
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/costGroupController/getCostGroupComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupid) {
		List<CostGroupComboDto> costGroupComboDtoList = new ArrayList<CostGroupComboDto>();
		try {
			logger.info("CostGroupController -> getCostGroupComboList");
			costGroupComboDtoList = this.costGroupService.getCostGroupComboList(eorId, costGroup, costGroupid);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupComboDtoList;
	}

	public void setCostGroupService(CostGroupService costGroupService) {
		this.costGroupService = costGroupService;
	}

}
