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
import com.capspay.dto.batch.BatchGrossCostCodeDto;
import com.capspay.service.batch.BatchGrossCostCodeService;

@RestController
public class BatchGrossCostCodeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(BatchGrossCostCodeController.class);

	@Autowired
	BatchGrossCostCodeService batchGrossCostCodeService;

	@RequestMapping(value = "/batchGrossCostCodeController/getBatchGrossCostCodeList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	List<BatchGrossCostCodeDto> getBatchGrossCostCodeList(@RequestParam Long batchId) throws Exception {
		logger.info("BatchGrossCostCodeController -> getBatchGrossCostCodeList");
		List<BatchGrossCostCodeDto> batchGrossCostCodeDtoList = new ArrayList<BatchGrossCostCodeDto>();
		try {
			batchGrossCostCodeDtoList = batchGrossCostCodeService.getBatchGrossCostCodeList(batchId);
			return batchGrossCostCodeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/batchGrossCostCodeController/saveOrUpdateBatchGrossCostCode", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	BatchGrossCostCodeDto saveOrUpdateBatchGrossCostCode(@RequestBody BatchGrossCostCodeDto batchGrossCostCodeDto) throws Exception {
		logger.info("BatchGrossCostCodeController -> saveOrUpdateBatchGrossCostCode");
		try {
			batchGrossCostCodeDto = encodeClass(BatchGrossCostCodeDto.class, batchGrossCostCodeDto);
			batchGrossCostCodeDto = batchGrossCostCodeService.saveOrUpdateBatchGrossCostCode(batchGrossCostCodeDto);
			return batchGrossCostCodeDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setBatchGrossCostCodeService(BatchGrossCostCodeService batchGrossCostCodeService) {
		this.batchGrossCostCodeService = batchGrossCostCodeService;
	}
}
