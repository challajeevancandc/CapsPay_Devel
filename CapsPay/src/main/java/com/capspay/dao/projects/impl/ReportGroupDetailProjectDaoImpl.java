package com.capspay.dao.projects.impl;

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

import com.capspay.dao.projects.ReportGroupDetailProjectDao;
import com.capspay.dto.projects.ReportGroupDetailProjectDto;
import com.capspay.model.projects.ReportGroupDetailProject;

@Repository
public class ReportGroupDetailProjectDaoImpl implements ReportGroupDetailProjectDao {
	
	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailProjectDaoImpl.class);
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	@Override
	public List<ReportGroupDetailProjectDto> getReportGroupDetailList(Integer projectId) {
		logger.info("ReportGroupDetailProjectDaoImpl -> getReportGroupDetailList");
		List<ReportGroupDetailProjectDto> reportGroupDetailList = new ArrayList<ReportGroupDetailProjectDto>();
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("projectId", projectId);
		reportGroupDetailList=sessionTemplate.selectList("reportGroupDetailProjectSqlMap.getReportGroupDetailProjectList",parameterMap);
		return reportGroupDetailList;
	}
	
	@Override
	public ReportGroupDetailProject saveOrUpateReportGroupDetail(ReportGroupDetailProject reportGroupDetailProject) {
		logger.info("ReportGroupDetailProjectDaoImpl -> saveOrUpateReportGroupDetail");
		reportGroupDetailProject = entityManager.merge(reportGroupDetailProject);
		return reportGroupDetailProject;
	}
}
