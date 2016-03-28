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
import com.capspay.dto.eor.AdjustBillingEmployeeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.service.eor.AdjustBillingService;

@RestController
public class AdjustBillingController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceController.class);

	@Autowired
	AdjustBillingService adjustBillingService;

	@RequestMapping(value = "/adjustBillingController/getAdjustBillingList", method = RequestMethod.GET)
	@ResponseBody
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId) throws Exception {
		logger.info("AdjustBillingController -> getTimecardBillingTaxList");
		List<BillingDto> timecardBillingTaxList = new ArrayList<BillingDto>();
		timecardBillingTaxList = this.adjustBillingService.getAdjustBillingList(invoiceGroupId, eorEmployeeId);
		return timecardBillingTaxList;
	}
	
	@RequestMapping(value = "/adjustBillingController/saveOrUpdateBilling", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BillingDto saveOrUpdateBilling(@RequestBody BillingDto timecardBillingTaxDto) throws Exception {
		logger.info("AdjustBillingController -> saveOrUpdateBilling");
		return adjustBillingService.saveOrUpdateBilling(timecardBillingTaxDto);
	}
	
	@RequestMapping(value = "/adjustBillingController/getEorEmployeeListByInvoiceGroupId", method = RequestMethod.GET)
	@ResponseBody
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingController -> getTimecardBillingTaxList");
		List<AdjustBillingEmployeeComboDto> employeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		employeeList = this.adjustBillingService.getEorEmployeeListByInvoiceGroupId(invoiceGroupId);
		return employeeList;
	}

	public void setBillingTaxService(AdjustBillingService billingTaxService) {
		this.adjustBillingService = billingTaxService;
	}
	
}
