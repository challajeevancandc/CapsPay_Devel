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
 * Wc Group Details Controller
 * @author svangara
 *
 */

@RestController
public class WcGroupDetailsController {
	private static final Logger logger = LoggerFactory.getLogger(WcGroupDetailsController.class);
	
	/**
	 * get all Wc Group Details list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/wcGroupDetailsController/getWcGroupDetailsList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getWcGroupDetailsList(Long wcGroupId) {
		try {
			logger.info("WcGroupDetailsController -> getWcGroupDetailsList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Wc Group Details
	 * 
	 */
	@RequestMapping(value = "/wcGroupDetailsController/saveOrUpdateWcGroupDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateWcGroupDetails(@RequestBody Object object) {
		try {
			logger.info("WcGroupDetailsController -> saveOrUpdateWcGroupDetails");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
