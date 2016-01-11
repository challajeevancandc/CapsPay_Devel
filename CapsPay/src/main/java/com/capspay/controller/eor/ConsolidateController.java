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

@RestController
public class ConsolidateController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ConsolidateController.class);

	@Autowired
	ConsolidateService consolidateService;

	@RequestMapping(value = "/consolidateController/getConsolidatedBatchList", method = RequestMethod.GET)
	@ResponseBody
	public List<ConsolidateDto> getConsolidateList(final Integer eorId, final Integer clientId, final Integer officeId, final Integer projectId, final Integer clientParentId, final Integer billingPoolId, final Integer userId, String batchDueDateFrom, String batchDueDateTo, Integer pageOffset, Integer pageLimit) throws Exception {
		logger.info("ConsolidateController -> getConsolidateList");
		return consolidateService.getConsolidateList(eorId, clientId, officeId, projectId, clientParentId, billingPoolId, userId, batchDueDateFrom, batchDueDateTo, pageOffset, pageLimit);
	}
	
}
