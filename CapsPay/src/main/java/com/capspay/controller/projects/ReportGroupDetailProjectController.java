package com.capspay.controller.projects;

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
import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.service.projects.ReportGroupDetailProjectService;

@RestController
public class ReportGroupDetailProjectController extends ErrorHandlingController {
	private static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailProjectController.class);

	@Autowired
	private ReportGroupDetailProjectService reportGroupDetailProjectService;
	
	@RequestMapping(value = "/reportGroupDetailProjectController/getReportGroupDetailProjectList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ReportGroupDetailProjectDto> getReportGroupDetailProjectList(Integer projectId) throws Exception {
		logger.info("ReportGroupDetailProjectController -> getReportGroupDetailProjectList");
		return reportGroupDetailProjectService.getReportGroupDetailList(projectId);
	}
	
	@RequestMapping(value = "/reportGroupDetailProjectController/saveOrUpateReportGroupDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ReportGroupDetailProjectDto saveOrUpateReportGroupDetail(@RequestBody ReportGroupDetailProjectDto reportGroupDetailProjectDto) throws Exception {
		logger.info("ReportGroupDetailProjectController -> saveOrUpateReportGroupDetail");
		reportGroupDetailProjectDto = encodeClass(ReportGroupDetailProjectDto.class, reportGroupDetailProjectDto);
		return this.reportGroupDetailProjectService.saveOrUpateReportGroupDetail(reportGroupDetailProjectDto);
	}
	
	
}
