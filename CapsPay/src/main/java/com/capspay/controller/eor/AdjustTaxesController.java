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
import com.capspay.dto.eor.EorTaxDto;
import com.capspay.dto.eor.InvoiceGroupTaxDto;
import com.capspay.service.eor.AdjustTaxesService;

@RestController
public class AdjustTaxesController extends ErrorHandlingController {

    private static final Logger logger = LoggerFactory.getLogger(AdjustTaxesController.class);
    
    @Autowired
    AdjustTaxesService adjustTaxesService;
    
    @RequestMapping(value = "/adjustTaxesController/getAdjustEorEmployeeList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
	public List<AdjustBillingEmployeeComboDto> getAdjustEorEmployeeList(Long invoiceGroupId) throws Exception {
		logger.info("AdjustBillingController -> getAdjustEorEmployeeList");
		List<AdjustBillingEmployeeComboDto> eorTaxEmployeeList = new ArrayList<AdjustBillingEmployeeComboDto>();
		eorTaxEmployeeList = this.adjustTaxesService.getAdjustEorEmployeeList(invoiceGroupId);
		return eorTaxEmployeeList;
	}
    
    @RequestMapping(value = "/adjustTaxesController/getAdjustEorTaxList", method = RequestMethod.GET, headers = "Accept=application/json")
    @ResponseBody
	public List<EorTaxDto> getAdjustEorTaxList(Long invoiceGroupId, Long eorEmployeeId) throws Exception {
		logger.info("AdjustBillingController -> getAdjustEorTaxList");
		List<EorTaxDto> eorTaxList = new ArrayList<EorTaxDto>();
		eorTaxList = this.adjustTaxesService.getAdjustEorTaxList(invoiceGroupId, eorEmployeeId);
		return eorTaxList;
	}
    
	@RequestMapping(value = "/adjustTaxesController/updateEorTaxes", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<EorTaxDto> updateEorTaxes(@RequestBody InvoiceGroupTaxDto invoiceGroupTaxDto) throws Exception {
		logger.info("adjustTaxesController -> updateEorTaxes");
		List<EorTaxDto> eorTaxDtoList = new ArrayList<EorTaxDto>();
		try {
			invoiceGroupTaxDto = encodeClass(InvoiceGroupTaxDto.class, invoiceGroupTaxDto);
			eorTaxDtoList = this.adjustTaxesService.updateEorTaxes(invoiceGroupTaxDto.getEorTaxDtoList());
			// update Invoice Total amounts
			adjustTaxesService.updateInvoiceTotals(invoiceGroupTaxDto.getInvoiceGroupId(), invoiceGroupTaxDto.getEorTaxDtoList().get(0).getUpdateUser());
			
			return eorTaxDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
    public void setAdjustTaxesService(AdjustTaxesService adjustTaxesService) {
        this.adjustTaxesService = adjustTaxesService;
    }
    
}
