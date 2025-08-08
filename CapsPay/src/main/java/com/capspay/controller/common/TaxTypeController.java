package com.capspay.controller.common;

import java.util.ArrayList;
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
import com.capspay.utils.CommonUtil;


/**
 * @author svangara
 *
 */
@RestController
public class TaxTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(TaxTypeController.class);
	
	@Autowired
	private TaxTypeService taxTypeService;
	
	@RequestMapping(value = "/taxTypeController/getTaxTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TaxTypeDto> getTaxTypeComboList() throws Exception {
		logger.info("TaxTypeController -> getTaxTypeComboList");
		List<TaxTypeDto> taxTypeComboList = new ArrayList<TaxTypeDto>();
		try {
			taxTypeComboList = taxTypeService.getTaxTypeComboList();
			return taxTypeComboList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/taxTypeController/getTaxTypeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TaxTypeDto> getTaxTypeSearchList(String paramType,
			String paramValue, Integer isFederal, Integer isEmployer,
			String state, Integer isState, Integer isLocal,
			Integer excludeBilling, Integer excludeEor) throws Exception {
		logger.info("TaxTypeController -> getTaxTypeSearchList");
		List<TaxTypeDto> taxTypeSearchList = new ArrayList<TaxTypeDto>();
		if(CommonUtil.emptyIfNullOrLiteralNull(paramValue).isEmpty())
		{
			return taxTypeSearchList;
		}
		try {
			paramType = escapeHtml(paramType);
			state = escapeHtml(state);
			paramValue = escapeHtml(paramValue);
			taxTypeSearchList = taxTypeService.getTaxTypeSearchList(paramType,
					paramValue, isFederal, isEmployer, state, isState, isLocal,
					excludeBilling, excludeEor);
			return taxTypeSearchList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setTaxTypeService(TaxTypeService taxTypeService) {
		this.taxTypeService = taxTypeService;
	}	
}