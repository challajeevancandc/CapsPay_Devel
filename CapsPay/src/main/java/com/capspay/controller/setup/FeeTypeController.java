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
 * Fee Type Controller
 * @author svangara
 *
 */

@RestController
public class FeeTypeController {
	private static final Logger logger = LoggerFactory.getLogger(FeeTypeController.class);
	
	/**
	 * get all Fee Type list of Setup section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/feeTypeController/getFeeTypeList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getFeeTypeList() {
		try {
			logger.info("FeeTypeController -> getFeeTypeList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Fee Type
	 * 
	 */
	@RequestMapping(value = "/feeTypeController/saveOrUpdateFeeType", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateFeeType(@RequestBody Object object) {
		try {
			logger.info("FeeTypeController -> saveOrUpdateFeeType");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
