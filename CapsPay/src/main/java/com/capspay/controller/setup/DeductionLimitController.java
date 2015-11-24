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
import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.service.setup.DeductionLimitService;



/**
 * Deduction Limit Controller
 * @author svangara
 *
 */

@RestController
public class DeductionLimitController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitController.class);
	
	@Autowired
	private DeductionLimitService deductionLimitService;

	/**
	 * get all Deduction Limit list of Setup section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/deductionLimitController/getDeductionLimitList", method = RequestMethod.GET)
	public @ResponseBody List<DeductionLimitDto> getDeductionLimitList() throws Exception {
		logger.info("DeductionLimitController -> getDeductionLimitList");
		List<DeductionLimitDto> deductionLimitDto = new ArrayList<DeductionLimitDto>();
		try {
			deductionLimitDto = deductionLimitService.getDeductionLimitList();
			return deductionLimitDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting Deduction Limit
	 * 
	 */
	@RequestMapping(value = "/deductionLimitController/saveOrUpdateDeductionLimit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody DeductionLimitDto saveOrUpdateDeductionLimit(@RequestBody DeductionLimitDto deductionLimitDto) throws Exception {
		logger.info("DeductionLimitController -> saveOrUpdateDeductionLimit");
		try {
			deductionLimitDto = this.deductionLimitService.saveOrUpateDeductionLimit(deductionLimitDto);
			return deductionLimitDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setDeductionLimitService(DeductionLimitService deductionLimitService) {
		this.deductionLimitService = deductionLimitService;
	}
	
}
