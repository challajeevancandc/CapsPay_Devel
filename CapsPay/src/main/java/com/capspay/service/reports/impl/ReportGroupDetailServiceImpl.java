package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dto.combo.ReportComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;
import com.capspay.service.reports.ReportGroupDetailService;

@Service(value = "reportGroupDetailService")
@Transactional
public class ReportGroupDetailServiceImpl implements ReportGroupDetailService {

	public static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDetailServiceImpl.class);
	@Autowired
	ReportGroupDetailDao reportGroupDetailDao;

	/**
	 * this will return report list for report combo of reports's report group
	 * detail page
	 */
	@Override
	public List<ReportComboDto> getReportComboList() {
		logger.info("ReportGroupDetailServiceImpl -> getReportComboList");
		List<Report> reportList = this.reportGroupDetailDao
				.getReportComboList();
		List<ReportComboDto> reportComboList = new ArrayList<ReportComboDto>();
		for (Report report : reportList) {
			ReportComboDto reportDto = new ReportComboDto();
			BeanUtils.copyProperties(report, reportDto);
			reportComboList.add(reportDto);
		}
		return reportComboList;
	}
	
	@Override
	public List<ReportGroupDetailDto> getReportListBasedUponReportGroup(
			Long reportGroupId) {
		logger.info("ReportGroupDetailServiceImpl -> getReportListBasedUponReportGroup");
		List<ReportGroupDetail> reportGroupDetailList = this.reportGroupDetailDao.getReportListBasedUponReportGroup(reportGroupId);
		List<ReportGroupDetailDto> reportGroupDetailDtoList = new ArrayList<ReportGroupDetailDto>();
		for (ReportGroupDetail reportGroupDetail : reportGroupDetailList) {
			ReportGroupDetailDto reportGroupDetailDto = new ReportGroupDetailDto();
			BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailDto);
			reportGroupDetailDtoList.add(reportGroupDetailDto);
		}
		return reportGroupDetailDtoList;
	}

	public void setReportGroupDetailDao(
			ReportGroupDetailDao reportGroupDetailDao) {
		this.reportGroupDetailDao = reportGroupDetailDao;
	}

	

}
