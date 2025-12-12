package com.capspay.controller.eor;

import java.util.List;

import com.capspay.dto.eor.BatchUpdateRequest;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.ConsolidateDto;
import com.capspay.service.eor.ConsolidateService;
import com.capspay.utils.ResponseList;

@RestController
public class ConsolidateController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateController.class);

	@Autowired
	ConsolidateService consolidateService;

	@RequestMapping(value = "/consolidateController/getConsolidatedBatchList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public ResponseList<List<ConsolidateDto>> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize) throws Exception {
		logger.info("ConsolidateController -> getConsolidateList");
		batchDueDateFrom = escapeHtml(batchDueDateFrom);
		batchDueDateTo = escapeHtml(batchDueDateTo);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		ConsolidateDto consolidateDto = new ConsolidateDto();
		Integer totalRecords = 0;
		List<ConsolidateDto> consolidateDtoList = consolidateService.getConsolidateList(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, startIndex, sortColumn, sortOrder, pageSize);
		consolidateDto = consolidateDtoList.get(consolidateDtoList.size() - 1);
		consolidateDtoList.remove(consolidateDtoList.size() - 1);
		totalRecords = consolidateDto.getOffsetRecordCount();
		ResponseList<List<ConsolidateDto>> responseList = new ResponseList<List<ConsolidateDto>>(consolidateDtoList, totalRecords, true);
		return responseList;
	}

	@RequestMapping(value = "/consolidateController/updateCheckPrintDates", method = RequestMethod.POST,headers = "Accept=application/json")
	@ResponseBody
	public void updateCheckPrintDates(@RequestBody BatchUpdateRequest batchUpdateRequest) throws Exception {
		logger.info("ConsolidateController -> updateCheckPrintDates");
		//batchId = escapeHtml(batchId);
		String checkPrintDate = batchUpdateRequest.checkPrintDate;
		List<String> batchIds = batchUpdateRequest.batchIds;
		consolidateService.updateCheckPrintDates(batchIds, checkPrintDate);
	}
}
