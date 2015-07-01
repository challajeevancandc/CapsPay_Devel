package com.capspay.controller.setup;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.setup.SalespersonDto;
import com.capspay.service.setup.SalespersonService;

/**
 * This controller is used to perform CRUD operation on ax_salesperson(setup
 * Salesperson) table.
 * 
 * @author svangara
 * 
 */

@RestController
public class SalespersonController {
	private static final Logger logger = LoggerFactory
			.getLogger(SalespersonController.class);

	@Autowired
	private SalespersonService salespersonService;

	/**
	 * get all Salesperson list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/salespersonController/getSalespersonList", method = RequestMethod.GET)
	@ResponseBody
	public List<SalespersonDto> getSalespersonList() {
		logger.info("salespersonController -> getSalespersonList");
		List<SalespersonDto> salespersonDtos = salespersonService
				.getSalespersonList();
		return salespersonDtos;
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_salesperson(Salesperson) table data
	@RequestMapping(value = "/salespersonController/saveOrUpdateSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody SalespersonDto saveOrUpdateSalesperson(
			@ModelAttribute SalespersonDto salespersonDto) {
		try {
			logger.info("salespersonController -> saveOrUpdateSalesperson");
			salespersonDto = this.salespersonService
					.saveOrUpdateSalesperson(salespersonDto);
			salespersonDto.setSuccess(true);
			return salespersonDto;
		} catch (Exception e) {
			return salespersonDto;
		}
	}

	public void setSalespersonService(SalespersonService salespersonService) {
		this.salespersonService = salespersonService;
	}

}
