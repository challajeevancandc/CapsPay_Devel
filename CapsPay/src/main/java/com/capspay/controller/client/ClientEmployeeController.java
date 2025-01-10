package com.capspay.controller.client;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CompletableFuture;

import com.capspay.dao.common.PayrollModificationsNotifierDao;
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
import com.capspay.utils.CommonUtil;
import com.capspay.utils.ResponseList;

@RestController
public class ClientEmployeeController extends ErrorHandlingController {
	
private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeController.class);
	
	@Autowired
	private ClientEmployeeService clientEmployeeService;

	@Autowired
	PayrollModificationsNotifierDao payrollModificationsNotifierDao;
	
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
		StringBuilder filterParams = CommonUtil.getFilterParams(filter);		
		List<ClientEmployeeDto> clientEmployeeDtoList = this.clientEmployeeService.getClientEmployeeList(clientId, lastName, page, startIndex, pageSize, sortColumn, sortOrder, filterParams.toString());
		totalNumberOfRecords = this.clientEmployeeService.getTotalClientEmployees(clientId, lastName, filterParams.toString());		
		ResponseList<List<ClientEmployeeDto>> response = new ResponseList<List<ClientEmployeeDto>>(clientEmployeeDtoList, totalNumberOfRecords, true);
		return response;
	}
	
	@RequestMapping(value = "/clientEmployeeController/saveOrUpdateClientEmployee", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ClientEmployeeDto saveOrUpdateClientEmployee(@RequestBody ClientEmployeeDto clientEmployeeDto) throws Exception {
		logger.info("ClientEmployeeController -> saveOrUpdateClientEmployee");
		clientEmployeeDto = encodeClass(ClientEmployeeDto.class, clientEmployeeDto);
		String action = "Add";
		if (clientEmployeeDto.getClientEmployeeId() != null && clientEmployeeDto.getClientEmployeeId() > 0) {
			action = clientEmployeeDto.getDeleted() ==1 ?  "Delete" : "Update";
		}
		clientEmployeeDto = this.clientEmployeeService.saveOrUpdateClientEmployee(clientEmployeeDto);
		/*if (clientEmployeeDto.getUpdateCount() > 0 || "Add".equals(action) ) {
			Map<String, Object> input = new HashMap<String, Object>();
			input.put("client_employee_id", clientEmployeeDto.getClientEmployeeId().longValue());
			input.put("userId", clientEmployeeDto.getUpdateUser());
			input.put("action", action);
			CompletableFuture.runAsync(() -> {
				try {
					payrollModificationsNotifierDao.payrollModificationsNotifier(input);
				} catch (Exception e) {
					logger.error("Notifications exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
				}
			});
		}*/
		return clientEmployeeDto;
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
