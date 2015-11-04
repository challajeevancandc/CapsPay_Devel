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
 * This controller is used to perform CRUD operation on cc_cost_group(setup
 * CostGroup) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class CostGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(CostGroupController.class);

	@Autowired
	private CostGroupService costGroupService;

	/**
	 * get all CostGroup list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/costGroupController/getCostGroupList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<CostGroupDto>> getCostGroupList(@RequestParam Long eorId, @RequestParam Integer page, @RequestParam Integer startIndex,@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) throws Exception {
		try {
			logger.info("CostGroupController -> getCostGroupList");
			List<CostGroupDto> costGroupDtos = costGroupService.getCostGroupList(eorId, page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Long totalRecords = costGroupService.getTotalCostGroup(eorId);
			ResponseList<List<CostGroupDto>> response = new ResponseList<List<CostGroupDto>>(costGroupDtos, totalRecords, true);
			return response;

		} catch (Exception e) {
			return new ResponseList<List<CostGroupDto>>(null, 0L, false);
		}
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// cc_cost_group(CostGroup) table data
	@RequestMapping(value = "/costGroupController/saveOrUpdateCostGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupDto saveOrUpdateCostGroup(@RequestBody CostGroupDto costGroupDto) throws Exception {
		logger.info("CostGroupController -> saveOrUpdateCostGroup");
		try {
			costGroupDto = this.costGroupService.saveOrUpdateCostGroup(costGroupDto);
			return costGroupDto;
		} catch (Exception e) {
			throw e;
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
	List<CostGroupComboDto> getCostGroupComboList(Long eorId, String costGroup, Long costGroupId) throws Exception {
		List<CostGroupComboDto> costGroupComboDtoList = new ArrayList<CostGroupComboDto>();
		logger.info("CostGroupController -> getCostGroupComboList");
		try {
			costGroupComboDtoList = this.costGroupService.getCostGroupComboList(eorId, costGroup, costGroupId);
			return costGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/*@RequestMapping(value = "/costGroupController/copyCostGroup", method = RequestMethod.GET)
	public @ResponseBody
	void copyCostGroup(Long oldCostGroupId, Long costGroupId, Long updateUser) throws Exception {
		logger.info("CostGroupController -> copyCostGroup");
		try {
			this.costGroupService.copyCostGroup(oldCostGroupId, costGroupId, updateUser);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
*/
	public void setCostGroupService(CostGroupService costGroupService) {
		this.costGroupService = costGroupService;
	}

}
