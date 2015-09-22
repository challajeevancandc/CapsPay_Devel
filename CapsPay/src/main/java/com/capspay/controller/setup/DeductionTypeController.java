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
 * Deduction Type Controller
 * @author svangara
 *
 */

@RestController
public class DeductionTypeController {
	private static final Logger logger = LoggerFactory.getLogger(DeductionTypeController.class);
	
	/**
	 * get all Deduction Type list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/deductionTypeController/getDeductionTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getDeductionTypeList() {
		try {
			logger.info("DeductionTypeController -> getDeductionTypeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Deduction Type
	 * 
	 */
	@RequestMapping(value = "/deductionTypeController/saveOrUpdateDeductionType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateDeductionType(@RequestBody Object object) {
		try {
			logger.info("DeductionTypeController -> saveOrUpdateDeductionType");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
