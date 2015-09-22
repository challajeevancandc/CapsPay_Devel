package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;



/**
 * Tax Payment Controller
 * @author svangara
 *
 */

@RestController
public class TaxPaymentController {
	private static final Logger logger = LoggerFactory.getLogger(TaxPaymentController.class);
	
	/**
	 * get all Tax Payment list of Eor section(admin)
	 * 
	 * @return
	 */

	@RequestMapping(value = "/taxPaymentController/getTaxPaymentList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object> getTaxPaymentList() {
		try {
			logger.info("TaxPaymentController -> getTaxPaymentList");

		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
	
	/**
	 * For adding/Updating/Deleting Tax Payment
	 * 
	 */
	@RequestMapping(value = "/taxPaymentController/saveOrUpdateTaxPayment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Object saveOrUpdateTaxPayment(@RequestBody Object object) {
		try {
			logger.info("TaxPaymentController -> saveOrUpdateTaxPayment");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return null;
	}
}
