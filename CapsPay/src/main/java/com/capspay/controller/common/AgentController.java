package com.capspay.controller.common;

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
import com.capspay.dto.common.AgentDto;
import com.capspay.service.common.AgentService;
import com.capspay.utils.CommonUtil;

@RestController
public class AgentController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(VendorController.class);

	@Autowired
	AgentService agentService;

	@RequestMapping(value = "/agentController/getAgentList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody List<AgentDto> getAgentList(String param, String paramValue) throws Exception {
		logger.info("AgentController -> getAgentList");
		paramValue = escapeHtml(paramValue);
		paramValue = unescapeHtml(paramValue);
		return agentService.getAgentList(param, paramValue);
	}

	public void setAgentService(AgentService agentService) {
		this.agentService = agentService;
	}

	@RequestMapping(value = "/agentController/getAgentAddress", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody AgentDto getAgentAddress(@RequestParam("ssn") String ssn)
			throws Exception {
		logger.info("AgentController -> getAgenAddress");
		ssn = escapeHtml(ssn);
		AgentDto agntAdrss = agentService.getAgentAddress(ssn);

		if (agntAdrss != null) {
			agntAdrss.setAddress1(CommonUtil.nullCheck(agntAdrss.getAddress1()) + " "
					+ CommonUtil.nullCheck(agntAdrss.getCity()) + " " + CommonUtil.nullCheck(agntAdrss.getState()) + " "
					+ CommonUtil.nullCheck(agntAdrss.getCountry()) + " " + CommonUtil.nullCheck(agntAdrss.getZip()));
		}
		return agntAdrss;

	}
}
