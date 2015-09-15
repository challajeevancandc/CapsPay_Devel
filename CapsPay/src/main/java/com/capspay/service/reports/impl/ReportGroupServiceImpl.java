package com.capspay.service.reports.impl;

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
public class ReportGroupServiceImpl implements ReportGroupService {

	private static final Logger logger = LoggerFactory
			.getLogger(ReportGroupServiceImpl.class);

	@Autowired
	ReportGroupDao reportGroupDao;

	/**
	 * To get all report group list
	 */

	@Override
	public List<ReportGroupDto> getReportGroupList() {
		logger.info("ReportGroupServiceImpl -> getReportGroupList");
		List<ReportGroup> reportGroupList = reportGroupDao.getReportGroupList();
		List<ReportGroupDto> result = new ArrayList<ReportGroupDto>();
		for (ReportGroup reportGroup : reportGroupList) {
			ReportGroupDto reportGroupDto = new ReportGroupDto();
			BeanUtils.copyProperties(reportGroup, reportGroupDto);
			result.add(reportGroupDto);
		}
		return result;
	}

	/**
	 * To perform save/update/delete operation of report group
	 */

	@Override
	public ReportGroupDto saveOrUpdateReportGroup(ReportGroupDto reportGroupDto) {
		logger.info("ReportGroupServiceImpl -> saveOrUpdateReportGroup");
//		reportGroupDto.setUpdateUser(8264L);
		ReportGroup reportGroup = new ReportGroup();
		BeanUtils.copyProperties(reportGroupDto, reportGroup);
		if(reportGroup.getReportGroupId() <= 0){
			reportGroup.setReportGroupId(null);
		}
		reportGroup = this.reportGroupDao.saveOrUpdateReportGroup(reportGroup);
		BeanUtils.copyProperties(reportGroup, reportGroupDto);
		return reportGroupDto;
	}

	/**
	 * To get the report group list for report group combo in report group
	 * detail(reports)
	 */

	@Override
	public List<ReportGroupComboDto> getReportGroupComboList() {
		logger.info("ReportGroupServiceImpl -> getReportGroupComboList");
		List<ReportGroup> reportGroupArray = this.reportGroupDao.getReportGroupComboList();
		List<ReportGroupComboDto> reportGroupComboDtoList = new ArrayList<ReportGroupComboDto>();
		for (ReportGroup reportGroup : reportGroupArray) {
			ReportGroupComboDto reportGroupComboDto = new ReportGroupComboDto();
			reportGroupComboDto.setReportGroupId(reportGroup.getReportGroupId());
			reportGroupComboDto.setReportGroupCode(reportGroup.getReportGroupCode());
			reportGroupComboDtoList.add(reportGroupComboDto);
		}
		return reportGroupComboDtoList;

	}

	public void setReportGroupDao(ReportGroupDao reportGroupDao) {
		this.reportGroupDao = reportGroupDao;
	}

}
