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
 * Deduction Limit Controller
 * @author svangara
 *
 */

@RestController
public class DeductionLimitController {
	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitController.class);
	
	/**
	 * get all Deduction Limit list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/deductionLimitController/getDeductionLimitList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getDeductionLimitList() {
		try {
			logger.info("DeductionLimitController -> getDeductionLimitList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Deduction Limit
	 * 
	 */
	@RequestMapping(value = "/deductionLimitController/saveOrUpdateDeductionLimit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateDeductionLimit(@RequestBody Object object) {
		try {
			logger.info("DeductionLimitController -> saveOrUpdateDeductionLimit");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
