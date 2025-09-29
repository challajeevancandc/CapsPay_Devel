package com.capspay.controller.eor;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.eor.AgentMaintenanceDto;
import com.capspay.service.eor.AgentMaintenanceService;
import com.capspay.utils.ResponseList;


@RestController
public class AgentMaintenanceController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(AgentMaintenanceController.class);

	@Autowired
	AgentMaintenanceService agentMaintenanceService;

	@RequestMapping(value = "/agentMaintenanceController/getAgentMaintenanceList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	ResponseList<List<AgentMaintenanceDto>> getAgentMaintenanceList(
			@RequestParam Integer page, @RequestParam Integer startIndex,
			@RequestParam Integer pageSize, @RequestParam String sortColumn,
			@RequestParam String sortDirection, String filter) throws Exception {
		logger.info("AgentMaintenanceController -> getAgentMaintenanceList");
		try {
			sortDirection = escapeHtml(sortDirection);
			sortColumn = escapeHtml(sortColumn);
			filter = escapeHtml(filter);
			filter = unescapeHtml(filter);
			List<AgentMaintenanceDto> agentMaintenanceList = agentMaintenanceService.getAgentMaintenanceList(page, startIndex, pageSize, sortColumn, sortDirection, filter);
			Integer totalRecords = agentMaintenanceService.getTotalAgentMaintenance(filter);

			ResponseList<List<AgentMaintenanceDto>> response = new ResponseList<List<AgentMaintenanceDto>>(agentMaintenanceList, totalRecords, true);

			return response;

		} catch (Exception e) {
			throw e;
			//return new ResponseList<List<GLAccountDto>>(null, 0L, false);
		}

	}

	@RequestMapping(value = "/agentMaintenanceController/saveOrUpdateAgentMaintenance", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	AgentMaintenanceDto saveOrUpdateAgentMaintenance(@RequestBody AgentMaintenanceDto agentMaintenanceDto) throws Exception {
		logger.info("AgentMaintenanceController -> saveOrUpdateAgentMaintenance");
		try {
			agentMaintenanceDto = encodeClass(AgentMaintenanceDto.class, agentMaintenanceDto);
			agentMaintenanceDto = agentMaintenanceService.saveOrUpdateAgentMaintenance(agentMaintenanceDto);
			return agentMaintenanceDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setAgentMaintenanceService(AgentMaintenanceService agentMaintenanceService) {
		this.agentMaintenanceService = agentMaintenanceService;
	}

	@RequestMapping(value = "/agentMaintenanceController/checkEmployeeByAgentId", method = RequestMethod.POST,headers = "Accept=application/json")
	public @ResponseBody
	Integer CheckEmployeeByAgentId(@RequestParam Integer agentId) throws Exception {
		try {
			Integer count = agentMaintenanceService.checkEmployeeByAgentId(agentId);
			return count;
		} catch (Exception e) {
			throw e;
		}
	}
}
