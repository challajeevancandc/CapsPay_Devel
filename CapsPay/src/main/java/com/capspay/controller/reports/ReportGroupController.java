package com.capspay.controller.reports;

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
import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.dto.reports.ReportGroupDto;
import com.capspay.service.reports.ReportGroupService;

/**
 * Reports - Report Group Controller
 * 
 * @author kshahu
 * 
 */
@RestController
public class ReportGroupController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ReportGroupController.class);

	@Autowired
	private ReportGroupService reportGroupService;

	/**
	 * Get report group list for report detail page of reports section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/reportGroupController/getReportGroupList", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportGroupDto> getReportGroupList() throws Exception {
		logger.info("ReportGroupController -> getReportGroupList");
		List<ReportGroupDto> reportGroupDtos = this.reportGroupService.getReportGroupList();
		return reportGroupDtos;
	}

	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * rp_report_group(Report's ReportGroup Page) table data
	 * 
	 */
	@RequestMapping(value = "/reportGroupController/saveOrUpdateReportGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ReportGroupDto saveOrUpdateReportGroup(@RequestBody ReportGroupDto reportGroupDto) throws Exception {
		logger.info("reportGroupController -> saveOrUpdateReportGroup");
		try {
			reportGroupDto = this.reportGroupService.saveOrUpdateReportGroup(reportGroupDto);
			reportGroupDto.setSuccess(true);
			return reportGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * To get the report group combo list for report group detail page (admin's
	 * reports section)
	 * 
	 * @author kshahu
	 * @return
	 */
	@RequestMapping(value = "/reportGroupController/getReportGroupComboWithDetailList", method = RequestMethod.GET)
	public @ResponseBody
	List<ReportGroupComboDto> getReportGroupComboWithDetailList() throws Exception {
		logger.info("reportGroupController -> getReportGroupComboWithDetailList");
		List<ReportGroupComboDto> reportGroupComboList = new ArrayList<ReportGroupComboDto>();
		try {
			reportGroupComboList = this.reportGroupService.getReportGroupComboWithDetailList();
		} catch (Exception e) {
			throw e;
		}
		return reportGroupComboList;
	}
	public void setReportGroupService(ReportGroupService reportGroupService) {
		this.reportGroupService = reportGroupService;
	}

}
