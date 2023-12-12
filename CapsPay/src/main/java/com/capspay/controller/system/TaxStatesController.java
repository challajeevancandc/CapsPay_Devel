package com.capspay.controller.system;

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
import com.capspay.dao.common.CommonDao;
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.dto.system.TaxStatesDto;
import com.capspay.service.system.TaxStatesService;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class TaxStatesController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(TaxStatesController.class);

	@Autowired
	private TaxStatesService taxStateService;
	
	@Autowired
	CommonDao commonDao;

	@RequestMapping(value = "/taxStatesController/getAllTaxStatesValues", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TaxStatesDto> getAllTaxStatesValues() throws Exception {
		List<TaxStatesDto> taxStateDto = new ArrayList<TaxStatesDto>();
		logger.info("taxstatesController -> getAllTaxStatesValues");
		try {
			taxStateDto = taxStateService.getAllTaxStatesValues();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		}
		return taxStateDto;
	}

	 @RequestMapping(value = "/taxstatesController/saveOrUpdateTaxstate", method = RequestMethod.POST, headers = "Accept=application/json")
	 public @ResponseBody
	List<TaxStatesDto> saveOrUpdateTaxState(@RequestBody List<TaxStatesDto> taxStateDtoList  ) throws Exception {
		 logger.info("taxstatesController -> saveOrUpdateTaxstate");
		 List<TaxStatesDto> savedTaxStatesList = new ArrayList<TaxStatesDto>();
			try {
				taxStateDtoList = encodeClassList(new TypeReference<List<TaxStatesDto>>() {}, taxStateDtoList);
				savedTaxStatesList = this.taxStateService.saveOrUpdateTaxState(taxStateDtoList);
			} catch (Exception e) {
				logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				throw e;
			}
			return savedTaxStatesList;
	}
}
