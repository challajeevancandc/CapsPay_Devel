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
import com.capspay.dto.combo.WcGroupComboDto;
import com.capspay.dto.setup.WcGroupDto;
import com.capspay.service.setup.WcGroupService;

/**
 * This controller is used to perform CRUD operation on cf_wc_group(setup
 * WcGroup) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class WcGroupController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(WcGroupController.class);

	@Autowired
	private WcGroupService wcGroupService;

	/**
	 * get all WcGroup list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/wcGroupController/getWcGroupList", method = RequestMethod.GET)
	@ResponseBody
	public List<WcGroupDto> getWcGroupList() throws Exception {
		logger.info("WcGroupController -> getWcGroupList");
		List<WcGroupDto> wcGroupDtos = new ArrayList<WcGroupDto>();
		try {
			wcGroupDtos = wcGroupService.getWcGroupList();
			return wcGroupDtos;
		} catch (Exception e) {
			throw e;
		}
		
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * cf_wc_group(WcGroup) table data
	 * 
	 */
	@RequestMapping(value = "/wcGroupController/saveOrUpdateWcGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	WcGroupDto saveOrUpdateWcGroup(@RequestBody WcGroupDto wcGroupDto) throws Exception {
		logger.info("WcGroupController -> saveOrUpdateWcGroup");
		try {
			wcGroupDto = this.wcGroupService.saveOrUpdateWcGroup(wcGroupDto);
			if (wcGroupDto.getUpdateCount() == -1) {
				wcGroupDto.setMessage("Wc Group already exists.");
			} else if (wcGroupDto.getUpdateCount() == -2) {
				wcGroupDto.setMessage("Can not delete-Wc Group.");
			} else if (wcGroupDto.getUpdateCount() == -3) {
				wcGroupDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				wcGroupDto.setMessage("");
			}
			return wcGroupDto;
		} catch (Exception e) {
			throw e;
			
		}
	}
	
	/**
	 * this return all WcGroup combo list
	 * 
	 * @author svangara
	 * @return
	 */

	@RequestMapping(value = "/wcGroupController/getWcGroupComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<WcGroupComboDto> getWcGroupComboList(String filterParam) throws Exception {
		logger.info("WcGroupController -> getWcGroupComboList");
		List<WcGroupComboDto> wcGroupComboDtoList = new ArrayList<WcGroupComboDto>();
		try {
			wcGroupComboDtoList = this.wcGroupService.getWcGroupComboList(filterParam);
			return wcGroupComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setWcGroupService(WcGroupService wcGroupService) {
		this.wcGroupService = wcGroupService;
	}

}
