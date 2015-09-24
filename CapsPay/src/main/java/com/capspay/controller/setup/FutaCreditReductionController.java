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

import com.capspay.dto.setup.FutaCreditReductionDto;
import com.capspay.service.setup.FutaCreditReductionService;

/**
 * This controller is used to perform CRUD operation on
 * pr_futa_credit_reduction(setup FutaCreditReduction) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class FutaCreditReductionController {
	
	private static final Logger logger = LoggerFactory.getLogger(FutaCreditReductionController.class);

	@Autowired
	private FutaCreditReductionService futaCreditReductionService;

	/**
	 * get all FutaCreditReduction list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/futaCreditReductionController/getFutaCreditReductionList", method = RequestMethod.GET)
	@ResponseBody
	public List<FutaCreditReductionDto> getFutaCreditReductionList() {
		logger.info("FutaCreditReductionController -> getFutaCreditReductionList");
		List<FutaCreditReductionDto> futaCreditReductionDtos = new ArrayList<FutaCreditReductionDto>();
		try {
			futaCreditReductionDtos = futaCreditReductionService.getFutaCreditReductionList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return futaCreditReductionDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// pr_futa_credit_reduction(FutaCreditReduction) table data
	@RequestMapping(value = "/futaCreditReductionController/saveOrUpdateFutaCreditReduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	FutaCreditReductionDto saveOrUpdateFutaCreditReduction(@RequestBody FutaCreditReductionDto futaCreditReductionDto) {
		logger.info("FutaCreditReductionController -> saveOrUpdateFutaCreditReduction");
		try {
			futaCreditReductionDto = this.futaCreditReductionService.saveOrUpdateFutaCreditReduction(futaCreditReductionDto);
			if (futaCreditReductionDto.getUpdateCount() == -1) {
				futaCreditReductionDto.setMessage("State, Year and Effective Date cannot be the same as an existing record");
			} else if (futaCreditReductionDto.getUpdateCount() == -2) {
				futaCreditReductionDto.setMessage("Can not delete-FutaCreditReductionBilling.");
			} else if (futaCreditReductionDto.getUpdateCount() == -3) {
				futaCreditReductionDto.setMessage("Someone updated the record, Please refresh before doing anything.");
			} else {
				futaCreditReductionDto.setMessage("");
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return futaCreditReductionDto;
	}

	public void setFutaCreditReductionService(FutaCreditReductionService futaCreditReductionService) {
		this.futaCreditReductionService = futaCreditReductionService;
	}

}
