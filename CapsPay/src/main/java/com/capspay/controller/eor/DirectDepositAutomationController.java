package com.capspay.controller.eor;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.DirectDepositAutomationDto;
import com.capspay.service.eor.DirectDepositAutomationService;
import com.capspay.utils.ResponseList;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class DirectDepositAutomationController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositAutomationController.class);

	@Autowired
	DirectDepositAutomationService directDepositAutomationService;

	@RequestMapping(value = "/directDepositAutomationController/getDirectDepositAutomationList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<DirectDepositAutomationDto>> getDirectDepositAutomationList(Integer bankId, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize, String filter, Integer eorId) throws Exception {
		logger.info("DirectDepositAutomationController -> getDirectDepositAutomationList");
		sortOrder = escapeHtml(sortOrder);
		sortColumn = escapeHtml(sortColumn);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		List<DirectDepositAutomationDto> directDepositAutomationList = directDepositAutomationService.getDirectDepositAutomationList(bankId, startIndex, sortColumn, sortOrder, pageSize, filter, eorId);
		int totalRecords = 0;
		if (directDepositAutomationList != null && !directDepositAutomationList.isEmpty()) {
			totalRecords = directDepositAutomationList.get(0).getTotalCount();
		}
		ResponseList<List<DirectDepositAutomationDto>> response = new ResponseList<List<DirectDepositAutomationDto>>(directDepositAutomationList, totalRecords, true);
		return response;
	}
	
	
	@RequestMapping(value = "/directDepositAutomationController/generateDDFile", method = RequestMethod.POST, headers = "Accept=application/json")
	@ResponseBody
	public List<DirectDepositAutomationDto> generateDDFile(@RequestBody List<DirectDepositAutomationDto> directDepositData) throws Exception {
		DirectDepositAutomationDto directDepositAutomationDto = new DirectDepositAutomationDto();
		List<DirectDepositAutomationDto> directDepositAutomationDtoList = new ArrayList<DirectDepositAutomationDto>();
		Map<String, List<DirectDepositAutomationDto>> splitMapByEffectiveDate = new HashMap<>();
		directDepositData = encodeClassList(new TypeReference<List<DirectDepositAutomationDto>>() {} , directDepositData);
		int batchNumber = 0;
		int bankId = 0;
		batchNumber = directDepositAutomationService.getLatestBatchNumber();
		bankId = directDepositData.get(0).getBankId();
		directDepositData.get(0).setBatchNumber(batchNumber);
		List<DirectDepositAutomationDto> updatedSplitList = null;

		for (DirectDepositAutomationDto ddDto : directDepositData) {
			if (splitMapByEffectiveDate.containsKey(ddDto.getDdEffectiveDate())) {
				updatedSplitList = splitMapByEffectiveDate.get(ddDto.getDdEffectiveDate());
			} else {
				updatedSplitList = new ArrayList<>();
			}
			updatedSplitList.add(ddDto);
			splitMapByEffectiveDate.put(ddDto.getDdEffectiveDate(), updatedSplitList);

		}

		for (Entry<String, List<DirectDepositAutomationDto>> entry : splitMapByEffectiveDate.entrySet()) {
				directDepositAutomationDto = directDepositAutomationService.generateDDFile(entry.getValue());
				if (directDepositAutomationDto != null) {
					// update aa_bank
					directDepositAutomationService.updateBatchNumberForBank(batchNumber, bankId);

					// update ps_payment
					directDepositAutomationService.updateChecksAsSentToBank(directDepositAutomationDto.getCheckNumbers());
				}
				directDepositAutomationDtoList.add(directDepositAutomationDto);
				Thread.sleep(2000);
			}
		return directDepositAutomationDtoList;
	}
	
}
