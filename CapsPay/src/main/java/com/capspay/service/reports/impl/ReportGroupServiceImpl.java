package com.capspay.service.reports.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.reports.ReportGroupDao;
import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.dto.reports.ReportGroupDto;
import com.capspay.model.reports.ReportGroup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.reports.ReportGroupService;

/**
 * This service class performs CRUD operation for the rp_report_group(Report's
 * Report Group) table
 * 
 * @author kshahu
 * 
 */

@Service(value = "reportGroupService")
@Transactional
public class ReportGroupServiceImpl extends ConcurrencyControllServiceUtility implements ReportGroupService {

	private static final Logger logger = LoggerFactory.getLogger(ReportGroupServiceImpl.class);

	@Autowired
	ReportGroupDao reportGroupDao;

	@Override
	public List<ReportGroupDto> getReportGroupList() throws Exception {
		logger.info("ReportGroupServiceImpl -> getReportGroupList");
		try {
			List<ReportGroup> reportGroupList = reportGroupDao.getReportGroupList();
			List<ReportGroupDto> result = new ArrayList<ReportGroupDto>();
			for (ReportGroup reportGroup : reportGroupList) {
				ReportGroupDto reportGroupDto = new ReportGroupDto();
				BeanUtils.copyProperties(reportGroup, reportGroupDto);
				result.add(reportGroupDto);
			}
			return result;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ReportGroupDto saveOrUpdateReportGroup(ReportGroupDto reportGroupDto) throws Exception {
		logger.info("ReportGroupServiceImpl -> saveOrUpdateReportGroup");
		try {
			ReportGroup reportGroup = new ReportGroup();
			
			//Concurrency Control
			if (reportGroupDto.getReportGroupId() != null && reportGroupDto.getReportGroupId() > 0) {
				reportGroup = getEntityById(ReportGroup.class, reportGroupDto.getReportGroupId());
				checkConcurrencyControl(reportGroup.getUpdateCount(), reportGroupDto.getUpdateCount());
			}
			
			//Save/Update/Delete
			BeanUtils.copyProperties(reportGroupDto, reportGroup);
			if (reportGroup.getReportGroupId() == null || reportGroup.getReportGroupId() <= 0) {
				reportGroup.setReportGroupId(null);
				reportGroup.setUpdateCount(0);
			} else {
				reportGroup.setUpdateCount(reportGroupDto.getUpdateCount() + 1);
			}
			reportGroup.setUpdateDatetime(new Date());
			reportGroup = this.reportGroupDao.saveOrUpdateReportGroup(reportGroup);
			//Copy COst Group 
			if (reportGroupDto.getIsCopyReportGroup() == 1) {
				this.reportGroupDao.copyReportGroup(reportGroupDto.getOldReportGroupId(), reportGroup.getReportGroupId(), reportGroupDto.getUpdateUser());
			}
			BeanUtils.copyProperties(reportGroup, reportGroupDto);
			return reportGroupDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ReportGroupComboDto> getReportGroupComboWithDetailList() throws Exception {
		logger.info("ReportGroupServiceImpl -> getReportGroupComboWithDetailList");
		try {
			return reportGroupDao.getReportGroupComboWithDetailList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setReportGroupDao(ReportGroupDao reportGroupDao) {
		this.reportGroupDao = reportGroupDao;
	}

}
