package com.capspay.controller.rules;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Production Fee Assignment Controller
 * @author svangara
 *
 */

@RestController
public class ProductionFeeAssignmentController {
	private static final Logger logger = LoggerFactory.getLogger(ProductionFeeAssignmentController.class);
	
	/**
	 * get all Production Fee Assignment list of Rules section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/productionFeeAssignmentController/getProductionFeeAssignmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getProductionFeeAssignmentList() {
		try {
			logger.info("ProductionFeeAssignmentController -> getProductionFeeAssignmentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Production Fee Assignment
	 * 
	 */
	@RequestMapping(value = "/productionFeeAssignmentController/saveOrUpdateProductionFeeAssignment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateProductionFeeAssignment(@RequestBody Object object) {
		try {
			logger.info("ProductionFeeAssignmentController -> saveOrUpdateProductionFeeAssignment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
