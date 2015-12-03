package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.utils.ResponseList;

@RestController
public class ClientEmployeeController extends ErrorHandlingController {
	
private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeController.class);
	
	@Autowired
	private ClientEmployeeService clientEmployeeService;
	
	Long totalNumberOfRecords = 0L;
	
	@RequestMapping(value = "/clientEmployeeController/getClientEmployeeList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<ClientEmployeeDto>> getClientEmployeeList(final Long clientId, final Integer page, final Integer startIndex, final Integer pageSize, final String sortColumn, final String sortOrder, final String filterParam) throws Exception {
		logger.info("ClientEmployeeController -> getClientEmployeeList");
		List<ClientEmployeeDto> clientEmployeeDtoList = this.clientEmployeeService.getClientEmployeeList(clientId, page, startIndex, pageSize, sortColumn, sortOrder, filterParam);
		totalNumberOfRecords = this.clientEmployeeService.getTotalClientEmployees(clientId);		
		ResponseList<List<ClientEmployeeDto>> response = new ResponseList<List<ClientEmployeeDto>>(clientEmployeeDtoList, totalNumberOfRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/clientEmployeeController/saveOrUpdateClientEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientEmployeeDto saveOrUpdateClientEmployee(@RequestBody ClientEmployeeDto clientEmployeeDto) throws Exception {
		logger.info("ClientEmployeeController -> saveOrUpdateClientEmployee");
		return this.clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto);
	}

	public void setClientEmployeeService(ClientEmployeeService clientEmployeeService) {
		this.clientEmployeeService = clientEmployeeService;
	}

}
