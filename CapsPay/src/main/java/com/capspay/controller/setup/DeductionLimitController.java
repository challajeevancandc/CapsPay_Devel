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

import com.capspay.dto.setup.DeductionLimitDto;
import com.capspay.service.setup.DeductionLimitService;



/**
 * Deduction Limit Controller
 * @author svangara
 *
 */

@RestController
public class DeductionLimitController {
	private static final Logger logger = LoggerFactory.getLogger(DeductionLimitController.class);
	
	@Autowired
	private DeductionLimitService deductionLimitService;

	/**
	 * get all Deduction Limit list of Setup section(admin)
	 * 
	 * @return
	 */
	@RequestMapping(value = "/deductionLimitController/getDeductionLimitList", method = RequestMethod.GET)
	public @ResponseBody
	List<DeductionLimitDto> getDeductionLimitList() {
		List<DeductionLimitDto> deductionLimitDto = new ArrayList<DeductionLimitDto>();
		try {
			logger.info("DeductionLimitController -> getDeductionLimitList");
			deductionLimitDto = deductionLimitService.getDeductionLimitList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionLimitDto;
	}
	
	/**
	 * For adding/Updating/Deleting Deduction Limit
	 * 
	 */
	@RequestMapping(value = "/deductionLimitController/saveOrUpdateDeductionLimit", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	DeductionLimitDto saveOrUpdateDeductionLimit(@RequestBody DeductionLimitDto deductionLimitDto) {
		try {
			logger.info("DeductionLimitController -> saveOrUpdateDeductionLimit");
			deductionLimitDto = this.deductionLimitService.saveOrUpateDeductionLimit(deductionLimitDto);
			return deductionLimitDto;
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionLimitDto;
	}

	public void setDeductionLimitService(DeductionLimitService deductionLimitService) {
		this.deductionLimitService = deductionLimitService;
	}
	
}
