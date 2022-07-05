package com.capspay.service.reports.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.reports.ReportManagerDao;
import com.capspay.dto.reports.ReportManagerDto;
import com.capspay.service.reports.ReportManagerService;

@Service(value = "reportManagerService")
@Transactional
public class ReportMangerServiceImpl implements ReportManagerService {
	public static final Logger logger = LoggerFactory.getLogger(ReportMangerServiceImpl.class);

	@Autowired
	ReportManagerDao reportManagerDao;

	@Override
	public List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, Integer basedOnId, String reportType, Integer programType) throws Exception {
		logger.info("ReportMangerServiceImpl -> getReportManagerList");
		try {
			List<ReportManagerDto> reportManagerList = reportManagerDao.getReportManagerList(userId, reportInterval, searchOptional, basedOnId, reportType, programType);
			return reportManagerList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
