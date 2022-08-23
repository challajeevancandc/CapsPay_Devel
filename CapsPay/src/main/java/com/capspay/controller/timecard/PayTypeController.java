package com.capspay.controller.timecard;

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
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.service.timecard.PayTypeService;

@RestController
public class PayTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(PayTypeController.class);

	@Autowired
	PayTypeService payTypeService;

	@RequestMapping(value = "/payTypeController/getPayTypeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<PayTypeDto> getPayTypeSearchList(@RequestParam String searchByColumn, @RequestParam String searchByValue, @RequestParam Integer isFringeable) throws Exception {
		logger.info("PayTypeController -> getPayTypeSearchList");
		searchByColumn = escapeHtml(searchByColumn);
		searchByValue = escapeHtml(searchByValue);
		searchByValue = unescapeHtml(searchByValue);
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = payTypeService.getPayTypeSearchList(searchByColumn, searchByValue, isFringeable);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/payTypeController/getPayTypeDetailByPayType", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<PayTypeDto> getPayTypeDetailByPayType(@RequestParam String payType) throws Exception {
		logger.info("PayTypeController -> getPayTypeDetailByPayType");
		payType = escapeHtml(payType);
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = payTypeService.getPayTypeDetailByPayType(payType);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	@RequestMapping(value = "/payTypeController/getPayTypeDetailByPayTypeId", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<PayTypeDto> getPayTypeDetailByPayTypeId(@RequestParam Integer payTypeId) throws Exception {
		logger.info("PayTypeController -> getPayTypeDetailByPayTypeId");
		List<PayTypeDto> payTypeDtoList = new ArrayList<PayTypeDto>();
		try {
			payTypeDtoList = payTypeService.getPayTypeDetailByPayTypeId(payTypeId);
			return payTypeDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	
	public void setPayTypeService(PayTypeService payTypeService) {
		this.payTypeService = payTypeService;
	}

}
