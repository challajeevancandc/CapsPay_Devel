package com.capspay.dao.reports.impl;

import java.util.List;

import org.hibernate.Criteria;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDetailDao;
import com.capspay.model.reports.Report;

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

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
