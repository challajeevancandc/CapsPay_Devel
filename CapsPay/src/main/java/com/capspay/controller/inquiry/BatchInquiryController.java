package com.capspay.controller.inquiry;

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
import com.capspay.dto.combo.ProjectHeaderComboDto;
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
	ResponseList<BatchInquiryDto> getBatchInquiryList(Integer batchId, Integer clientId, Integer projectId, String batchStatus, String invoiceNumber, Integer officeId, Integer allInvoice, String invoiceDateFrom,
			String invoiceDateTo, Integer allDue, String dueDateFrom, String dueDateTo, Integer allTrans, String transactionDateFrom, String transactionDateTo, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("BatchInquiryController -> getBatchInquiryList");
		Integer total = 0;
		List<BatchInquiryDto> batchInquiryDtoList = batchInquiryService.getBatchInquiryList(batchId, clientId, projectId, batchStatus, invoiceNumber, officeId, allInvoice, invoiceDateFrom, invoiceDateTo, allDue, dueDateFrom, dueDateTo,
						allTrans, transactionDateFrom, transactionDateTo,  sortColumn, sortDirection, startIndex, pageSize);
		BatchInquiryDto batchInquiryDto = new BatchInquiryDto();
		if (batchInquiryDtoList.size() > 0){
		batchInquiryDto = batchInquiryDtoList.get(batchInquiryDtoList.size() - 1);
		batchInquiryDtoList.remove(batchInquiryDtoList.size() - 1);
		}
		total = batchInquiryDto.getOffsetRecordsCount();
		ResponseList<BatchInquiryDto> response = new ResponseList<BatchInquiryDto>(batchInquiryDtoList, total, batchInquiryDto, true);
		return response;
	}
	
	@RequestMapping(value = "/batchInquiryController/getProjectComboListByClientId", method = RequestMethod.GET)
	public @ResponseBody
	List<ProjectHeaderComboDto> getProjectComboListByClientId(Integer clientId) throws Exception {
		logger.info("BatchInquiryController -> getProjectComboListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDtoList = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDtoList = this.batchInquiryService.getProjectComboListByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDtoList;
	}
	
	
	
}
