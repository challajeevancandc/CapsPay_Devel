package com.capspay.controller.batch;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.batch.OccupationcodeComboDto;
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
	ResponseList<List<TimecardDto>> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser, Integer pageSize) throws Exception {
		logger.info("TimecardController -> getTimecardsList");
		Integer totalRecords = 0;
		try {
			List<TimecardDto> timecardsList = new ArrayList<TimecardDto>();
			TimecardDto timecardDto = new TimecardDto();
			timecardsList = timecardService.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder, isClientUser, pageSize);
			timecardDto = timecardsList.get(timecardsList.size() - 1);
			timecardsList.remove(timecardsList.size() - 1);
			totalRecords = timecardDto.getOffsetRecordCount();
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
	
	@RequestMapping(value = "/timecardController/deleteTimecards", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto deleteTimecards(Integer updateUser, String timecardHeaderIds) throws Exception {
		logger.info("TimecardController -> deleteTimecards");
		try {
			return this.timecardService.deleteTimecards(updateUser, timecardHeaderIds);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/saveOrUpdateProjectEmployeeDetails", method = RequestMethod.POST, headers = "Accept=application/json")
	public void saveOrUpdateProjectEmployeeDetails(Long batchId, Integer projectEmployeeId, Integer occupationId, Long timecardHeaderId, String checkMemo, Integer updateUser) throws Exception {
		logger.info("TimecardController -> saveOrUpdateProjectEmployeeDetails");
		try {
			this.timecardService.saveOrUpdateProjectEmployeeDetails(batchId, projectEmployeeId, occupationId, timecardHeaderId, checkMemo, updateUser);
		} catch (Exception e) {
			e.printStackTrace();
		}
	}
	
	@RequestMapping(value = "/timecardController/updateBatch", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	TimecardDto updateBatch(Long batchId, Integer updateUser, String batchStatus, Integer isFlagged, Integer isErrored, Integer isContainTimecards, Integer isZeroGross, String action) throws Exception {
		logger.info("TimecardController -> updateBatch");
		try {
			return timecardService.updateBatch(batchId, updateUser, batchStatus, isFlagged, isErrored, isContainTimecards, isZeroGross, action);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@RequestMapping(value = "/timecardController/getOccupationCodeList", method = RequestMethod.GET)
	public @ResponseBody
	List<OccupationcodeComboDto> getOccupationCodeList(@RequestParam Integer projectEmployeeId) throws Exception {
		logger.info("BatchFeeController -> getOccupationCodeList");
		try {
			return this.timecardService.getOccupationCodeList(projectEmployeeId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
}
