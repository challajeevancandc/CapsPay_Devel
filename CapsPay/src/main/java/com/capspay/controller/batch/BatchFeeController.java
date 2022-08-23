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
import com.capspay.dto.batch.BatchFeeDto;
import com.capspay.service.batch.BatchFeeService;

@RestController
public class BatchFeeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchFeeController.class);
	
	@Autowired
	BatchFeeService batchFeeService;
	
	@RequestMapping(value = "/batchFeeController/getBatchFeeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchFeeDto> getBatchFeeList(@RequestParam Long batchId) throws Exception {
		logger.info("BatchFeeController -> getBatchFeeList");
		return batchFeeService.getBatchFeeList(batchId);
	}

	
	@RequestMapping(value = "/batchFeeController/saveOrUpdateBatchFee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchFeeDto saveOrUpdateBatchFee(@RequestBody BatchFeeDto batchFeeDto) throws Exception {
		logger.info("BatchFeeController -> saveOrUpdateBatchFee");
		batchFeeDto = encodeClass(BatchFeeDto.class, batchFeeDto);
		return batchFeeService.saveOrUpdateBatchFee(batchFeeDto);
	}
	
	public void setBatchFeeService(BatchFeeService batchFeeService) {
		this.batchFeeService = batchFeeService;
	}

}
