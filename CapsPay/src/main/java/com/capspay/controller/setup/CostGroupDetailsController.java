package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Cost Group Details Controller
 * @author svangara
 *
 */

@RestController
public class CostGroupDetailsController {
	private static final Logger logger = LoggerFactory.getLogger(CostGroupDetailsController.class);
	
	/**
	 * get all Cost Group Details - Cost Code list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/costGroupDetailsController/getCostGroupCostCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getCostGroupCostCodeList() {
		try {
			logger.info("CostGroupDetailsController -> getCostGroupCostCodeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * get all Cost Group Details - Overhead Types list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/costGroupDetailsController/getCostGroupOverheadTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getCostGroupOverheadTypeList() {
		try {
			logger.info("CostGroupDetailsController -> getCostGroupOverheadTypeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Cost Group Details - Cost Code
	 * 
	 */
	@RequestMapping(value = "/costGroupDetailsController/saveOrUpdateCostGroupCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateCostGroupCostCode(@RequestBody Object object) {
		try {
			logger.info("CostGroupDetailsController -> saveOrUpdateCostGroupCostCode");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Cost Group Details - Overhead Type
	 * 
	 */
	@RequestMapping(value = "/costGroupDetailsController/saveOrUpdateCostGroupOverheadType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateCostGroupOverheadType(@RequestBody Object object) {
		try {
			logger.info("CostGroupDetailsController -> saveOrUpdateCostGroupOverheadType");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
