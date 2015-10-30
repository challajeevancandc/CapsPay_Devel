package com.capspay.controller.common;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.common.TaxTypeDto;
import com.capspay.service.common.TaxTypeService;


/**
 * @author svangara
 *
 */
@RestController
public class TaxTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(TaxTypeController.class);
	
	@Autowired
	private TaxTypeService taxTypeService;
	
	@RequestMapping(value = "/taxTypeController/getTaxTypeComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<TaxTypeDto> getTaxTypeComboList() throws Exception {
		logger.info("TaxTypeController -> getTaxTypeComboList");
		return this.taxTypeService.getTaxTypeComboList();
	}

	public void setTaxTypeService(TaxTypeService taxTypeService) {
		this.taxTypeService = taxTypeService;
	}
	
}
