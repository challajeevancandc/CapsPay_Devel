package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.PreInvoiceAuditDto;
import com.capspay.service.eor.PreInvoiceAuditService;

@RestController
public class PreInvoiceAuditController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(PreInvoiceAuditController.class);
	
	@Autowired
	PreInvoiceAuditService preInvoiceAuditService; 
	
	@RequestMapping(value = "/preInvoiceAuditController/getPreInvoiceAuditList", method = RequestMethod.GET)
	@ResponseBody
	public List<PreInvoiceAuditDto> getPreInvoiceAuditList(Integer eorId, Long invoiceGroupId, Long invoiceNumber, Long batchId, Integer officeId, Integer clientId, Integer projectId, Integer loginUserId, String searchStartDate, String searchEndDate, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("PreInvoiceAuditController -> getPreInvoiceAuditList");
		return preInvoiceAuditService.getPreInvoiceAuditList(eorId, invoiceGroupId, invoiceNumber, batchId, officeId, clientId, projectId, loginUserId, searchStartDate, searchEndDate, pageOffset, pageLimit);
	}
	
}
