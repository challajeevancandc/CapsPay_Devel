package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.Date;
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
		List<ReportGroupDetail> reportGroupDetailList = this.reportGroupDetailDao
				.getReportListBasedUponReportGroup(reportGroupId);
		List<ReportGroupDetailDto> reportGroupDetailDtoList = new ArrayList<ReportGroupDetailDto>();
		for (ReportGroupDetail reportGroupDetail : reportGroupDetailList) {
			ReportGroupDetailDto reportGroupDetailDto = new ReportGroupDetailDto();
			BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailDto);
			reportGroupDetailDtoList.add(reportGroupDetailDto);
		}
		return reportGroupDetailDtoList;
	}

	/**
	 * Get report list based upon report group id
	 * 
	 * @author kshahu
	 */

	@Override
	public List<ReportGroupDetailDto> getReportListBasedUponReportGroup1(
			Long reportGroupId) {
		logger.info("ReportGroupDetailServiceImpl -> getReportListBasedUponReportGroup");
		List<Object[]> reportGroupDetailList = this.reportGroupDetailDao
				.getReportListBasedUponReportGroup1(reportGroupId);
		List<ReportGroupDetailDto> reportGroupDetailDtoList = new ArrayList<ReportGroupDetailDto>();
		for (Object[] reportGroupDetail : reportGroupDetailList) {
			ReportGroupDetailDto reportGroupDetailDto = new ReportGroupDetailDto();
			reportGroupDetailDto.setReportGroupDetailId((Long) reportGroupDetail[0]);
			reportGroupDetailDto.setReportGroupId((Long) reportGroupDetail[1]);
			reportGroupDetailDto.setReportId((Long) reportGroupDetail[2]);
			reportGroupDetailDto.setReportCode((String) reportGroupDetail[3]);
			reportGroupDetailDto.setReportName((String) reportGroupDetail[4]);
			reportGroupDetailDto.setReportOrder((Integer) reportGroupDetail[5]);
			reportGroupDetailDto
					.setIsBreakOnCostCode((Integer) reportGroupDetail[6]);
			reportGroupDetailDto.setEditCopies((Integer) reportGroupDetail[7]);
			reportGroupDetailDto
					.setInvoiceCopies((Integer) reportGroupDetail[8]);
			reportGroupDetailDto.setBatchCopies((Integer) reportGroupDetail[9]);
			reportGroupDetailDto.setDeleted((Integer) reportGroupDetail[10]);
			reportGroupDetailDto
					.setUpdateCount((Integer) reportGroupDetail[11]);
			reportGroupDetailDto
					.setUpdateDatetime((Date) reportGroupDetail[12]);
			reportGroupDetailDto.setUpdateUser((Long) reportGroupDetail[13]);
			reportGroupDetailDto.setUserId((String) reportGroupDetail[14]);

			reportGroupDetailDtoList.add(reportGroupDetailDto);
		}
		return reportGroupDetailDtoList;
	}

	/**
	 * Save or update report group detail
	 * 
	 * @author kshahu
	 */

	@Override
	public ReportGroupDetailDto saveOrUpdateReportInReportGroup(
			ReportGroupDetailDto reportGroupDetailDto) {
		logger.info("ReportGroupDetailServiceImpl -> saveOrUpdateReportInReportGroup");
		ReportGroupDetail reportGroupDetail = new ReportGroupDetail();
		BeanUtils.copyProperties(reportGroupDetailDto, reportGroupDetail);
		Object[] reportGroupDetailObj = this.reportGroupDetailDao
				.saveOrUpdateReportInReportGroup(reportGroupDetail);
		if(reportGroupDetailObj != null){
			reportGroupDetailDto.setReportGroupDetailId((Long) reportGroupDetailObj[0]);
			reportGroupDetailDto.setReportGroupId((Long) reportGroupDetailObj[1]);
			reportGroupDetailDto.setReportId((Long) reportGroupDetailObj[2]);
			reportGroupDetailDto.setReportCode((String) reportGroupDetailObj[3]);
			reportGroupDetailDto.setReportName((String) reportGroupDetailObj[4]);
			reportGroupDetailDto.setReportOrder((Integer) reportGroupDetailObj[5]);
			reportGroupDetailDto
					.setIsBreakOnCostCode((Integer) reportGroupDetailObj[6]);
			reportGroupDetailDto.setEditCopies((Integer) reportGroupDetailObj[7]);
			reportGroupDetailDto
					.setInvoiceCopies((Integer) reportGroupDetailObj[8]);
			reportGroupDetailDto.setBatchCopies((Integer) reportGroupDetailObj[9]);
			reportGroupDetailDto.setDeleted((Integer) reportGroupDetailObj[10]);
			reportGroupDetailDto
					.setUpdateCount((Integer) reportGroupDetailObj[11]);
			reportGroupDetailDto
					.setUpdateDatetime((Date) reportGroupDetailObj[12]);
			reportGroupDetailDto.setUpdateUser((Long) reportGroupDetailObj[13]);
			reportGroupDetailDto.setUserId((String) reportGroupDetailObj[14]);
		}
		return reportGroupDetailDto;
	}
	
	/*@Override
	public ReportGroupDetailDto saveOrUpdateReportInReportGroup(
			ReportGroupDetailDto reportGroupDetailDto) {
		logger.info("ReportGroupDetailServiceImpl -> saveOrUpdateReportInReportGroup");
		ReportGroupDetail reportGroupDetail = new ReportGroupDetail();
		BeanUtils.copyProperties(reportGroupDetailDto, reportGroupDetail);
		ReportGroupDetail reportGroupDetailObj = this.reportGroupDetailDao
				.saveOrUpdateReportInReportGroup(reportGroupDetail);
		BeanUtils.copyProperties(reportGroupDetailObj, reportGroupDetailDto);
		return reportGroupDetailDto;
	}*/

	public void setReportGroupDetailDao(
			ReportGroupDetailDao reportGroupDetailDao) {
		this.reportGroupDetailDao = reportGroupDetailDao;
	}

}
