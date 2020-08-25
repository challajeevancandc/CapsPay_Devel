package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.ReportGroupDetailDto;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

@Repository
public class ReportGroupDetailDaoImpl implements ReportGroupDetailDao {

	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;


	@Override
	public List<ReportsComboDto> getReportComboList() {
		logger.info("ReportGroupDetailDaoImpl -> getReportComboList");
		List<ReportsComboDto> resultList = new ArrayList<ReportsComboDto>();
		resultList = sessionTemplate.selectList("reportGroupDetailSqlMap.getReportsComboList");
		return resultList;
	}

	
	@Override
	public List<ReportGroupDetailDto> getReportGroupDetailList(Integer reportGroupId) {
		logger.info("ReportGroupDetailDaoImpl -> getReportGroupDetailList");
		List<ReportGroupDetailDto> reportGroupDetailList = new ArrayList<ReportGroupDetailDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("reportGroupId", reportGroupId);
		reportGroupDetailList=sessionTemplate.selectList("reportGroupDetailSqlMap.getReportGroupDetailList",parameterMap);
		return reportGroupDetailList;
	}

	@Override
	public ReportGroupDetail saveOrUpateReportGroupDetail(ReportGroupDetail reportGroupDetail) {
		logger.info("ReportGroupDetailDaoImpl -> saveOrUpateReportGroupDetail");
		reportGroupDetail = entityManager.merge(reportGroupDetail);
		return reportGroupDetail;
	}

	@Override
	public Report getReportById(final Integer reportId){
		logger.info("ReportGroupDetailDaoImpl -> getReportById");
		Report report = new Report();
		report = (Report) entityManager.find(Report.class, reportId);
		return report;
	}
	
	@Override
	public Integer getReportIdByName(final String reportName){
		logger.info("ReportGroupDetailDaoImpl -> getReportByName");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("reportName", reportName);
		return sessionTemplate.selectOne("reportGroupDetailSqlMap.getReportIdByName",parameterMap);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
