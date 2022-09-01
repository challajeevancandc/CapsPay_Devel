package com.capspay.controller.reports;

import java.util.ArrayList;
import java.util.List;

import javax.servlet.http.HttpServletRequest;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.controller.ErrorHandlingController;
import com.capspay.dto.reports.ReportManagerDto;
import com.capspay.dto.security.UserDto;
import com.capspay.service.reports.ReportManagerService;
import com.capspay.utils.ApplicationConstants;

@RestController
public class ReportManagerController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ReportManagerController.class);

	@Autowired
	private ReportManagerService reportManagerService;

	@RequestMapping(value = "/reportManagerController/getReportManagerList", method = RequestMethod.GET,headers = "Accept=application/json")
	@ResponseBody
	public List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, Integer basedOnId, String reportType, Integer programType,HttpServletRequest request) throws Exception {
		logger.info("ReportManagerController -> getReportManagerList");
		 UserDto userDto = (UserDto)request.getSession().getAttribute(ApplicationConstants.USER_INFO);
		 Integer loggedInUserId=userDto.getSecurityUserId();
		 List<ReportManagerDto> reportGroupDtos = new ArrayList<ReportManagerDto>();
		 if(!loggedInUserId.equals(userId))
		 {
			 return reportGroupDtos;
		 }
		reportInterval = escapeHtml(reportInterval);
		searchOptional = escapeHtml(searchOptional);
		reportType = escapeHtml(reportType);
		reportGroupDtos = this.reportManagerService.getReportManagerList(userId, reportInterval, searchOptional, basedOnId, reportType, programType);
		return reportGroupDtos;
	}
}
