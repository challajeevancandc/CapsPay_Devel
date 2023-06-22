package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.UploadReportDao;
import com.capspay.dto.combo.ReportsComboDto;
import com.capspay.dto.reports.UploadReportDto;
import com.capspay.model.reports.UploadReport;

@Repository
public class UploadReportDaoImpl implements UploadReportDao {
	
	public static final Logger logger = LoggerFactory.getLogger(UploadReportDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public UploadReport saveOrUpateUploadReport(UploadReport uploadReport) throws Exception {
		logger.info("UploadReportDaoImpl -> saveOrUpateUploadReport");
		uploadReport = entityManager.merge(uploadReport);
		return uploadReport;
	}
	
	@Override
	public List<UploadReportDto> getUploadReportList() throws Exception {
		logger.info("UploadReportDaoImpl -> getUploadReportList");
		List<UploadReportDto> resultList = new ArrayList<UploadReportDto>();
		resultList = sessionTemplate.selectList("uploadReportSqlMap.getUploadReportList");
		return resultList;
	}
	
	@Override
	public List<ReportsComboDto> getReportComboList() {
		logger.info("UploadReportDaoImpl -> getReportComboList");
		List<ReportsComboDto> resultList = new ArrayList<ReportsComboDto>();
		resultList = sessionTemplate.selectList("uploadReportSqlMap.getReportsComboList");
		return resultList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
