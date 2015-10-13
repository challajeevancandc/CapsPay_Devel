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
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.service.reports.ReportGroupDetailService;

/**
 * Reports - Report Group detail Controller
 * 
 * @author kshahu
 * 
 */
@RestController
public class ReportGroupDetailController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailController.class);

	@Autowired
	private ReportGroupDetailService reportGroupDetailService;

	/**
	 * Get report list for report combo in report group detail page of reports
	 * section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/reportGroupDetailController/getReportComboList", method = RequestMethod.GET)
	public @ResponseBody
	List<ReportsComboDto> getReportComboList() throws Exception {
		logger.info("ReportGroupDetailController -> getReportComboList");
		List<ReportsComboDto> reportComboDtoList = this.reportGroupDetailService.getReportComboList();
		return reportComboDtoList;
	}
	
	/**
	 * Get report list based upon report group id (in report group detail page of reports)
	 * section
	 * 
	 * @return
	 */
	@RequestMapping(value = "/reportGroupDetailController/getReportGroupDetailList", method = RequestMethod.GET)
	public @ResponseBody
	List<ReportGroupDetailDto> getReportGroupDetailList(Long reportGroupId) throws Exception {
		List<ReportGroupDetailDto> reportGroupDetailDtoList = new ArrayList<ReportGroupDetailDto>();
		try {
			logger.info("ReportGroupDetailController -> getReportGroupDetailList");
			reportGroupDetailDtoList = reportGroupDetailService.getReportGroupDetailList(reportGroupId);
			return reportGroupDetailDtoList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	/**
	 * For adding/Updating/Deleting(means just update deleted column)
	 * rp_report_group_detail(Report's ReportGroupDetail Page) table data
	 * 
	 */
	@RequestMapping(value = "/reportGroupDetailController/saveOrUpateReportGroupDetail", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody
	ReportGroupDetailDto saveOrUpateReportGroupDetail(@RequestBody ReportGroupDetailDto reportGroupDetailDto) throws Exception {
		try {
			logger.info("ReportGroupDetailController -> saveOrUpateReportGroupDetail");
			reportGroupDetailDto = this.reportGroupDetailService.saveOrUpateReportGroupDetail(reportGroupDetailDto);
			return reportGroupDetailDto;
		} catch (Exception e) {
			throw e;
		}
	}

	public void setReportGroupDetailService(
			ReportGroupDetailService reportGroupDetailService) {
		this.reportGroupDetailService = reportGroupDetailService;
	}
}