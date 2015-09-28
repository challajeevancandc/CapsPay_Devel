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

	public static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDetailDaoImpl.class);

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
		try {
			Query resultQuery = entityManager.createNativeQuery("SELECT t1.idreport, t1.report_code, t1.report_name, t1.is_kodak_report FROM rp_param p "
					+ "inner join rp_report_param rp on p.idparam = rp.idParam and rp.Deleted = 0 "
					+ "inner join rp_report t1 on t1.idreport = rp.idreport and t1.Deleted = 0 "
					+ "WHERE p.param_name = 'pInvoiceGroup' and p.Deleted = 0  ORDER BY t1.report_name;");
			resultList = (List<Object[]>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}

	/**
	 * get all ReportGroupDetail values from database and assign it to list of
	 * ReportGroupDetail dtos.
	 */

	
	@Override
	public List<ReportGroupDetail> getReportGroupDetailList(Long reportGroupId) {
		logger.info("ReportGroupDetailDaoImpl -> getReportGroupDetailList");
		List<ReportGroupDetail> reportGroupDetailList = new ArrayList<ReportGroupDetail>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNamedQuery(ReportGroupDetail.GET_REPORT_GROUP_DETAIL_LIST_BY_REPORT_GROUP);
			resultQuery.setParameter("reportGroupId", reportGroupId);
			reportGroupDetailList = resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportGroupDetailList;
	}
	
	/**
	 * adding/updating/deleting  ReportGroupDetail values to database.
	 */

	@Override
	public ReportGroupDetail saveOrUpateReportGroupDetail(ReportGroupDetail reportGroupDetail) {
		logger.info("ReportGroupDetailDaoImpl -> saveOrUpateReportGroupDetail");
		try {
			reportGroupDetail = entityManager.merge(reportGroupDetail);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportGroupDetail;
	}

	/**
	 * Get Report information based upon reportId
	 */
	
	@Override
	public Report getReportById(final Long reportId){
		logger.info("ReportGroupDetailDaoImpl -> getReportById");
		Report report = new Report();
		try {
			report = (Report)entityManager.find(Report.class, reportId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return report;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
