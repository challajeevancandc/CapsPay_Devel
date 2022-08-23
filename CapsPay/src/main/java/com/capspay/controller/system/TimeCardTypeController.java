package com.capspay.controller.system;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.system.TimeCardTypeDto;
import com.capspay.service.system.TimeCardTypeService;

@RestController
public class TimeCardTypeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(TimeCardTypeController.class);
	
	@Autowired
	private TimeCardTypeService timeCardTypeService;

	@RequestMapping(value = "/timeCardTypeController/getTimeCardTypeList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<TimeCardTypeDto> getTimeCardTypeList() throws Exception {
		logger.info("TimeCardTypeController -> getTimeCardTypeList");
		return this.timeCardTypeService.getTimeCardTypeList();
	}

	public void setTimeCardTypeService(TimeCardTypeService timeCardTypeService) {
		this.timeCardTypeService = timeCardTypeService;
	}
	
}
