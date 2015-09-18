package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Non-Symmetry Tax Location Controller
 * @author svangara
 *
 */

@RestController
public class NonSymmetryTaxLocationController {
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxLocationController.class);
	
	/**
	 * get all Non-Symmetry Tax Location list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/nonSymmetryTaxLocationController/getNonSymmetryTaxLocationList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getNonSymmetryTaxLocationList() {
		try {
			logger.info("NonSymmetryTaxLocationController -> getNonSymmetryTaxLocationList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax Location
	 * 
	 */
	@RequestMapping(value = "/nonSymmetryTaxLocationController/saveOrUpdateNonSymmetryTaxLocation", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateNonSymmetryTaxLocation(@RequestBody Object object) {
		try {
			logger.info("NonSymmetryTaxLocationController -> saveOrUpdateNonSymmetryTaxLocation");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
