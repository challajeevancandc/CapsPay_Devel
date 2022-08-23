package com.capspay.controller.reports;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.reports.ReportManagerDto;
import com.capspay.service.reports.ReportManagerService;

@RestController
public class ReportManagerController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ReportManagerController.class);

	@Autowired
	private ReportManagerService reportManagerService;

	@RequestMapping(value = "/reportManagerController/getReportManagerList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, Integer basedOnId, String reportType, Integer programType) throws Exception {
		logger.info("ReportManagerController -> getReportManagerList");
		reportInterval = escapeHtml(reportInterval);
		searchOptional = escapeHtml(searchOptional);
		reportType = escapeHtml(reportType);
		List<ReportManagerDto> reportGroupDtos = this.reportManagerService.getReportManagerList(userId, reportInterval, searchOptional, basedOnId, reportType, programType);
		return reportGroupDtos;
	}
}
