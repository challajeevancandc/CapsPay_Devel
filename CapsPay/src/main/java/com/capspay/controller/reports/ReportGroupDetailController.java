package com.capspay.controller.reports;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.service.reports.ReportGroupDetailService;

/**
 * Reports - Report Group detail Controller
 * 
 * @author kshahu
 * 
 */
@RestController
public class ReportGroupDetailController {

	private static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDetailController.class);

	@Autowired
	private ReportGroupDetailService reportGroupDetailService;

	/**
	 * Get report list for report combo in report group detail page of reports
	 * section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/reportGroupDetailController/getReportComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportComboDto> getReportComboList() {
		logger.info("ReportGroupDetailController -> getReportComboList");
		List<ReportComboDto> reportComboDtos = this.reportGroupDetailService
				.getReportComboList();
		return reportComboDtos;
	}
	
	/**
	 * Get report list based upon report group id (in report group detail page of reports)
	 * section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/reportGroupDetailController/getReportListBasedUponReportGroup", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportGroupDetailDto> getReportListBasedUponReportGroup(Long reportGroupId) {
		logger.info("ReportGroupDetailController -> getReportListBasedUponReportGroup");
		List<ReportGroupDetailDto> ReportGroupDetailDtos = this.reportGroupDetailService
				.getReportListBasedUponReportGroup(reportGroupId);
		return ReportGroupDetailDtos;
	}
	
	@RequestMapping(value = "/reportGroupDetailController/getReportListBasedUponReportGroup1", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportGroupDetailDto> getReportListBasedUponReportGroup1(Long id) {
		logger.info("ReportGroupDetailController -> getReportListBasedUponReportGroup");
		List<ReportGroupDetailDto> ReportGroupDetailDtos = this.reportGroupDetailService
				.getReportListBasedUponReportGroup1(id);
		return ReportGroupDetailDtos;
	}
	
	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * rp_report_group_detail(Report's ReportGroupDetail Page) table data
	 * 
	 */
	@RequestMapping(value = "/reportGroupDetailController/saveOrUpdateReportInReportGroup", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ReportGroupDetailDto saveOrUpdateReportInReportGroup(
			@RequestBody ReportGroupDetailDto reportGroupDetailDto) {
		try {
			logger.info("ReportGroupDetailController -> saveOrUpdateReportInReportGroup");
			reportGroupDetailDto = this.reportGroupDetailService
					.saveOrUpdateReportInReportGroup(reportGroupDetailDto);
			reportGroupDetailDto.setSuccess(true);
			return reportGroupDetailDto;
		} catch (Exception e) {
			return reportGroupDetailDto;
		}
	}

	public void setReportGroupDetailService(
			ReportGroupDetailService reportGroupDetailService) {
		this.reportGroupDetailService = reportGroupDetailService;
	}
}