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

import com.capspay.dto.combo.ClientProjectCreditTermDto;
import com.capspay.dto.eor.InvoiceBalanceDto;
import com.capspay.service.eor.InvoiceBalanceService;

@RestController
public class InvoiceBalanceController {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceBalanceController.class);
	
	@Autowired
	InvoiceBalanceService invoiceBalanceService;
	
	@RequestMapping(value = "/invoiceBalanceController/getInvoiceBalance", method = RequestMethod.GET)
	public @ResponseBody
	List<InvoiceBalanceDto> getInvoiceBalance(Integer invoiceNumber) {
		List<InvoiceBalanceDto>  results = new ArrayList<InvoiceBalanceDto>();
		try {
			logger.info("InvoiceBalanceController -> getInvoiceBalance");			
			results =  invoiceBalanceService.getInvoiceBalance(invoiceNumber);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return results;
	}
	
	@RequestMapping(value = "/invoiceBalanceController/getClientOrProjectCreditTermComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientProjectCreditTermDto> getClientOrProjectCreditTermComboList(Integer invoiceNumber) {
		List<ClientProjectCreditTermDto>  results = new ArrayList<ClientProjectCreditTermDto>();
		try {
			logger.info("InvoiceBalanceController -> getClientOrProjectCreditTermComboList");			
			results =  invoiceBalanceService.getClientOrProjectCreditTermComboList(invoiceNumber);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return results;
	}
	
	@RequestMapping(value = "/invoiceBalanceController/updateInvoiceBalance", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody InvoiceBalanceDto updateInvoiceBalance(@RequestBody InvoiceBalanceDto invoiceBalanceDto) throws Exception {
		logger.info("InvoiceBalanceController -> updateInvoiceBalance");
		try {			
			invoiceBalanceDto = this.invoiceBalanceService.updateInvoiceBalance(invoiceBalanceDto);
			return invoiceBalanceDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setInvoiceBalanceService(InvoiceBalanceService invoiceBalanceService) {
		this.invoiceBalanceService = invoiceBalanceService;
	}
}
