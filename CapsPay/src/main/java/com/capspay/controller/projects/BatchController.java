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

import com.capspay.service.projects.BatchService;

@RestController
public class BatchController {

	private static final Logger logger = LoggerFactory.getLogger(BatchController.class);

	@Autowired
	private BatchService batchService;
	
	@RequestMapping(value = "/batchController/getBatchComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getBatchComboList(final Long projectId, final String batchStatus, final String batchType) {
		logger.info("BatchController -> getBatchComboList");
		List<Object[]> batchList = new ArrayList<Object[]>();
		 try {
			batchList = this.batchService.getBatchList(projectId, batchStatus, batchType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchList;
	}
	
	@RequestMapping(value = "/batchController/getBatchDetailByBatchNumber", method = RequestMethod.GET)
	public @ResponseBody
	List<Object[]> getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId) {
		logger.info("BatchController -> getBatchDetailByBatchNumber");
		List<Object[]> batchDetailByBatchNumber = new ArrayList<Object[]>();
		try {
			batchDetailByBatchNumber = this.batchService.getBatchDetailByBatchNumber(batchId, eorId, clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return batchDetailByBatchNumber;
	}
	
	public void setBatchService(BatchService batchService) {
		this.batchService = batchService;
	}
	
}
