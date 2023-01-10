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
import com.capspay.dto.eor.AdjustDeductionTaxDto;
import com.capspay.dto.eor.InvoiceGroupDeductionTaxDto;
import com.capspay.service.eor.AdjustDeductionsService;
import com.capspay.service.eor.AdjustTaxesService;

@RestController
public class AdjustDeductionsController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(AdjustDeductionsController.class);
    
    @Autowired
    AdjustDeductionsService adjustDeductionsService;
    
    @Autowired
    AdjustTaxesService adjustTaxesService;
    
    @RequestMapping(value = "/adjustDeductionsController/getAdjustEorEmployeeList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
		logger.info("AdjustDeductionsController -> getAdjustEorEmployeeList");
		List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		eorTaxEmployeeList = this.adjustDeductionsService.getAdjustEorEmployeeList(invoiceGroupId);
		return eorTaxEmployeeList;
	}
    
    @RequestMapping(value = "/adjustDeductionsController/getAdjustPostTaxDeductionList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
	public List<AdjustDeductionTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
		logger.info("AdjustDeductionsController -> getAdjustPostTaxDeductionList");
		List<AdjustDeductionTaxDto> postTaxDeductionList = new ArrayList<AdjustDeductionTaxDto>();
		postTaxDeductionList = this.adjustDeductionsService.getAdjustPostTaxDeductionList(invoiceGroupId, eorEmployeeId);
		return postTaxDeductionList;
	}
    
    @RequestMapping(value = "/adjustDeductionsController/updatePostTaxDeductions", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<AdjustDeductionTaxDto> updatePostTaxDeductions(@RequestBody InvoiceGroupDeductionTaxDto invoiceGroupDeductionTaxDto) throws Exception {
		logger.info("adjustDeductionsController -> updatePostTaxDeductions");
		List<AdjustDeductionTaxDto> deductionTaxDtoList = new ArrayList<AdjustDeductionTaxDto>();
		try {
			invoiceGroupDeductionTaxDto = encodeClass(InvoiceGroupDeductionTaxDto.class, invoiceGroupDeductionTaxDto);
			deductionTaxDtoList = this.adjustDeductionsService.updatePostTaxDeductions(invoiceGroupDeductionTaxDto.getDeductionTaxDtoList());
			// update Invoice Total amounts
			adjustTaxesService.updateInvoiceTotals(invoiceGroupDeductionTaxDto.getInvoiceGroupId(), invoiceGroupDeductionTaxDto.getDeductionTaxDtoList().get(0).getUpdateUser());			
			return deductionTaxDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setAdjustDeductionsService(AdjustDeductionsService adjustDeductionsService) {
		this.adjustDeductionsService = adjustDeductionsService;
	}    
}