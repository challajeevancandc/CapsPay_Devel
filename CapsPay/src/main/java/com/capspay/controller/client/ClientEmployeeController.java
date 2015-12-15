package com.capspay.controller.client;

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
import com.capspay.dto.client.ClientEmployeeDto;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.utils.ResponseList;

@RestController
public class ClientEmployeeController extends ErrorHandlingController {
	
private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeController.class);
	
	@Autowired
	private ClientEmployeeService clientEmployeeService;
	
	Integer totalNumberOfRecords = 0;
	
	@RequestMapping(value = "/clientEmployeeController/getClientEmployeeList", method = RequestMethod.GET)
	public @ResponseBody
	ResponseList<List<ClientEmployeeDto>> getClientEmployeeList(final Integer clientId, final String lastName, final Integer page, final Integer startIndex, final Integer pageSize, final String sortColumn, final String sortOrder, final String filterParam) throws Exception {
		logger.info("ClientEmployeeController -> getClientEmployeeList");
		List<ClientEmployeeDto> clientEmployeeDtoList = this.clientEmployeeService.getClientEmployeeList(clientId, lastName, page, startIndex, pageSize, sortColumn, sortOrder, filterParam);
		totalNumberOfRecords = this.clientEmployeeService.getTotalClientEmployees(clientId, lastName);		
		ResponseList<List<ClientEmployeeDto>> response = new ResponseList<List<ClientEmployeeDto>>(clientEmployeeDtoList, totalNumberOfRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/clientEmployeeController/saveOrUpdateClientEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientEmployeeDto saveOrUpdateClientEmployee(@RequestBody ClientEmployeeDto clientEmployeeDto) throws Exception {
		logger.info("ClientEmployeeController -> saveOrUpdateClientEmployee");
		return this.clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto);
	}

	@RequestMapping(value = "/clientEmployeeController/getClientEmployeeSearchList", method = RequestMethod.GET)
	public @ResponseBody
	List<ClientEmployeeDto> getClientEmployeeSearchList (Integer clientId, Integer projectId, String lastName, String firstName, String ssn) throws Exception {
		logger.info("ClientEmployeeController -> getClientEmployeeSearchList");
		List<ClientEmployeeDto> clientEmployeeSearchList = new ArrayList<ClientEmployeeDto>();
		try {
			clientEmployeeSearchList = this.clientEmployeeService.getClientEmployeeSearchList(clientId, projectId, lastName, firstName, ssn);
			return clientEmployeeSearchList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientEmployeeService(ClientEmployeeService clientEmployeeService) {
		this.clientEmployeeService = clientEmployeeService;
	}

}
