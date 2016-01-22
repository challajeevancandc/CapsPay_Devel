package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.eor.VoidAdjustmentDto;
import com.capspay.service.eor.VoidAdjustmentService;

@RestController
public class VoidAdjustmentController {
	
	private static final Logger logger = LoggerFactory.getLogger(VoidAdjustmentController.class);
	
	@Autowired
	VoidAdjustmentService voidAdjustmentService;
	
	@RequestMapping(value = "/voidAdjustmentController/getVoidAdjustmentList", method = RequestMethod.GET)
	public @ResponseBody
	List<VoidAdjustmentDto> getVoidAdjustmentList(String ssn ,Integer eorEmployeeId ,Integer clientId ,Integer projectId ,Integer officeId ,Integer bankId ,Long invoiceGroupIdFrom ,Long invoiceGroupIdTo ,Long batchIdFrom ,Long batchIdTo ,Integer checkNumberFrom ,Integer checkNumberTo ,String payDateFrom ,String payDateTo ,Integer isReIssuechecks) throws Exception {
		logger.info("VoidAdjustmentController -> getVoidAdjustmentList");
		return this.voidAdjustmentService.getVoidAdjustmentList(ssn, eorEmployeeId, clientId, projectId, officeId, bankId, invoiceGroupIdFrom, invoiceGroupIdTo, batchIdFrom, batchIdTo, checkNumberFrom, checkNumberTo, payDateFrom, payDateTo, isReIssuechecks);
	}

}
