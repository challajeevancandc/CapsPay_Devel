package com.capspay.controller.timecard;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.service.timecard.FringeService;
import com.fasterxml.jackson.core.type.TypeReference;

@RestController
public class FringeController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(FringeController.class);

	@Autowired
	FringeService fringeService;

	@RequestMapping(value = "/fringeController/getTimecardFringeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<FringeDto> getTimecardFringeList( Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes ) throws Exception {
		logger.info("FringeController -> getTimecardFringeList");
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		try {
			fringeDtoList = fringeService.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);
			return fringeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fringeController/saveOrUpdateFringes", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	List<FringeDto> saveOrUpdateFringes(@RequestBody List<FringeDto> fringeList) throws Exception {
		logger.info("FringeController -> saveOrUpdateFringes");
		try {
			
			fringeList = this.encodeClassList(new TypeReference<List<FringeDto>>() {}, fringeList) ;
			return fringeService.saveOrUpdateFringes(fringeList);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/fringeController/checkTimecardIsErrored", method = RequestMethod.GET, headers = "Accept=application/json")
	public Integer checkTimecardIsErrored(Long timecardHeaderId) {
		return fringeService.checkTimecardIsErrored(timecardHeaderId);
	}
	
	public void setFringeService(FringeService fringeService) {
		this.fringeService = fringeService;
	}
	
}
