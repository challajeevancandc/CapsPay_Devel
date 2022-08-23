package com.capspay.controller.client;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.client.AccruedFringeDto;
import com.capspay.service.client.AccruedFringeService;
import com.capspay.utils.ResponseList;

@RestController
public class AccruedFringeController extends ErrorHandlingController {
	
	private static final Logger logger = LoggerFactory.getLogger(AccruedFringeController.class);

	@Autowired
	AccruedFringeService accruedFringeService;

	@RequestMapping(value = "/accruedFringeController/getAccruedFringeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<AccruedFringeDto> getAccruedFringeList(Integer eorId, Integer clientId,  Integer showAllClients,  Integer fringeTypeId,  Integer showPendingBatches, String filter, String sortColumn, String sortDirection, Integer startIndex, Integer pageSize) throws Exception {
		logger.info("AccruedFringeController -> getAccruedFringeList");
		List<AccruedFringeDto> accruedFringeDtoList = null;
		filter = escapeHtml(filter);
		sortColumn = escapeHtml(sortColumn);
		sortDirection =  escapeHtml(sortDirection);
		accruedFringeDtoList = accruedFringeService.getAccruedFringeList(eorId, clientId, showAllClients, fringeTypeId, showPendingBatches, filter, sortColumn, sortDirection, startIndex, pageSize);
		AccruedFringeDto accruedFringeDto = new AccruedFringeDto();
		accruedFringeDto = accruedFringeDtoList.get(accruedFringeDtoList.size() - 1);
		accruedFringeDtoList.remove(accruedFringeDtoList.size() - 1);
		ResponseList<AccruedFringeDto> response = new ResponseList<AccruedFringeDto>(accruedFringeDtoList, accruedFringeDto.getTotal(), accruedFringeDto, true);
		return response;
	}

	public void setAccruedFringeService(AccruedFringeService accruedFringeService) {
		this.accruedFringeService = accruedFringeService;
	}

}
