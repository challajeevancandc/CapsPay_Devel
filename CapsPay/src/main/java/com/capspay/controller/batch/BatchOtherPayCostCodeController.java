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
import com.capspay.dto.batch.BatchOtherPayCostCodeDto;
import com.capspay.service.batch.BatchOtherPayCostCodeService;

@RestController
public class BatchOtherPayCostCodeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchOtherPayCostCodeController.class);

	@Autowired
	BatchOtherPayCostCodeService batchOtherPayCostCodeService;

	@RequestMapping(value = "/batchOtherPayCostCodeController/getBatchOtherPayCostCodeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<BatchOtherPayCostCodeDto> getBatchOtherPayCostCodeList(@RequestParam Long batchId, @RequestParam Integer contractId) throws Exception {
		logger.info("BatchOtherPayCostCodeController -> getBatchOtherPayCostCodeList");
		List<BatchOtherPayCostCodeDto> batchOtherPayCostCodeDtoList = new ArrayList<BatchOtherPayCostCodeDto>();
		try {
			batchOtherPayCostCodeDtoList = batchOtherPayCostCodeService.getBatchOtherPayCostCodeList(batchId, contractId);
			return batchOtherPayCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/batchOtherPayCostCodeController/saveOrUpdateBatchOtherPayCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchOtherPayCostCodeDto saveOrUpdateBatchOtherPayCostCode(@RequestBody BatchOtherPayCostCodeDto batchOtherPayCostCodeDto) throws Exception {
		logger.info("BatchOtherPayCostCodeController -> saveOrUpdateBatchOtherPayCostCode");
		try {
			batchOtherPayCostCodeDto = encodeClass(BatchOtherPayCostCodeDto.class, batchOtherPayCostCodeDto);	
			batchOtherPayCostCodeDto = batchOtherPayCostCodeService.saveOrUpdateBatchOtherPayCostCode(batchOtherPayCostCodeDto);
			return batchOtherPayCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setBatchOtherPayCostCodeService(BatchOtherPayCostCodeService batchOtherPayCostCodeService) {
		this.batchOtherPayCostCodeService = batchOtherPayCostCodeService;
	}
}
