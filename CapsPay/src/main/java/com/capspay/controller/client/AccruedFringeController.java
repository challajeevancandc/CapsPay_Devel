package com.capspay.controller.client;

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
import com.capspay.dto.client.AccruedFringeDto;
import com.capspay.service.client.AccruedFringeService;

@RestController
public class AccruedFringeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(AccruedFringeController.class);

	@Autowired
	AccruedFringeService accruedFringeService;

	@RequestMapping(value = "/accruedFringeController/getAccruedFringeList", method = RequestMethod.GET)
	public @ResponseBody
	List<AccruedFringeDto> getAccruedFringeList(@RequestParam Integer eorId, @RequestParam Integer clientId, @RequestParam Integer fringeTypeId, @RequestParam Integer isPending) throws Exception {
		logger.info("AccruedFringeController -> getAccruedFringeList");
		List<AccruedFringeDto> accruedFringeDtoList = new ArrayList<AccruedFringeDto>();
		accruedFringeDtoList = accruedFringeService.getAccruedFringeList(eorId, clientId, fringeTypeId, isPending);
		return accruedFringeDtoList;
	}

	public void setAccruedFringeService(AccruedFringeService accruedFringeService) {
		this.accruedFringeService = accruedFringeService;
	}

}
