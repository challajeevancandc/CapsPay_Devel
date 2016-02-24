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
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ParamsComboDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.service.reports.SubmitReportService;

/**
 * Reports - Submit Reports Controller
 * 
 * @author kshahu
 * 
 */

@RestController
public class SubmitReportController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(SubmitReportController.class);
	
	@Autowired
	private SubmitReportService submitReportService;

	/**
	 * Get report list for submit report combo in submit reports page of reports(main app)
	 * section
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/submitReportController/getSubmitReportComboList", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportController -> getSubmitReportComboList");
		List<ReportComboDto> reportComboDtos = this.submitReportService.getSubmitReportComboList();
		return reportComboDtos;
	}
	
	@RequestMapping(value = "/submitReportController/populateReportParamCombo", method = RequestMethod.GET)
	@ResponseBody
	public List<ParamsComboDto> populateReportParamCombo(String sourceTable, String sourceDisplayValue, String sourceReportValue, String sourceSql, String filter, String searchValue) throws Exception {
		logger.info("SubmitReportController -> populateReportParamCombo");
		List<ParamsComboDto> paramsComboDtos = this.submitReportService.populateReportParamCombo( sourceTable,  sourceDisplayValue,  sourceReportValue,  sourceSql,  filter,  searchValue);
		return paramsComboDtos;
	}
	
	/**
	 * Get report params list based upon reportCode  (in submit reports page of reports)
	 * section
	 * 
	 * @return
	 * @throws Exception 
	 */
	@RequestMapping(value = "/submitReportController/getSubmitReportParams", method = RequestMethod.GET)
	@ResponseBody
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) throws Exception {
		logger.info("submitReportController -> getSubmitReportParams");
		List<ReportParamsDto> ReportParamsDtos = this.submitReportService.getSubmitReportParams(reportCode);
		return ReportParamsDtos;
	}
	
	public void setSubmitReportService(SubmitReportService submitReportService) {
		this.submitReportService = submitReportService;
	}
	
	
}
