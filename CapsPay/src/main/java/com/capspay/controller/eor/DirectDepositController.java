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
import com.capspay.dto.eor.DirectDepositDto;
import com.capspay.service.eor.DirectDepositService;
import com.capspay.utils.ResponseList;

@RestController
public class DirectDepositController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(DirectDepositController.class);

	@Autowired
	DirectDepositService directDepositService;

	@RequestMapping(value = "/directDepositController/getDirectDepositList", method = RequestMethod.GET)
	@ResponseBody
	public ResponseList<List<DirectDepositDto>> getDirectDepositList(Integer bankId, Integer startIndex, String sortColumn, String sortOrder, Integer pageSize) throws Exception {
		logger.info("DirectDepositController -> getDirectDepositList - START");
		List<DirectDepositDto> directDepositList = directDepositService.getDirectDepositList(bankId, startIndex, sortColumn, sortOrder, pageSize);
		int totalRecords = 0;
		if (directDepositList != null && !directDepositList.isEmpty()) {
			totalRecords = directDepositList.get(0).getTotalCount();
		}
		ResponseList<List<DirectDepositDto>> response = new ResponseList<List<DirectDepositDto>>(directDepositList, totalRecords, true);
		logger.info("DirectDepositController -> getDirectDepositList - END");
		return response;
	}
	
}
