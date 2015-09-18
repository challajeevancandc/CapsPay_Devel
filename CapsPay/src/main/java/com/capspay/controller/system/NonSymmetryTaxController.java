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
 * Non-Symmetry Tax Controller
 * @author svangara
 *
 */

@RestController
public class NonSymmetryTaxController {
	private static final Logger logger = LoggerFactory.getLogger(NonSymmetryTaxController.class);
	
	/**
	 * get all Non-Symmetry Tax list of system section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/nonSymmetryTaxController/getNonSymmetryTaxList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getNonSymmetryTaxList() {
		try {
			logger.info("NonSymmetryTaxController -> getNonSymmetryTaxList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Non-Symmetry Tax
	 * 
	 */
	@RequestMapping(value = "/nonSymmetryTaxController/saveOrUpdateNonSymmetryTax", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateNonSymmetryTax(@RequestBody Object object) {
		try {
			logger.info("NonSymmetryTaxController -> saveOrUpdateNonSymmetryTax");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
