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
import com.capspay.dto.eor.ConsolidateDto;
import com.capspay.service.eor.ConsolidateService;
import com.capspay.utils.ResponseList;

@RestController
public class ConsolidateController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateController.class);

	@Autowired
	ConsolidateService consolidateService;

	@RequestMapping(value = "/consolidateController/getConsolidatedBatchList", method = RequestMethod.GET)
	@ResponseBody
	public ResponseList<List<ConsolidateDto>> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("ConsolidateController -> getConsolidateList");
		List<ConsolidateDto> consolidateDtoList = consolidateService.getConsolidateList(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, startIndex, pageSize);
		Integer totalRecords = this.consolidateService.getConsolidateListCount(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, startIndex, pageSize);
		ResponseList<List<ConsolidateDto>> response = new ResponseList<List<ConsolidateDto>>(consolidateDtoList, totalRecords, true);
		return response;
	}
	
}
