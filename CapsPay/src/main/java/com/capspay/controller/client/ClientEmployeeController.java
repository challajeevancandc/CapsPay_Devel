package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.List;

import org.json.simple.JSONArray;
import org.json.simple.JSONObject;
import org.json.simple.parser.JSONParser;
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
import com.capspay.dto.combo.EorClientEmployeeDto;
import com.capspay.service.client.ClientEmployeeService;
import com.capspay.utils.ResponseList;

@RestController
public class ClientEmployeeController extends ErrorHandlingController {
	
private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeController.class);
	
	@Autowired
	private ClientEmployeeService clientEmployeeService;
	
	Integer totalNumberOfRecords = 0;
	
	@RequestMapping(value = "/clientEmployeeController/getClientEmployeeList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<ClientEmployeeDto>> getClientEmployeeList(final Integer clientId, String lastName, final Integer page, final Integer startIndex, final Integer pageSize, String sortColumn, String sortOrder, String filter) throws Exception {
		logger.info("ClientEmployeeController -> getClientEmployeeList");
		lastName = escapeHtml(lastName);
		sortColumn = escapeHtml(sortColumn);
		sortOrder = escapeHtml(sortOrder);
		filter = escapeHtml(filter);
		filter = unescapeHtml(filter);
		if (filter != null && !filter.isEmpty()) {
			JSONParser parser = new JSONParser();
			JSONArray filterParam = (JSONArray) parser.parse(filter);
			JSONObject object = (JSONObject) filterParam.get(0);
			if (object.get("value") != null && "lastName".equals(object.get("property").toString())) {
				filter = "AND t1.last_name LIKE '%" + object.get("value").toString() + "%'";
			} else {
				filter = null;
			}
		}
		List<ClientEmployeeDto> clientEmployeeDtoList = this.clientEmployeeService.getClientEmployeeList(clientId, lastName, page, startIndex, pageSize, sortColumn, sortOrder, filter);
		totalNumberOfRecords = this.clientEmployeeService.getTotalClientEmployees(clientId, lastName, filter);		
		ResponseList<List<ClientEmployeeDto>> response = new ResponseList<List<ClientEmployeeDto>>(clientEmployeeDtoList, totalNumberOfRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/clientEmployeeController/saveOrUpdateClientEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientEmployeeDto saveOrUpdateClientEmployee(@RequestBody ClientEmployeeDto clientEmployeeDto) throws Exception {
		logger.info("ClientEmployeeController -> saveOrUpdateClientEmployee");
		clientEmployeeDto = encodeClass(ClientEmployeeDto.class, clientEmployeeDto);
		return this.clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto);
	}

	@RequestMapping(value = "/clientEmployeeController/getClientEmployeeSearchList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<EorClientEmployeeDto> getClientEmployeeSearchList (Integer clientId, Integer projectId, String lastName, String firstName, String sscn, Integer eorId) throws Exception {
		logger.info("ClientEmployeeController -> getClientEmployeeSearchList");
		List<EorClientEmployeeDto> clientEmployeeSearchList = new ArrayList<EorClientEmployeeDto>();
		try {
			lastName = escapeHtml(lastName);
			firstName = escapeHtml(firstName);
			sscn = escapeHtml(sscn);
			clientEmployeeSearchList = this.clientEmployeeService.getClientEmployeeSearchList(clientId, projectId, lastName, firstName, sscn, eorId);
			return clientEmployeeSearchList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientEmployeeService(ClientEmployeeService clientEmployeeService) {
		this.clientEmployeeService = clientEmployeeService;
	}

}
