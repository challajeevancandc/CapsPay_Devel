package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDao;
import com.capspay.model.reports.ReportGroup;

@Repository
public class ReportGroupDaoImpl implements ReportGroupDao {

	public static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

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

	@SuppressWarnings("unchecked")
	@Override
	public List<ReportGroup> getReportGroupComboList() {
		
		List<ReportGroup> reportGroupComboList = new ArrayList<ReportGroup>();
		logger.info("ReportGroupDaoImpl -> getReportGroupComboList");
		try {
			return (List<ReportGroup>) entityManager.createNamedQuery(ReportGroup.GET_REPORT_GROUP_COMBO_LIST_BY_REPORTS).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportGroupComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
