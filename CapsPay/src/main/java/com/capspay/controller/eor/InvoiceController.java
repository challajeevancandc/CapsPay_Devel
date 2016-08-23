package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.dto.eor.UnfinalizeInvoiceDto;
import com.capspay.service.eor.InvoiceService;
import com.capspay.utils.ResponseList;

@RestController
public class InvoiceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(InvoiceController.class);

	@Autowired
	InvoiceService invoiceService;

	@RequestMapping(value = "/invoiceController/getInvoiceList", method = RequestMethod.GET)
	@ResponseBody
	public ResponseList<List<PreInvoiceAuditDto>> getInvoiceList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, String batchType, String status, Integer showActive, Integer loginUserId, String searchStartDate, String searchEndDate, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("InvoiceController -> getInvoiceList");
		List<PreInvoiceAuditDto> invoiceList = invoiceService.getInvoiceList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize);
		Integer totalRecords = this.invoiceService.getInvoiceListCount(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, batchType, status, showActive, loginUserId, searchStartDate, searchEndDate, startIndex, pageSize);
		ResponseList<List<PreInvoiceAuditDto>> response = new ResponseList<List<PreInvoiceAuditDto>>(invoiceList, totalRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/invoiceController/unFinalizeInvoice", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<UnfinalizeInvoiceDto> unFinalizeInvoice(@RequestBody List<UnfinalizeInvoiceDto> unfinalizeInvoiceList) throws Exception {
	/*Integer unFinalizeInvoice(@RequestParam Integer invoiceGroupId, @RequestParam Integer userId, @RequestParam Integer isExecutivePay) throws Exception {*/
		logger.info("InvoiceController -> unFinalizeInvoice");
		return null;
		/*return invoiceService.unFinalizeInvoice(invoiceGroupId, userId, isExecutivePay);*/
	}
	
	@RequestMapping(value = "/invoiceController/updateInvoiceGroupOnHold", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer updateInvoiceGroupOnHold(@RequestParam String invoiceGroupIds, @RequestParam Integer isOnHold) throws Exception {
		logger.info("InvoiceController -> unFinalizeInvoice");
		return invoiceService.updateInvoiceGroupOnHold(invoiceGroupIds, isOnHold);
	}
}
