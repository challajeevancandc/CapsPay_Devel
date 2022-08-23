package com.capspay.controller.eor;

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
import com.capspay.dto.eor.PositivePayAutomationFileDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.service.eor.PositivePayAutomationService;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class PositivePayAutomationController  extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(PositivePayAutomationController.class);
	
	@Autowired
	PositivePayAutomationService positivePayAutomationService;
	
	@Autowired
	DirectDepositAutomationService directDepositAutomationService;
	
	@RequestMapping(value = "/positivePayAutomationController/getPositivePayAutomationDataList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<PositivePayAutomationFileDto>> getPositivePayAutomationDataList(Integer bankId, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize, String filter, Integer eorId) throws Exception {
		logger.info("PositivePayAutomationController -> getPositivePayAutomationDataList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		List<PositivePayAutomationFileDto> positivePayAutomationList = positivePayAutomationService.getPositivePayAutomationDataList(bankId, startIndex, sortColumn, sortOrder, pageSize, filter, eorId);
		int totalRecords = 0;
		if (positivePayAutomationList != null && !positivePayAutomationList.isEmpty()) {
			totalRecords = positivePayAutomationList.get(0).getTotalCount();
		}
		ResponseList<List<PositivePayAutomationFileDto>> response = new ResponseList<List<PositivePayAutomationFileDto>>(positivePayAutomationList, totalRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/positivePayAutomationController/generatePositivePayFile", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public PositivePayAutomationFileDto generatePositivePayFile(@RequestBody List<PositivePayAutomationFileDto> positivePayAutomationData) throws Exception {
		PositivePayAutomationFileDto positivePayAutomationFileDto = new PositivePayAutomationFileDto(); 
		positivePayAutomationData = encodeClassList(new TypeReference<List<PositivePayAutomationFileDto>>() {}, positivePayAutomationData);
		positivePayAutomationFileDto = positivePayAutomationService.generatePositivePayFile(positivePayAutomationData);
		
		if (positivePayAutomationFileDto != null) {
			//update ps_payment
			directDepositAutomationService.updateChecksAsSentToBank(positivePayAutomationFileDto.getCheckNumbers());
		}
		return positivePayAutomationFileDto;
	}

}
