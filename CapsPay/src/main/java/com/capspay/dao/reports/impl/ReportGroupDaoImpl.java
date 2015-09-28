package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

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

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> reportGroupComboWithDetailList() {
		logger.info("ReportGroupDaoImpl -> reportGroupComboWIthDetailList");
		List<Object[]> resultList = new ArrayList<Object[]>();
		try {
			Query resultQuery = entityManager.createNativeQuery("SELECT DISTINCT t1.idReport_group, t1.report_group_code "
					+ "FROM rp_report_group t1 INNER JOIN rp_report_group_detail t2 ON t2.idReport_group = t1.idReport_group and t2.deleted = 0 "
					+ " INNER JOIN rp_report t3 ON t3.idReport = t2.idReport and t3.deleted = 0 "
					+ " WHERE t1.Deleted = 0 ORDER BY t1.report_group_code");
			resultList = (List<Object[]>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
