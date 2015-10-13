package com.capspay.service.reports.impl;

import java.math.BigInteger;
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
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.reports.ReportGroupDetailService;

@Service(value = "reportGroupDetailService")
@Transactional
public class ReportGroupDetailServiceImpl extends ConcurrencyControllServiceUtility implements ReportGroupDetailService {

	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailServiceImpl.class);

	@Autowired
	ReportGroupDetailDao reportGroupDetailDao;

	/**
	 * this will return report list for report combo of reports's report group
	 * detail page
	 */

	@Override
	public List<ReportsComboDto> getReportComboList() throws Exception {
		logger.info("ReportGroupDetailServiceImpl -> getReportComboList");		
		try {
			List<ReportsComboDto> reportComboDtoList = new ArrayList<ReportsComboDto>();
			List<Object[]> reportList = reportGroupDetailDao.getReportComboList();
			
			for (Object[] report : reportList) {
				ReportsComboDto reportComboDto = new ReportsComboDto();
				reportComboDto.setReportId((BigInteger) report[0]);
				reportComboDto.setReportCode((String) report[1]);
				reportComboDto.setReportName((String) report[2]);
				reportComboDto.setIsKodakReport((Short) report[3]);
				reportComboDtoList.add(reportComboDto);
			}
			return reportComboDtoList;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * Get report list based upon report group id
	 * 
	 * @author svangara
	 */

	@Override
	public List<ReportGroupDetailDto> getReportGroupDetailList(Long reportGroupId) throws Exception {

		try {
			List<ReportGroupDetail> reportGroupDetailList = reportGroupDetailDao.getReportGroupDetailList(reportGroupId);
			logger.info("ReportGroupDetailServiceImpl -> getReportGroupDetailList");
			List<ReportGroupDetailDto> reportGroupDetailDtoList = new ArrayList<ReportGroupDetailDto>();
			for (ReportGroupDetail reportGroupDetail : reportGroupDetailList) {
				ReportGroupDetailDto reportGroupDetailDto = new ReportGroupDetailDto();
				BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailDto);
				
				Report report = reportGroupDetail.getReportObj();
				reportGroupDetailDto.setReportId(report.getReportId());
				reportGroupDetailDto.setReportCode(report.getReportCode());
				reportGroupDetailDto.setReportName(report.getReportName());
				reportGroupDetailDtoList.add(reportGroupDetailDto);
			}
			return reportGroupDetailDtoList;
		} catch (Exception e) {
			throw e;
		}
	}



	/**
	 * Save or update report group detail
	 * 
	 * @author svangara
	 */

	@Override
	public ReportGroupDetailDto saveOrUpateReportGroupDetail(ReportGroupDetailDto reportGroupDetailDto) throws Exception {
		logger.info("ReportGroupDetailServiceImpl -> saveOrUpateReportGroupDetail");		

		try {
			ReportGroupDetail reportGroupDetail = new ReportGroupDetail();
			if (reportGroupDetailDto.getReportGroupDetailId() != null && reportGroupDetailDto.getReportGroupDetailId() > 0) {
				reportGroupDetail = getEntityById(ReportGroupDetail.class,reportGroupDetailDto.getReportGroupDetailId());
				checkConcurrencyControl(reportGroupDetail.getUpdateCount(),reportGroupDetailDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(reportGroupDetailDto, reportGroupDetail);
			
			if(reportGroupDetail.getReportGroupDetailId() == null || reportGroupDetail.getReportGroupDetailId() <= 0) {
				reportGroupDetail.setReportGroupDetailId(null);
				reportGroupDetail.setUpdateCount(0);
			}else{
				reportGroupDetail.setUpdateCount(reportGroupDetailDto.getUpdateCount()+1);
			}
			reportGroupDetail.setUpdateDatetime(new Date());
			reportGroupDetail = this.reportGroupDetailDao.saveOrUpateReportGroupDetail(reportGroupDetail);
			BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailDto);
			if(reportGroupDetailDto.getDeleted() != 1){
				Report report = this.reportGroupDetailDao.getReportById(reportGroupDetail.getReportId());
				reportGroupDetailDto.setReportId(report.getReportId());
				reportGroupDetailDto.setReportCode(report.getReportCode());
				reportGroupDetailDto.setReportName(report.getReportName());
			}
			return reportGroupDetailDto;
		} catch (Exception e) {
			throw e;
		}
	}
	

	public void setReportGroupDetailDao(ReportGroupDetailDao reportGroupDetailDao) {
		this.reportGroupDetailDao = reportGroupDetailDao;
	}

}
