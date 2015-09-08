package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

@Repository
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

	@SuppressWarnings("unchecked")
	@Override
	public List<Report> getReportComboList() {
		List<Report> reportComboList = new ArrayList<Report>();
		logger.info("ReportGroupDetailDaoImpl -> getReportComboList");
		try {
			return (List<Report>) entityManager.createNamedQuery(Report.GET_REPORT_COMBO_LIST_BY_REPORTS);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportComboList;
		
		/*logger.info("ReportGroupDetailDaoImpl -> getReportComboList");
		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(Report.class);
		criteria.add(Restrictions.ne("deleted", new Integer(1)));
		criteria.addOrder(Order.asc("reportName"));
		return (List<Report>) criteria.list();*/
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<ReportGroupDetail> getReportListBasedUponReportGroup(Long reportGroupId) {
		/*logger.info("ReportGroupDetailDaoImpl -> getReportListBasedUponReportGroup");
		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(ReportGroupDetail.class, "reportGroupDetail");
		criteria.createAlias("reports", "report", JoinType.LEFT_OUTER_JOIN,
				Restrictions.ne("report.deleted", new Integer(1)));
		criteria.createAlias("reportGroupDetail.user", "final",
				JoinType.LEFT_OUTER_JOIN);
		criteria.add(Restrictions.ne("reportGroupDetail.deleted",
				new Integer(1)));
		criteria.add(Restrictions.eq("reportGroupDetail.reportGroupId",
				new Long(reportGroupId)));
		criteria.addOrder(Order.asc("reportGroupDetail.reportOrder"));
		criteria.addOrder(Order.asc("report.reportName"));
		return (List<ReportGroupDetail>) criteria.list();*/

		return null;
	}

	/**
	 * Get report list based upon report group id
	 * 
	 * @author kshahu
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getReportListBasedUponReportGroup1(Long reportGroupId) {
		/*logger.info("ReportGroupDetailDaoImpl -> getReportListBasedUponReportGroup");
		Query query = this.sessionFactory
				.getCurrentSession()
				.createQuery(
						"select t1.id,t1.reportGroupId,t1.reportId,t2.reportCode,t2.reportName,t1.reportOrder,"
								+ "t1.isBreakOnCostCode,t1.editCopies,t1.invoiceCopies,t1.batchCopies,t1.deleted,t1.updateCount,"
								+ "t1.updateDatetime,t1.updateUser,usr.userId"
								+ " from ReportGroupDetail t1 "
								+ "left join t1.reports t2 with t2.deleted = 0 "
								+ "left join t1.user usr where t1.deleted = 0 and t1.reportGroupId = :reportGroupId "
								+ "  order by t1.reportOrder,t2.reportName ");

		query.setParameter("reportGroupId", reportGroupId);
		return query.list();*/
		
		return null;

	}

	/**
	 * Save or update report group detail
	 * 
	 * @author kshahu
	 */

	@SuppressWarnings("unchecked")
	@Override
	public Object[] saveOrUpdateReportInReportGroup(ReportGroupDetail reportGroupDetail) {
		
		return null;
		/*logger.info("ReportGroupDetailDaoImpl -> saveOrUpdateReportInReportGroup");
		 Object[] resObj= new Object[1];
		 resObj[0]=null;
		try{
			Session session = this.sessionFactory.getCurrentSession();
			Serializable idReportGroupDetail = null;
			boolean isExist = false;
			
			// To update/delete BillingSui if idclientSui is already exist
			if (reportGroupDetail.getId() != null) {
				logger.info("ReportGroupDetailDaoImpl -> Update ReportGroupDetail");
				session.update(reportGroupDetail);
				idReportGroupDetail = reportGroupDetail.getId();
			} else { // save reportGroup in case of new or copy
				logger.info("ReportGroupDetailDaoImpl -> Save ReportGroupDetail");
				idReportGroupDetail = session.save(reportGroupDetail);
			}
			//session.close();
			//Session session1 = this.sessionFactory.getCurrentSession();
			
			Query query = session.createQuery(
					"select t1.id,t1.reportGroupId,t1.reportId,t2.reportCode,t2.reportName,t1.reportOrder,"
							+ "t1.isBreakOnCostCode,t1.editCopies,t1.invoiceCopies,t1.batchCopies,t1.deleted,t1.updateCount,"
							+ "t1.updateDatetime,t1.updateUser,usr.userId"
							+ " from ReportGroupDetail t1 "
							+ "left join t1.reports t2 with t2.deleted = 0 "
							+ "left join t1.user usr where t1.deleted = :deleted and t1.reportGroupId = :reportGroupId  And t1.id = :id"
							+ "  order by t1.reportOrder,t2.reportName ");

		query.setParameter("reportGroupId", reportGroupDetail.getReportGroupId());
		query.setParameter("id", idReportGroupDetail);
		query.setParameter("deleted", reportGroupDetail.getDeleted());
		
		
		
		return (Object[]) query.list().get(0);
		}
		catch(Exception e){
			e.printStackTrace();
		}
		
		return resObj;*/
		
		/*List<Object[]> l = query.list();//.get(0);
		Iterator<Object[]> obs1 = l.iterator();
		
		while(obs1.hasNext()){
			Object[] lookupObj = (Object[]) obs1.next();
			resObj[0]=lookupObj;
		}*/
		/*if(!isExist){
			Query query = session.createQuery(
					"select t1.id,t1.reportGroupId,t1.reportId,t2.reportCode,t2.reportName,t1.reportOrder,"
							+ "t1.isBreakOnCostCode,t1.editCopies,t1.invoiceCopies,t1.batchCopies,t1.deleted,t1.updateCount,"
							+ "t1.updateDatetime,t1.updateUser,usr.userId"
							+ " from ReportGroupDetail t1 "
							+ "left join t1.reports t2 with t2.deleted = 0 "
							+ "left join t1.user usr where t1.deleted = 0 and t1.reportGroupId = :reportGroupId  and t1.id =:idReportGroupDetail "
							+ "  order by t1.reportOrder,t2.reportName ");

		query.setParameter("reportGroupId", reportGroupDetail.getReportGroupId());
		query.setParameter("idReportGroupDetail", idReportGroupDetail);
		return (Object[])query.list().get(0);
		}else{
			return resObj;
		}*/
		
		/*Object obj = session.get(ReportGroupDetail.class, idReportGroupDetail);
		reportGroupDetail = (ReportGroupDetail) obj;
		return reportGroupDetail;*/
		
		//return resObj;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
