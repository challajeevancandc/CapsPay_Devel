package com.capspay.controller.projects;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.BatchHeaderComboDto;
import com.capspay.service.projects.BatchService;

@RestController
public class BatchController {

	private static final Logger logger = LoggerFactory.getLogger(BatchController.class);

	@Autowired
	private BatchService batchService;
	
	@RequestMapping(value = "/batchController/getBatchHeaderComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<BatchHeaderComboDto> getBatchHeaderComboList(final Integer projectId, final String batchStatus, final String batchType) {
		logger.info("BatchController -> getBatchHeaderComboList");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = this.batchService.getBatchHeaderComboList(projectId, batchStatus, batchType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchHeaderComboDtoList;
	}
	
	@RequestMapping(value = "/batchController/getBatchHeaderComboByBatchNumber", method = RequestMethod.GET)
	public @ResponseBody
	List<BatchHeaderComboDto> getBatchHeaderComboByBatchNumber(final Integer batchId, final Integer eorId, final Integer clientId) {
		logger.info("BatchController -> getBatchHeaderComboByBatchNumber");
		List<BatchHeaderComboDto> batchHeaderComboDtoList = new ArrayList<BatchHeaderComboDto>();
		try {
			batchHeaderComboDtoList = this.batchService.getBatchHeaderComboByBatchNumber(batchId, eorId, clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchHeaderComboDtoList;
	}
	
	public void setBatchService(BatchService batchService) {
		this.batchService = batchService;
	}
	
}
