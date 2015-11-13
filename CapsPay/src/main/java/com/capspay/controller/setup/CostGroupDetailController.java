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

import com.capspay.dto.setup.CostGroupDetailDto;
import com.capspay.dto.setup.CostGroupOverHeadDto;
import com.capspay.service.setup.CostGroupDetailService;


/**
 * Cost Group Details Controller
 * @author svangara
 *
 */

@RestController
public class CostGroupDetailController {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailController.class);
	@Autowired
	private CostGroupDetailService costGroupDetailService;
	
	/**
	 * get all Cost Group Details - Cost Code list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/costGroupDetailController/getCostGroupCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<CostGroupDetailDto> getCostGroupCostCodeList(Long eorId, Long costGroupId, String tk1Value, Long categoryTypeId) {
			logger.info("CostGroupDetailController -> getCostGroupCostCodeList");
			List<CostGroupDetailDto> costGroupDetailDtoList = new ArrayList<CostGroupDetailDto>();
			try {
				costGroupDetailDtoList = costGroupDetailService.getCostGroupCostCodeList(eorId, costGroupId, tk1Value, categoryTypeId);
			} catch (Exception e) {
				e.printStackTrace();
			}
			return costGroupDetailDtoList;	
	}
	
	/**
	 * get all Cost Group Details - Overhead Types list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/costGroupDetailController/getCostGroupOverheadTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<CostGroupOverHeadDto> getCostGroupOverHeadList(Long costGroupId, Long eorId, Long categoryTypeId) {
		logger.info("CostGroupDetailController -> getCostGroupOverheadTypeList");
		List<CostGroupOverHeadDto> costGroupOverHeadList = new ArrayList<CostGroupOverHeadDto>();
		try {
			costGroupOverHeadList = costGroupDetailService.getCostGroupOverHeadList(costGroupId, eorId, categoryTypeId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupOverHeadList;	
	}
	
	/**
	 * For adding/Updating/Deleting Cost Group Details - Cost Code
	 * 
	 */
	@RequestMapping(value = "/costGroupDetailController/saveOrUpdateCostGroupCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupDetailDto saveOrUpdateCostGroupDetail(@RequestBody CostGroupDetailDto costGroupDetailDto) throws Exception {
		try {
			logger.info("CostGroupDetailController -> saveOrUpdateCostGroupCostCode");
			costGroupDetailDto = this.costGroupDetailService.saveOrUpdateCostGroupDetail(costGroupDetailDto);
			if (costGroupDetailDto.getUpdateCount() == -1) {
				costGroupDetailDto.setMessage("Cost Code and Cost Group cannot be the same as an existing record");
			}
			return costGroupDetailDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Cost Group Details - Overhead Type
	 * 
	 */
	@RequestMapping(value = "/costGroupDetailController/saveOrUpdateCostGroupOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	CostGroupOverHeadDto saveOrUpdateCostGroupOverHead(@RequestBody CostGroupOverHeadDto costGroupOverHeadDto) {
		try {
			logger.info("CostGroupDetailController -> saveOrUpdateCostGroupOverheadType");
			costGroupOverHeadDto = this.costGroupDetailService.saveOrUpdateCostGroupOverHead(costGroupOverHeadDto);
			return costGroupOverHeadDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return costGroupOverHeadDto;
	}
	
	public void setCostGroupDetailService(CostGroupDetailService costGroupDetailService) {
		this.costGroupDetailService = costGroupDetailService;
	}
}
