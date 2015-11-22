package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportParamsDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportParam;
import com.capspay.service.reports.SubmitReportService;

@Service(value = "submitReportService")
@Transactional
public class SubmitReportServiceImpl implements SubmitReportService {

	public static final Logger logger = LoggerFactory.getLogger(SubmitReportServiceImpl.class);
	@Autowired
	SubmitReportDao submitReportDao;
	
	/**
	 * this will return report list for report combo of reports's submit report page
	 * 
	 */
	
	@Override
	public List<ReportComboDto> getSubmitReportComboList() throws Exception {
		logger.info("SubmitReportServiceImpl -> getSubmitReportComboList");
		try {
			List<Report> reportList = this.submitReportDao.getSubmitReportComboList();
			List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
			for (Report report : reportList) {
				ReportComboDto reportDto = new ReportComboDto();
				BeanUtils.copyProperties(report, reportDto);
				reportComboList.add(reportDto);
			}
			return reportComboList;
		} catch (BeansException e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ReportComboDto> getSubmitReportComboList1() {
		logger.info("SubmitReportServiceImpl -> getSubmitReportComboList");
		List<Object[]> reportList = this.submitReportDao.getSubmitReportComboList1();
		List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
		for (Object[] report : reportList) {
			ReportComboDto reportDto = new ReportComboDto();
			reportDto.setReportId((Long)report[0]);
			reportDto.setReportCode((String)report[1]);
			reportDto.setReportName((String)report[2]);
			reportDto.setIsUserColumn((Integer)report[3]);
			reportDto.setIsKodakReport((Integer)report[4]);
			reportDto.setExportDirectory((String)report[5]);
			reportDto.setIsExportPdf((Integer)report[6]);
			reportDto.setIsCrystal((Integer)report[7]);
			reportDto.setFileName((String)report[8]);
			reportDto.setReportFormats((String)report[9]);
			reportDto.setStoreProcedureName((String)report[10]);
			reportDto.setDeleted((Integer)report[11]);
			reportDto.setUpdateCount((Integer)report[12]);
			reportDto.setUpdateDatetime((Date)report[13]);
			reportDto.setUpdateUser((Long)report[14]);
			reportDto.setUserId((String)report[15]);
			reportComboList.add(reportDto);
		}
		return reportComboList;
	}

	/**
	 * Get report params based upon reportCode
	 * 
	 * @author kshahu
	 */

	@Override
	public List<ReportParamsDto> getSubmitReportParams(String reportCode) {
		logger.info("SubmitReportServiceImpl -> getSubmitReportParams");
		List<ReportParam> reportParamList = this.submitReportDao.getSubmitReportParams(reportCode);
		List<ReportParamsDto> reportParamDtoList = new ArrayList<ReportParamsDto>();
		for (ReportParam reportParam : reportParamList) {
			ReportParamsDto reportParamDto = new ReportParamsDto();
			BeanUtils.copyProperties(reportParam, reportParamDto);
			reportParamDtoList.add(reportParamDto);
		}
		return reportParamDtoList;
	}
	
	@Override
	public List<ReportParamsDto> getSubmitReportParams1(String reportCode) {
		logger.info("SubmitReportServiceImpl -> getSubmitReportParams");
		List<Object[]> reportParamList = this.submitReportDao.getSubmitReportParams1(reportCode);
		List<ReportParamsDto> reportParamDtoList = new ArrayList<ReportParamsDto>();
		for (Object[] reportParam : reportParamList) {
			ReportParamsDto reportParamDto = new ReportParamsDto();
			reportParamDto.setReportCode((String)reportParam[0]);
			reportParamDto.setReportName((String)reportParam[1]);
			reportParamDto.setParameterId((Long)reportParam[2]);
			reportParamDto.setDisplayOrder((Integer)reportParam[3]);
			reportParamDto.setParameterName((String)reportParam[4]);
			reportParamDto.setParameterType((String)reportParam[5]);
			reportParamDto.setParameterPrompt((String)reportParam[6]);
			reportParamDto.setSourceSql((String)reportParam[7]);
			reportParamDto.setSourceTable((String)reportParam[8]);
			reportParamDto.setSourceDisplayValue((String)reportParam[9]);
			reportParamDto.setSourceReportValue((String)reportParam[10]);
			reportParamDto.setFilter((String)reportParam[11]);
			reportParamDto.setParameterDependency((String)reportParam[12]);
			reportParamDto.setIsFixedDependent((Integer)reportParam[13]);
			reportParamDto.setIgnoreIfEmpty((Integer)reportParam[14]);
			reportParamDto.setDefaultSql((String)reportParam[15]);
			//BeanUtils.copyProperties(reportParam, reportParamDto);
			reportParamDtoList.add(reportParamDto);
		}
		return reportParamDtoList;
	}
	
	
	public void setSubmitReportDao(
			SubmitReportDao submitReportDao) {
		this.submitReportDao = submitReportDao;
	}

}
