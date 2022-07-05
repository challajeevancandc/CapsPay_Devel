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

import com.capspay.dao.reports.ReportGroupDao;
import com.capspay.dto.combo.ReportGroupComboDto;
import com.capspay.model.reports.ReportGroup;

@Repository
public class ReportGroupDaoImpl implements ReportGroupDao {

	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate; 
	
	/**
	 * Get all report groups
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ReportGroup> getReportGroupList() {
		logger.info("ReportGroupDaoImpl -> getReportGroupList");
		return (List<ReportGroup>) entityManager.createNamedQuery(ReportGroup.GET_REPORT_GROUP_LIST_BY_REPORTS).getResultList();
	}

	/**
	 * Save/update report group
	 */

	@Override
	public ReportGroup saveOrUpdateReportGroup(ReportGroup reportGroup) {
		logger.info("ReportGroupDaoImpl -> saveOrUpdateReportGroup");
		reportGroup = entityManager.merge(reportGroup);
		return reportGroup;
	}

	/**
	 * Get report group list for combo
	 */

	@Override
	public List<ReportGroupComboDto> getReportGroupComboWithDetailList() {
		logger.info("ReportGroupDaoImpl -> getReportGroupComboWithDetailList");
		List<ReportGroupComboDto> reportGroupComboList = new ArrayList<ReportGroupComboDto>();
		try {
			reportGroupComboList = sessionTemplate.selectList("reportGroupCombosqlMap.getReportGroupComboWithDetailList");
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return reportGroupComboList;
	}

	public Integer copyReportGroup(Integer oldReportGroupId, Integer newReportGroupId, Integer updateUser) {
		logger.info("ReportGroupDaoImpl -> copyReportGroup");
		Map<String, Object> parameters = new HashMap<String, Object>();
		parameters.put("oldReportGroupId", oldReportGroupId);
		parameters.put("newReportGroupId", newReportGroupId);
		parameters.put("updateUser", updateUser);
		return sessionTemplate.selectOne("reportGroupCombosqlMap.copyReportGroup", parameters);
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
