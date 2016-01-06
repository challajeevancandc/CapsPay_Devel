package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.service.eor.InvoiceService;

@RestController
public class InvoiceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(InvoiceController.class);

	@Autowired
	InvoiceService invoiceService;

	@RequestMapping(value = "/invoiceController/getInvoiceList", method = RequestMethod.GET)
	@ResponseBody
	public List<PreInvoiceAuditDto> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("InvoiceController -> getInvoiceList");
		return invoiceService.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId,showActive, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit);
	}
	
	
	@RequestMapping(value = "/invoiceController/unFinalizeInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer unFinalizeInvoice(@RequestParam Integer invoiceGroupId, @RequestParam Integer userId, @RequestParam Integer procedureReturnCode, @RequestParam Integer isExecutivePay) throws Exception {
		logger.info("InvoiceController -> unFinalizeInvoice");
		return invoiceService.unFinalizeInvoice(invoiceGroupId, userId, procedureReturnCode, isExecutivePay);
	}
}
