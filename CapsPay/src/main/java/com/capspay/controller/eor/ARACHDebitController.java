package com.capspay.controller.eor;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.ARACHDebitsDto;
import com.capspay.service.eor.ARACHDebitService;

@RestController
public class ARACHDebitController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ARACHDebitController.class);

	@Autowired
	ARACHDebitService arachDebitService;

	@RequestMapping(value = "/adjustTaxesController/getARACHDebitInvoiceList", method = RequestMethod.GET)
	@ResponseBody
	public List<ARACHDebitsDto> getARACHDebitInvoiceList(Integer clientId, Integer projectId, String invoiceGroupFrom,
			String invoiceGroupTo, String invoiceNumberFrom, String invoiceNumberTo, String invoiceDateFrom,
			String invoiceDateTo, String paymentDueDateFrom, String paymentDueDateTo, String creditTerms,
			Integer isPaymentOnHold, Integer isACHDebitSpecialRequirements, Integer eorId, Long userId)
			throws Exception {
		logger.info("ARACHDebitController -> getARACHDebitInvoiceList");
		invoiceGroupFrom = escapeHtml(invoiceGroupFrom);
		invoiceGroupTo = escapeHtml(invoiceGroupTo);
		invoiceNumberFrom = escapeHtml(invoiceNumberFrom);
		invoiceNumberTo = escapeHtml(invoiceNumberTo);
		invoiceDateFrom = escapeHtml(invoiceDateFrom);
		invoiceDateTo = escapeHtml(invoiceDateTo);
		paymentDueDateFrom = escapeHtml(paymentDueDateFrom);
		paymentDueDateTo = escapeHtml(paymentDueDateTo);
		creditTerms = escapeHtml(creditTerms);
		List<ARACHDebitsDto> arachDebitInvoiceList = new ArrayList<ARACHDebitsDto>();
		arachDebitInvoiceList = this.arachDebitService.getARACHDebitInvoiceList(clientId, projectId, invoiceGroupFrom,
				invoiceGroupTo, invoiceNumberFrom, invoiceNumberTo, invoiceDateFrom, invoiceDateTo, paymentDueDateFrom,
				paymentDueDateTo, creditTerms, isPaymentOnHold, isACHDebitSpecialRequirements, eorId, userId);
		return arachDebitInvoiceList;
	}

	public void setArachDebitService(ARACHDebitService arachDebitService) {
		this.arachDebitService = arachDebitService;
	}

}
