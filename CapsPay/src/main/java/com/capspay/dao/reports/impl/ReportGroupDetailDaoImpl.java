package com.capspay.dao.reports.impl;

import java.util.List;

import org.hibernate.Criteria;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.hibernate.sql.JoinType;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.model.reports.Report;
import com.capspay.model.reports.ReportGroupDetail;

@Repository
public class ReportGroupDetailDaoImpl implements ReportGroupDetailDao {

	public static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDetailDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@SuppressWarnings("unchecked")
	@Override
	public List<Report> getReportComboList() {
		logger.info("ReportGroupDetailDaoImpl -> getReportComboList");
		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(Report.class);
		criteria.add(Restrictions.ne("deleted", new Integer(1)));
		criteria.addOrder(Order.asc("reportName"));
		return (List<Report>) criteria.list();
	}

	@SuppressWarnings("unchecked")
	@Override
	public List<ReportGroupDetail> getReportListBasedUponReportGroup(
			Long reportGroupId) {
		logger.info("ReportGroupDetailDaoImpl -> getReportListBasedUponReportGroup");
		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(ReportGroupDetail.class, "reportGroupDetail");
		criteria.createAlias("reports", "report", JoinType.LEFT_OUTER_JOIN,Restrictions.ne("report.deleted", new Integer(1)));
		criteria.createAlias("reportGroupDetail.user", "final", JoinType.LEFT_OUTER_JOIN);
		criteria.add(Restrictions.ne("reportGroupDetail.deleted", new Integer(1)));
		criteria.add(Restrictions.eq("reportGroupDetail.reportGroupId", new Long(reportGroupId)));
		criteria.addOrder(Order.asc("reportGroupDetail.reportOrder"));
		criteria.addOrder(Order.asc("report.reportName"));
		//criteria.add(Restrictions.ne("report.deleted", new Integer(1)));
		//criteria.createAlias("report.updateUser", "user", JoinType.LEFT_OUTER_JOIN, Restrictions.ne("reportGroupDetail.deleted", new Integer(1)));
		/*
		
				//.createCriteria(ReportGroupDetail.class);
		//criteria.setFetchMode(arg0, arg1)
		criteria.add(Restrictions.ne("deleted", new Integer(1)));
		criteria.addOrder(Order.asc("reportName"));*/
		return(List<ReportGroupDetail>)criteria.list();
	}
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

	

}
