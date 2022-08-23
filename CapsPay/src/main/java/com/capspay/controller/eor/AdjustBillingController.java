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
import com.capspay.dto.eor.AdjustBillingTypeComboDto;
import com.capspay.dto.eor.BillingDto;
import com.capspay.service.eor.AdjustBillingService;
import com.capspay.service.eor.AdjustTaxesService;

@RestController
public class AdjustBillingController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(InvoiceController.class);

	@Autowired
	AdjustBillingService adjustBillingService;
	
	@Autowired
	AdjustTaxesService adjustTaxesService;

	@RequestMapping(value = "/adjustBillingController/getAdjustBillingList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<BillingDto> getAdjustBillingList(Long invoiceGroupId, Integer eorEmployeeId, String billingType, Integer billingTypeId) throws Exception {
		logger.info("AdjustBillingController -> getTimecardBillingTaxList");
		billingType = escapeHtml(billingType);
		List<BillingDto> timecardBillingTaxList = new ArrayList<BillingDto>();
		timecardBillingTaxList = this.adjustBillingService.getAdjustBillingList(invoiceGroupId, eorEmployeeId, billingType, billingTypeId);
		return timecardBillingTaxList;
	}
	
	@RequestMapping(value = "/adjustBillingController/saveOrUpdateBilling", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BillingDto saveOrUpdateBilling(@RequestBody BillingDto timecardBillingTaxDto) throws Exception {
		logger.info("AdjustBillingController -> saveOrUpdateBilling");
		
		BillingDto timecardBillingDto = new BillingDto();
		timecardBillingTaxDto = encodeClass(BillingDto.class, timecardBillingTaxDto);
		timecardBillingDto = adjustBillingService.saveOrUpdateBilling(timecardBillingTaxDto);
		
		// update Invoice Total amounts
		adjustTaxesService.updateInvoiceTotals(timecardBillingTaxDto.getInvoiceGroupId(), timecardBillingTaxDto.getUpdateUser());
		return timecardBillingDto;
	}
	
	@RequestMapping(value = "/adjustBillingController/getEorEmployeeListByInvoiceGroupId", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<AdjustBillingEmployeeComboDto> getEorEmployeeListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingController -> getEorEmployeeListByInvoiceGroupId");
		List<AdjustBillingEmployeeComboDto> employeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		employeeList = this.adjustBillingService.getEorEmployeeListByInvoiceGroupId(invoiceGroupId);
		return employeeList;
	}
	
	@RequestMapping(value = "/adjustBillingController/getBillingTypListByInvoiceGroupId", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<AdjustBillingTypeComboDto> getBillingTypListByInvoiceGroupId(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingController -> getBillingTypListByInvoiceGroupId");
		List<AdjustBillingTypeComboDto> billingTypeList = new ArrayList<AdjustBillingTypeComboDto>();
		billingTypeList = this.adjustBillingService.getBillingTypListByInvoiceGroupId(invoiceGroupId);
		return billingTypeList;
	}

	public void setBillingTaxService(AdjustBillingService billingTaxService) {
		this.adjustBillingService = billingTaxService;
	}
	
}
