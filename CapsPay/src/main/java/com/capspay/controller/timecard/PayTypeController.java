package com.capspay.controller.timecard;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.timecard.PayTypeDto;

@RestController
public class PayTypeController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(PayTypeController.class);

	/*@Autowired
	HourTimecardService hourTimecardService;*/

	@RequestMapping(value = "/payTypeController/getPayTypeListBySearch", method = RequestMethod.GET)
	public @ResponseBody
	List<PayTypeDto> getPayTypeListBySearch(@RequestParam String searchByColumn, @RequestParam String searchByValue, @RequestParam Integer isFringeable) throws Exception {
		logger.info("PayTypeController -> getPayTypeListBySearch");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = null;//hourTimecardService.getHourTimecardList(batchId, contractId);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/payTypeController/getPayTypeDetailByPayType", method = RequestMethod.GET)
	public @ResponseBody
	List<PayTypeDto> getPayTypeListBySearch(@RequestParam String payType) throws Exception {
		logger.info("PayTypeController -> getPayTypeDetailByPayType");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = null;//hourTimecardService.getHourTimecardList(batchId, contractId);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/payTypeController/getPayTypeDetailByPayTypeId", method = RequestMethod.GET)
	public @ResponseBody
	List<PayTypeDto> getPayTypeDetailByPayTypeId(@RequestParam Integer payTypeId) throws Exception {
		logger.info("PayTypeController -> getPayTypeDetailByPayTypeId");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = null;//hourTimecardService.getHourTimecardList(batchId, contractId);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	
	/*public void setHourTimecardServiceService(HourTimecardService hourTimecardService) {
		this.hourTimecardService = hourTimecardService;
	}*/
}
