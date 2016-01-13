package com.capspay.controller.batch.timecard;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.batch.HourTimecardDto;

@RestController
public class HourTimecardController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(HourTimecardController.class);

	/*@Autowired
	HourTimecardService hourTimecardService;*/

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

	/*public void setHourTimecardServiceService(HourTimecardService hourTimecardService) {
		this.hourTimecardService = hourTimecardService;
	}*/
}
