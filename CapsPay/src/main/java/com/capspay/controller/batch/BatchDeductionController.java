package com.capspay.controller.batch;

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
import com.capspay.dto.batch.BatchDeductionDto;
import com.capspay.dto.setup.DeductionTypeDto;
import com.capspay.service.batch.BatchDeductionService;

@RestController
public class BatchDeductionController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BatchDeductionController.class);

	@Autowired
	private BatchDeductionService batchDeductionService;

	@RequestMapping(value = "/batchDeductionController/getDeductionTypeComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<DeductionTypeDto> getDeductionTypeComboList(String lookup,Integer isUnionDeduction, Integer isAllowForBatch, Integer isAllowForTc, Integer isRestrictToClient) throws Exception {
		logger.info("BatchDeductionController -> getDeductionTypeComboList");
		lookup = escapeHtml(lookup);
		return this.batchDeductionService.getDeductionTypeComboList(lookup, isUnionDeduction, isAllowForBatch, isAllowForTc, isRestrictToClient);
	}
	
	@RequestMapping(value = "/batchDeductionController/getBatchDeductionList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchDeductionDto> getBatchDeductionList(@RequestParam Long batchId) throws Exception {
		logger.info("BatchDeductionController -> getBatchDeductionList");
		return this.batchDeductionService.getBatchDeductionList(batchId);
	}
	
	@RequestMapping(value = "/batchDeductionController/saveOrUpdateBatchDeduction", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchDeductionDto saveOrUpdateBatchDeduction(@RequestBody BatchDeductionDto batchDeductionDto) throws Exception {
		logger.info("BatchDeductionController -> saveOrUpdateBatchDeduction");
		batchDeductionDto = encodeClass(BatchDeductionDto.class, batchDeductionDto);
		return this.batchDeductionService.saveOrUpdateBatchDeduction(batchDeductionDto);
	}
	
	@RequestMapping(value = "/batchDeductionController/getBatchStatusById", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	String getBatchStatusById(@RequestParam Long batchId) throws Exception {
		logger.info("BatchDeductionController -> getBatchStatusById");
		String batchStatus = this.batchDeductionService.getBatchStatusById(batchId);
		return batchStatus;
	}

	public void setBatchDeductionService(BatchDeductionService batchDeductionService) {
		this.batchDeductionService = batchDeductionService;
	}

}
