package com.capspay.controller.eor;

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
import com.capspay.dto.eor.TaxPaymentDto;
import com.capspay.service.eor.TaxPaymentService;
import com.fasterxml.jackson.core.type.TypeReference;



/**
 * Tax Payment Controller
 * @author bpatil
 *
 */

@RestController
public class TaxPaymentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(TaxPaymentController.class);
	
	/**
	 * get all Tax Payment list of Eor section(admin)
	 * 
	 * @return
	 */

	@Autowired
	TaxPaymentService taxPaymentService;
	
	@RequestMapping(value = "/taxPaymentController/getTaxPaymentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<TaxPaymentDto> getTaxPaymentList(final Integer eorId, String state, final Integer taxYear, final Integer taxQuarter) throws Exception {
		List<TaxPaymentDto>  results = new ArrayList<TaxPaymentDto>();
		try {
			state = escapeHtml(state);
			logger.info("TaxPaymentController -> getTaxPaymentList");
			
			results =  taxPaymentService.getTaxPaymentList(eorId, state, taxYear, taxQuarter);

		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return results;
	}
	
	/**
	 * For adding/Updating/Deleting Tax Payment
	 * @throws Exception 
	 * 
	 */
	@RequestMapping(value = "/taxPaymentController/saveOrUpdateTaxPayment", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<TaxPaymentDto> saveOrUpdateTaxPayment(@RequestBody List<TaxPaymentDto> taxPaymentList) throws Exception {
		List<TaxPaymentDto> savedTaxPaymentList = new ArrayList<TaxPaymentDto>();
		try {
			taxPaymentList = encodeClassList(new TypeReference<List<TaxPaymentDto>>() {}, taxPaymentList);
			logger.info("TaxPaymentController -> saveOrUpdateTaxPayment");
			savedTaxPaymentList = taxPaymentService.saveOrUpdateTaxPayment(taxPaymentList);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return savedTaxPaymentList;
	}

	public void setTaxPaymentService(TaxPaymentService taxPaymentService) {
		this.taxPaymentService = taxPaymentService;
	}
}
