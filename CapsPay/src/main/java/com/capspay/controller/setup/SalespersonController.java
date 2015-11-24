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
import com.capspay.dto.combo.SalespersonComboDto;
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
public class SalespersonController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(SalespersonController.class);

	@Autowired
	private SalespersonService salespersonService;

	/**
	 * get all Salesperson list of setup section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/salespersonController/getSalespersonList", method = RequestMethod.GET)
	@ResponseBody
	public List<SalespersonDto> getSalespersonList() throws Exception {
		logger.info("SalespersonController -> getSalespersonList");
		List<SalespersonDto> salespersonDtos = new ArrayList<SalespersonDto>();
		try {
			salespersonDtos = salespersonService.getSalespersonList();
			return salespersonDtos;
		} catch (Exception e) {
			throw e;
		}
	}

	// For adding/Updating/Deleting(means just update deleted column)
	// ax_salesperson(Salesperson) table data
	@RequestMapping(value = "/salespersonController/saveOrUpdateSalesperson", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	SalespersonDto saveOrUpdateSalesperson(@RequestBody SalespersonDto salespersonDto) throws Exception {
		logger.info("SalespersonController -> saveOrUpdateSalesperson");
		try {
			salespersonDto = salespersonService.saveOrUpdateSalesperson(salespersonDto);
			return salespersonDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * this return all Salesperson Combo list
	 * 
	 * @author pdevi
	 * @return
	 */

	@RequestMapping(value = "/salespersonController/getSalespersonComboList", method = RequestMethod.GET)
	public @ResponseBody List<SalespersonComboDto> getSalespersonComboList() throws Exception {
		logger.info("SalespersonController -> getSalespersonComboList");
		List<SalespersonComboDto> salespersonComboDtoList = this.salespersonService.getSalespersonComboList();
		return salespersonComboDtoList;
	}
	
	public void setSalespersonService(SalespersonService salespersonService) {
		this.salespersonService = salespersonService;
	}

}
