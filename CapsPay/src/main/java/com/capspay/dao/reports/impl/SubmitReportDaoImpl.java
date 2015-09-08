package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.SubmitReportDao;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportParam;

@Repository
public class SubmitReportDaoImpl implements SubmitReportDao {

	public static final Logger logger = LoggerFactory
			.getLogger(SubmitReportDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get report list combo for submit reports page
	 * 
	 * @author kshahu
	 */
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Report> getSubmitReportComboList() {
		logger.info("SubmitReportDaoImpl -> getSubmitReportComboList");
		List<Report> reportComboList = new ArrayList<Report>();
		try {
			return (List<Report>) entityManager.createNamedQuery(Report.GET_REPORT_COMBO_LIST_BY_REPORTS);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportComboList;
		/*Query query = this.sessionFactory
				.getCurrentSession()
				.createQuery(
						"select t1.id,t1.reportCode,t1.reportName,t1.isUserCol,t1.isKodakReport,t1.exportDir,"
								+ "t1.isExportPdf,t1.isCrystal,t1.fileName,t1.reportFormats,t1.sproc,t1.deleted,t1.updateCount,"
								+ "t1.updateDatetime,t1.updateUser,t2.userId"
								+ " from Report t1 "
								+ "left join t1.user t2 "
								+ "where t1.deleted = 0 "
								+ "  order by t1.reportName ");
		return (List<Report>) query.list();*/
		
	}
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getSubmitReportComboList1() {
		
		
		/*logger.info("SubmitReportDaoImpl -> getSubmitReportComboList");
		  Query query = this.sessionFactory
				.getCurrentSession()
				.createQuery(
						"select t1.id,t1.reportCode,t1.reportName,t1.isUserCol,t1.isKodakReport,t1.exportDir,"
								+ "t1.isExportPdf,t1.isCrystal,t1.fileName,t1.reportFormats,t1.sproc,t1.deleted,t1.updateCount,"
								+ "t1.updateDatetime,t1.updateUser,t2.userId"
								+ " from Report t1 "
								+ "left join t1.user t2 "
								+ "where t1.deleted = 0 "
								+ "  order by t1.reportName ");
		return (List<Object[]>) query.list();*/
		
		return null;
	}
	
	/**
	 * Get report params list based upon reportCode
	 * 
	 * @author kshahu
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<ReportParam> getSubmitReportParams(String reportCode) {
		/*logger.info("SubmitReportDaoImpl -> getSubmitReportParams");
		Query query = this.sessionFactory
				.getCurrentSession()
				.createQuery(
						"select rpt.reportCode,rpt.reportName,t1.idParam,t1.displayOrder,t2.paramName,t2.paramType,"
								+ "t2.paramPrompt,t2.sourceSql,t2.sourceTable,t2.sourceDisplayValue,t2.sourceReportValue,t2.filter,"
								+ "t2.dependency,t2.isFixed,t2.ignoreIfEmpty,t2.defaultSql"
								+ " from ReportParam t1 "
								+ "inner join t1.param t2 with t2.deleted = 0 "
								+ "inner join t1.report rpt with rpt.deleted = 0  where rpt.reportCode = :reportCode and t1.deleted = 0 "
								+ "  order by rpt.reportCode,t1.displayOrder ");

		query.setParameter("reportCode", reportCode);
		return query.list();*/
		
		return null;
	}
	
	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getSubmitReportParams1(String reportCode) {
		/*logger.info("SubmitReportDaoImpl -> getSubmitReportParams");
		Query query = this.sessionFactory
				.getCurrentSession()
				.createQuery(
						"select rpt.reportCode,rpt.reportName,t1.idParam,t1.displayOrder,t2.paramName,t2.paramType,"
								+ "COALESCE(t1.paramPrompt,t2.paramPrompt),COALESCE(t1.sourceSql,t2.sourceSql),t2.sourceTable,t2.sourceDisplayValue,t2.sourceReportValue,t2.filter,"
								+ "t2.dependency,t2.isFixed,COALESCE(t1.ignoreIfEmpty,t2.ignoreIfEmpty),COALESCE(t1.defaultSql,t2.defaultSql)"
								+ " from ReportParam t1 "
								+ "inner join t1.param t2 with t2.deleted = 0 "
								+ "inner join t1.report rpt with rpt.deleted = 0  where rpt.reportCode = 'TJ_401KAUD' and t1.deleted = 0 "
								+ "  order by rpt.reportCode,t1.displayOrder ");
		//+ "inner join t1.report rpt with rpt.deleted = 0  where rpt.reportCode = :reportCode and t1.deleted = 0 "
		//query.setParameter("reportCode", reportCode);
		return query.list();*/

		return null;
	}

	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
