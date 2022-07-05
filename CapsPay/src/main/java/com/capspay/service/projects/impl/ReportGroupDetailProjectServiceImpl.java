package com.capspay.service.projects.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.projects.ReportGroupDetailProjectDao;
import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.model.projects.ReportGroupDetailProject;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.projects.ReportGroupDetailProjectService;

@Service(value = "reportGroupDetailProjectService")
@Transactional
public class ReportGroupDetailProjectServiceImpl extends ConcurrencyControllServiceUtility implements ReportGroupDetailProjectService {
	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailProjectServiceImpl.class);

	@Autowired
	ReportGroupDetailProjectDao reportGroupDetailProjectDao;

	@Override
	public List<ReportGroupDetailProjectDto> getReportGroupDetailList(Integer projectId) throws Exception {
		logger.info("ReportGroupDetailProjectServiceImpl -> getReportGroupDetailList");
		try {
			List<ReportGroupDetailProjectDto> resultList = new ArrayList<ReportGroupDetailProjectDto>();
			resultList = reportGroupDetailProjectDao.getReportGroupDetailList(projectId);
            return resultList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	@Override
	public ReportGroupDetailProjectDto saveOrUpateReportGroupDetail(ReportGroupDetailProjectDto reportGroupDetailProjectDto) throws Exception {
		logger.info("ReportGroupDetailProjectServiceImpl -> saveOrUpateReportGroupDetail");
		try {
			ReportGroupDetailProject reportGroupDetail = new ReportGroupDetailProject();
			
			//Concurrency Control
			if (reportGroupDetailProjectDto.getReportGroupDetailProjectId() != null && reportGroupDetailProjectDto.getReportGroupDetailProjectId() > 0) {
				reportGroupDetail = getEntityById(ReportGroupDetailProject.class, reportGroupDetailProjectDto.getReportGroupDetailProjectId());
				checkConcurrencyControl(reportGroupDetail.getUpdateCount(), reportGroupDetailProjectDto.getUpdateCount());
			}
			
			BeanUtils.copyProperties(reportGroupDetailProjectDto, reportGroupDetail);
			
			//Save/Update/Delete
			if (reportGroupDetail.getReportGroupDetailProjectId() == null || reportGroupDetail.getReportGroupDetailProjectId() <= 0) {
				reportGroupDetail.setReportGroupDetailProjectId(null);
				reportGroupDetail.setUpdateCount(0); 
			} else {
				reportGroupDetail.setUpdateCount(reportGroupDetailProjectDto.getUpdateCount() + 1);
			}
			reportGroupDetail.setUpdateDatetime(new Date());
			if (reportGroupDetail.getProjectId() == null || reportGroupDetail.getProjectId() == 0) {
				reportGroupDetail.setProjectId(null);
			}
			reportGroupDetail = this.reportGroupDetailProjectDao.saveOrUpateReportGroupDetail(reportGroupDetail);
			BeanUtils.copyProperties(reportGroupDetail, reportGroupDetailProjectDto);
			return reportGroupDetailProjectDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

}
