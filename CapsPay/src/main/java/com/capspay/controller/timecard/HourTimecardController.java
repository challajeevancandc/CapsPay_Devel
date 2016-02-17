package com.capspay.controller.timecard;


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
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.service.timecard.HourTimecardService;

@RestController
public class HourTimecardController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(HourTimecardController.class);

	@Autowired
	HourTimecardService hourTimecardService;

	@RequestMapping(value = "/hourTimecardController/getHourTimecardHeaderDetail", method = RequestMethod.GET)
	public @ResponseBody
	TimecardHeaderDto getTimecardHeaderDetail(@RequestParam Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getTimecardHeaderDetail");
		TimecardHeaderDto timecardHeaderDto = new TimecardHeaderDto();
		try {
			timecardHeaderDto = hourTimecardService.getTimecardHeaderDetail(timecardHeaderId);
			return timecardHeaderDto;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/hourTimecardController/saveOrUpdateHourTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto saveOrUpdateHourTimecard(@RequestBody HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardController -> saveOrUpdateHourTimecard");
		try {
			hourTimecardDto = hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
			return hourTimecardDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/*@RequestMapping(value = "/hourTimecardController/getHourTimecardFromBatch", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	TimecardHeaderDto getHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception {
		logger.info("HourTimecardController -> getHourTimecardFromBatch");
		try {
			return this.hourTimecardService.getHourTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);
		} catch (Exception e) {
			throw e;
		}
	}*/
	
	@RequestMapping(value = "/hourTimecardController/recalculateFringes", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	TimecardHeaderDto recalculateFringes(Integer batchId, Integer timecardHeaderId, String userId , boolean calculateAccruals) throws Exception {
		logger.info("HourTimecardController -> recalculateFringes");
		try {
			return null;//this.hourTimecardService.recalculateFringes(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/getEmployeeDetailsBySSN", method = RequestMethod.GET)
	public @ResponseBody
	HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("HourTimecardController -> getEmployeeDetailsBySSN");
		HourTimecardDto hourTimecard = new HourTimecardDto();
		try {
			hourTimecard = this.hourTimecardService.getEmployeeDetailsBySSN(eorId, clientId, projectId, batchId, ssn, eorEmployeeId, timecardHeaderId);
			return hourTimecard;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setHourTimecardService(HourTimecardService hourTimecardService) {
		this.hourTimecardService = hourTimecardService;
	}

}
