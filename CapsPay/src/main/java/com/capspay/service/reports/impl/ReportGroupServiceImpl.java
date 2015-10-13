package com.capspay.service.reports.impl;

import java.math.BigInteger;
import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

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

	/**
	 * To get all report group list
	 */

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
			throw e;
		}
	}

	/**
	 * To perform save/update/delete operation of report group
	 */

	@Override
	public ReportGroupDto saveOrUpdateReportGroup(ReportGroupDto reportGroupDto) throws Exception {
		logger.info("ReportGroupServiceImpl -> saveOrUpdateReportGroup");
		try {
			ReportGroup reportGroup = new ReportGroup();
			if (reportGroupDto.getReportGroupId() != null && reportGroupDto.getReportGroupId() > 0) {
				reportGroup = getEntityById(ReportGroup.class,reportGroupDto.getReportGroupId());
				checkConcurrencyControl(reportGroup.getUpdateCount(),reportGroupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(reportGroupDto, reportGroup);
			if(reportGroup.getReportGroupId() <= 0){
				reportGroup.setReportGroupId(null);
			}
			reportGroup = this.reportGroupDao.saveOrUpdateReportGroup(reportGroup);
			BeanUtils.copyProperties(reportGroup, reportGroupDto);
			return reportGroupDto;
		} catch (Exception e) {
			throw e;
		}
	}

	/**
	 * To get the report group list for report group combo in report group
	 * detail(reports)
	 */


	@Override
	public List<ReportGroupComboDto> reportGroupComboWithDetailList() throws Exception {
		logger.info("ReportGroupServiceImpl -> reportGroupComboWithDetailList");
		try {
			List<ReportGroupComboDto> reportGroupComboDtos = new ArrayList<ReportGroupComboDto>();
			List<Object[]> reportGroupList = reportGroupDao.reportGroupComboWithDetailList();
			
			for (Object[] reportGroup : reportGroupList) {
				ReportGroupComboDto reportGroupComboDto = new ReportGroupComboDto();
				reportGroupComboDto.setReportGroupId((BigInteger) reportGroup[0]);
				reportGroupComboDto.setReportGroupCode((String) reportGroup[1]);
				reportGroupComboDtos.add(reportGroupComboDto);
			}
			return reportGroupComboDtos;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setReportGroupDao(ReportGroupDao reportGroupDao) {
		this.reportGroupDao = reportGroupDao;
	}

}
