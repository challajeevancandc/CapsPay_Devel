package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.model.reports.ReportGroupDetail;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.reports.ReportGroupDetailService;

@Service(value = "reportGroupDetailService")
@Transactional
public class ReportGroupDetailServiceImpl extends ConcurrencyControllServiceUtility implements ReportGroupDetailService {

	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailServiceImpl.class);

	@Autowired
	ReportGroupDetailDao reportGroupDetailDao;

	@Override
	public List<ReportsComboDto> getReportComboList() throws Exception {
		logger.info("ReportGroupDetailServiceImpl -> getReportComboList");
		try {
			List<ReportsComboDto> resultList = new ArrayList<ReportsComboDto>();
			resultList = reportGroupDetailDao.getReportComboList();
            return resultList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ReportGroupDetailDto> getReportGroupDetailList(Integer reportGroupId) throws Exception {
		logger.info("ReportGroupDetailServiceImpl -> getReportGroupDetailList");
		try {
			List<ReportGroupDetailDto> reportGroupDetailList = reportGroupDetailDao.getReportGroupDetailList(reportGroupId);
			return reportGroupDetailList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ReportGroupDetailDto saveOrUpateReportGroupDetail(ReportGroupDetailDto reportGroupDetailDto) throws Exception {
		logger.info("ReportGroupDetailServiceImpl -> saveOrUpateReportGroupDetail");
		try {
			ReportGroupDetail reportGroupDetail = new ReportGroupDetail();
			
			//Concurrency Control
			if (reportGroupDetailDto.getReportGroupDetailId() != null && reportGroupDetailDto.getReportGroupDetailId() > 0) {
				reportGroupDetail = getEntityById(ReportGroupDetail.class, reportGroupDetailDto.getReportGroupDetailId());
				checkConcurrencyControl(reportGroupDetail.getUpdateCount(), reportGroupDetailDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(reportGroupDetailDto, reportGroupDetail);
			
			//Save/Update/Delete
			if (reportGroupDetail.getReportGroupDetailId() == null || reportGroupDetail.getReportGroupDetailId() <= 0) {
				reportGroupDetail.setReportGroupDetailId(null);
				reportGroupDetail.setUpdateCount(0);
			} else {
				reportGroupDetail.setUpdateCount(reportGroupDetailDto.getUpdateCount() + 1);
			}
			reportGroupDetail.setUpdateDatetime(new Date());
			reportGroupDetail = this.reportGroupDetailDao.saveOrUpateReportGroupDetail(reportGroupDetail);
			BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailDto);
			return reportGroupDetailDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setReportGroupDetailDao(ReportGroupDetailDao reportGroupDetailDao) {
		this.reportGroupDetailDao = reportGroupDetailDao;
	}

}
