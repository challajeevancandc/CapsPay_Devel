package com.capspay.controller.timecard;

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
import com.capspay.dto.timecard.HourTimecardDto;
import com.capspay.service.timecard.HourTimecardService;

@RestController
public class HourTimecardController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(HourTimecardController.class);

	@Autowired
	HourTimecardService hourTimecardService;

	@RequestMapping(value = "/hourTimecardController/getHourTimecardList", method = RequestMethod.GET)
	public @ResponseBody
	List<HourTimecardDto> getHourTimecardList(@RequestParam Long batchId, @RequestParam Integer contractId) throws Exception {
		logger.info("HourTimecardController -> getHourTimecardList");
		List<HourTimecardDto> hourTimecardDtoList = new ArrayList<HourTimecardDto>();
		try {
			hourTimecardDtoList = null;//hourTimecardService.getHourTimecardList(batchId, contractId);
			return hourTimecardDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	@RequestMapping(value = "/hourTimecardController/saveOrUpdateHourTimecard", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto saveOrUpdateHourTimecard(@RequestBody HourTimecardDto hourTimecardDto) throws Exception {
		logger.info("HourTimecardController -> saveOrUpdateHourTimecard");
		try {
			hourTimecardDto = null;//hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
			return hourTimecardDto;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/hourTimecardController/fetchHourTimecardFromBatch", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody
	HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception {
		logger.info("HourTimecardController -> fetchHourTimecardFromBatch");
		try {
//			HourTimecardDto hourTimecardDto = new HourTimecardDto();
			
			/*//Type is either first, prev, next, last
			String sign = ">"; //Default for next
			String orderBy = "ASC"; //Default for next
			if("prev".equals(type)) {
				sign = "<";
				orderBy = "DESC";
			}
			else if("first".equals(type)) {
				sign = "<";
			}
			else if("last".equals(type)) {
				sign = ">";
				orderBy = "DESC";
			}
			Map<String,Object> params = new HashMap<String, Object>();
			params.put("batchId",batchId);
			params.put("timecardHeaderId",timecardHeaderId);
			params.put("lastName",lastName);
			params.put("firstName",firstName);
			params.put("ssn",ssn);
			params.put("startOfWeek",startOfWeek);
			params.put("sign",sign);
			params.put("orderBy",orderBy);
			//hourTimecardDto = null;//hourTimecardService.saveOrUpdateHourTimecard(hourTimecardDto);
			if(hourTimecardDto.getHourTimecardGrossList().size() > 0) {
				hourTimecardDto.setMessage("");
			} else {
				hourTimecardDto.setMessage("No more rows in the batch.");
			}
			return hourTimecardDto;*/
			return this.hourTimecardService.fetchHourTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);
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
