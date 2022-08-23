package com.capspay.controller.batch;

import java.util.ArrayList;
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
import com.capspay.dto.batch.BatchExpenseCostCodeDto;
import com.capspay.service.batch.BatchExpenseCostCodeService;

@RestController
public class BatchExpenseCostCodeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchExpenseCostCodeController.class);

	@Autowired
	BatchExpenseCostCodeService batchExpenseCostCodeService;

	@RequestMapping(value = "/batchExpenseCostCodeController/getBatchExpenseCostCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchExpenseCostCodeDto> getBatchExpenseCostCodeList(@RequestParam Long batchId, @RequestParam Integer contractId) throws Exception {
		logger.info("BatchExpenseCostCodeController -> getBatchExpenseCostCodeList");
		List<BatchExpenseCostCodeDto> batchExpenseCostCodeDtoList = new ArrayList<BatchExpenseCostCodeDto>();
		try {
			batchExpenseCostCodeDtoList = batchExpenseCostCodeService.getBatchExpenseCostCodeList(batchId, contractId);
			return batchExpenseCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/batchExpenseCostCodeController/saveOrUpdateBatchExpenseCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchExpenseCostCodeDto saveOrUpdateBatchExpenseCostCode(@RequestBody BatchExpenseCostCodeDto batchExpenseCostCodeDto) throws Exception {
		logger.info("BatchExpenseCostCodeController -> saveOrUpdateBatchExpenseCostCode");
		try {
			batchExpenseCostCodeDto = encodeClass(BatchExpenseCostCodeDto.class, batchExpenseCostCodeDto);
			batchExpenseCostCodeDto = batchExpenseCostCodeService.saveOrUpdateBatchExpenseCostCode(batchExpenseCostCodeDto);
			return batchExpenseCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setBatchExpenseCostCodeService(BatchExpenseCostCodeService batchExpenseCostCodeService) {
		this.batchExpenseCostCodeService = batchExpenseCostCodeService;
	}
}
