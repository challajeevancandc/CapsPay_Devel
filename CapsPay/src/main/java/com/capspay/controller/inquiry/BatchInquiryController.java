package com.capspay.controller.inquiry;

import java.math.BigDecimal;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.inquiry.BatchInquiryDto;
import com.capspay.service.inquiry.BatchInquiryService;
import com.capspay.utils.ResponseList;

@RestController
public class BatchInquiryController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(BatchInquiryController.class);
	
	@Autowired
	BatchInquiryService batchInquiryService; 
	
	@RequestMapping(value = "/batchInquiryController/getBatchInquiryList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<BatchInquiryDto>> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueStringFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("BatchInquiryController -> getBatchInquiryList");
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueStringFrom, dueDateTo, allTrans, transactionDateFrom, transactionDateTo, startIndex, pageSize);		
		BatchInquiryDto batchInquiryDto=new BatchInquiryDto();
		batchInquiryDto=batchInquiryDtoList.get(batchInquiryDtoList.size()-1);
		BigDecimal invoiceTotal, prTotal;
		invoiceTotal = new BigDecimal(batchInquiryDto.getInvoiceTotal());
		prTotal = new BigDecimal(batchInquiryDto.getPrTotal());
		batchInquiryDtoList.remove(batchInquiryDtoList.size()-1);
		ResponseList<List<BatchInquiryDto>> response = new ResponseList<List<BatchInquiryDto>>(batchInquiryDtoList,Integer.parseInt(batchInquiryDto.getOffsetRecordsCount()),invoiceTotal,prTotal,true);
		return response;
	}
}
