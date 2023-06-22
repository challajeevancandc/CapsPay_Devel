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
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.service.reports.UploadReportService;

@RestController
public class UploadReportController extends ErrorHandlingController {

	private static final Logger logger = LoggerFactory.getLogger(UploadReportController.class);

	@Autowired
	private UploadReportService uploadreportService;

	@RequestMapping(value = "/uploadReportController/saveOrUpateUploadReport", method = RequestMethod.POST, headers = "Accept=application/json")
	public @ResponseBody UploadReportDto saveOrUpateUploadReport(@RequestBody UploadReportDto uploadReportDto)
			throws Exception {
		logger.info("UploadReportController -> saveOrUpateUploadReport");
		uploadReportDto = encodeClass(UploadReportDto.class, uploadReportDto);
		return this.uploadreportService.saveOrUpateUploadReport(uploadReportDto);
	}

	@RequestMapping(value = "/uploadReportController/getUploadReportList", method = RequestMethod.GET, headers = "Accept=application/json")
	public @ResponseBody List<UploadReportDto> getUploadReportList() throws Exception {
		logger.info("UploadReportController -> getUploadReportList");
		List<UploadReportDto> resultList = new ArrayList<UploadReportDto>();
		 resultList = uploadreportService.getUploadReportList();
		 return resultList;
	}
	
	@RequestMapping(value = "/uploadReportController/getReportComboList", method = RequestMethod.GET,headers = "Accept=application/json")
	public @ResponseBody
	List<ReportsComboDto> getReportComboList() throws Exception {
		logger.info("UploadReportController -> getReportComboList");
		return this.uploadreportService.getReportComboList();
	}

	public void setUploadreportService(UploadReportService uploadreportService) {
		this.uploadreportService = uploadreportService;
	}
}
