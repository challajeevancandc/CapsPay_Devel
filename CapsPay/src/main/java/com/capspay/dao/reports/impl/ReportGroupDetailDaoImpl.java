package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

@Repository
@SuppressWarnings("unchecked")
public class ReportGroupDetailDaoImpl implements ReportGroupDetailDao {

	public static final Logger logger = LoggerFactory.getLogger(ReportGroupDetailDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get report list for report detail page (Admin's reports section)
	 * 
	 * @author kshahu
	 */

	@Override
	public List<Object[]> getReportComboList() {
		logger.info("ReportGroupDetailDaoImpl -> getReportComboList");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = entityManager.createNativeQuery(" SELECT  t1.report_id,"
						+ " t1.report_code,"
						+ " t1.report_name,"
						+ " t1.is_kodak_report"
						+ " FROM    capspay.rp_param p"
						+ " INNER JOIN capspay.rp_report_param rp ON p.param_id = rp.param_id"
						+ " AND rp.is_deleted = 0"
						+ " INNER JOIN capspay.rp_report t1 ON t1.report_id = rp.report_id"
						+ " AND t1.is_deleted = 0"
						+ " WHERE   p.param_name = 'pInvoiceGroup'"
						+ " AND p.is_deleted = 0" + " ORDER BY t1.report_name");
		resultList = (List<Object[]>) resultQuery.getResultList();
		return resultList;
	}

	/**
	 * get all ReportGroupDetail values from database and assign it to list of
	 * ReportGroupDetail dtos.
	 */

	
	@Override
	public List<ReportGroupDetail> getReportGroupDetailList(Integer reportGroupId) {
		logger.info("ReportGroupDetailDaoImpl -> getReportGroupDetailList");
		List<ReportGroupDetail> reportGroupDetailList = new ArrayList<ReportGroupDetail>();
		Query resultQuery = null;
		resultQuery = entityManager.createNamedQuery(ReportGroupDetail.GET_REPORT_GROUP_DETAIL_LIST_BY_REPORT_GROUP);
		resultQuery.setParameter("reportGroupId", reportGroupId);
		reportGroupDetailList = resultQuery.getResultList();
		return reportGroupDetailList;
	}
	
	/**
	 * adding/updating/deleting  ReportGroupDetail values to database.
	 */

	@Override
	public ReportGroupDetail saveOrUpateReportGroupDetail(ReportGroupDetail reportGroupDetail) {
		logger.info("ReportGroupDetailDaoImpl -> saveOrUpateReportGroupDetail");
		reportGroupDetail = entityManager.merge(reportGroupDetail);
		return reportGroupDetail;
	}

	/**
	 * Get Report information based upon reportId
	 */
	
	@Override
	public Report getReportById(final Integer reportId){
		logger.info("ReportGroupDetailDaoImpl -> getReportById");
		Report report = new Report();
		report = (Report) entityManager.find(Report.class, reportId);
		return report;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
