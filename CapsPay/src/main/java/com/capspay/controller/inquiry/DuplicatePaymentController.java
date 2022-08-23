package com.capspay.controller.inquiry;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.inquiry.DuplicatePaymentDto;
import com.capspay.service.inquiry.DuplicatePaymentService;
import com.capspay.utils.ResponseList;

@RestController
public class DuplicatePaymentController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(DuplicatePaymentController.class);
	
	@Autowired
	private DuplicatePaymentService duplicatePaymentService;
	
	@RequestMapping(value = "/duplicatePaymentController/getDuplicatePaymentList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody ResponseList<List<DuplicatePaymentDto>> getDuplicatePaymentList(Integer clientId, Integer projectId, Long batchId, Integer isCheckPaymentType, Integer isShowAllBatches, Integer isCheckPerformanceType, Integer isCheckCostCode, Integer isCheckCpjn, Integer isShowAllProjects, String workStartDateFrom, String workStartDateTo, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("DuplicatePaymentController -> getDuplicatePaymentList");
		workStartDateFrom =  escapeHtml(workStartDateFrom);
		workStartDateTo =  escapeHtml(workStartDateTo); 
		sortColumn =  escapeHtml(sortColumn); 
		sortOrder =  escapeHtml(sortOrder);
		filter = escapeHtml(filter);
		DuplicatePaymentDto duplicatePaymentDto = new DuplicatePaymentDto();
		Integer totalRecords = 0;
		List<DuplicatePaymentDto> duplicatePaymentList = this.duplicatePaymentService.getDuplicatePaymentList(clientId, projectId, batchId, isCheckPaymentType, isShowAllBatches, isCheckPerformanceType, isCheckCostCode, isCheckCpjn, isShowAllProjects, workStartDateFrom, workStartDateTo, startIndex, pageSize, sortColumn, sortOrder, filter);
		duplicatePaymentDto = duplicatePaymentList.get(duplicatePaymentList.size() - 1);
		duplicatePaymentList.remove(duplicatePaymentList.size() - 1);
		totalRecords = duplicatePaymentDto.getTotalCount();
		ResponseList<List<DuplicatePaymentDto>> responseDuplicatePaymentList = new ResponseList<List<DuplicatePaymentDto>>(duplicatePaymentList, totalRecords, true);
		return responseDuplicatePaymentList;
	}

	public void setDuplicatePaymentService(DuplicatePaymentService duplicatePaymentService) {
		this.duplicatePaymentService = duplicatePaymentService;
	}

}
