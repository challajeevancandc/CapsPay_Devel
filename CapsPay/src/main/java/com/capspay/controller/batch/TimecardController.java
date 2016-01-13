package com.capspay.controller.batch;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.service.batch.TimecardService;
import com.capspay.utils.ResponseList;

@RestController
public class TimecardController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(TimecardController.class);

	@Autowired
	TimecardService timecardService;

	@RequestMapping(value = "/timecardController/getTimecardsList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<TimecardDto>> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser) throws Exception {
		logger.info("TimecardController -> getTimecardsList");
		Integer totalRecords = 0;
		try {
			List<TimecardDto> timecardsList = new ArrayList<TimecardDto>();
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser);
			totalRecords = timecardService.getTimecardsListTotal(batchId, lastName);
			ResponseList<List<TimecardDto>> responseTimecardList = new ResponseList<List<TimecardDto>>(timecardsList, totalRecords, true);
			return responseTimecardList;
		} catch (Exception e) {
			e.printStackTrace();
			return new ResponseList<List<TimecardDto>>(null, 0, false);
		}
	}
	
	@RequestMapping(value = "/timecardController/getTimecardHeaderDetails", method = RequestMethod.GET)
	public @ResponseBody
	TimecardDto getTimecardHeaderDetails(Long batchId, Integer isClientUser) throws Exception {
		logger.info("TimecardController -> getTimecardHeaderDetails");
		try {
			return timecardService.getTimecardHeaderDetails(batchId, isClientUser);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/approveBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	Integer approveBatch(Long batchId, Integer updateUser) throws Exception {
		logger.info("TimecardController -> approveBatch");
		return timecardService.approveBatch(batchId, updateUser);
	}
}
