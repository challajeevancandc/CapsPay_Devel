package com.capspay.dao.reports.impl;

import java.io.Serializable;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.Criteria;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.ProjectionList;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportGroupDao;
import com.capspay.model.reports.ReportGroup;

@Repository
public class ReportGroupDaoImpl implements ReportGroupDao {

	public static final Logger logger = LoggerFactory
			.getLogger(ReportGroupDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	/**
	 * Get all report groups
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ReportGroup> getReportGroupList() {
		logger.info("ReportGroupDaoImpl -> getReportGroupList");
		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(ReportGroup.class);
		criteria.add(Restrictions.ne("deleted", new Integer(1)));
		criteria.addOrder(Order.asc("reportGroupCode"));
		criteria.addOrder(Order.asc("description"));
		criteria.addOrder(Order.asc("editCopies"));
		criteria.addOrder(Order.asc("invoiceCopies"));
		return (List<ReportGroup>) criteria.list();
	}

	/**
	 * Save/update report group
	 */

	@Override
	public ReportGroup saveOrUpdateReportGroup(ReportGroup reportGroup) {
		logger.info("ReportGroupDaoImpl -> saveOrUpdateReportGroup");
		Session session = this.sessionFactory.getCurrentSession();
		Serializable idReportGroup = null;
		try {
			// To update/delete BillingSui if idclientSui is already exist
			if (reportGroup.getId() != null) {
				logger.info("ReportGroupDaoImpl -> Update ReportGroup");
				session.update(reportGroup);
				idReportGroup = reportGroup.getId();
			} else { // save reportGroup in case of new or copy
				logger.info("ReportGroupDaoImpl -> save ReportGroup");
				idReportGroup = session.save(reportGroup);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(ReportGroup.class, idReportGroup);
		reportGroup = (ReportGroup) obj;
		return reportGroup;
	}

	/**
	 * Get report group list for combo
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getReportGroupComboList() {
		logger.info("ReportGroupDaoImpl -> getReportGroupComboList");
		ArrayList<Object[]> reportGroupArray = new ArrayList<Object[]>();
		try {
			ProjectionList projectionList = Projections.projectionList();
			projectionList.add(Projections.property("id"));
			projectionList.add(Projections.property("reportGroupCode"));

			List<Object[]> reportGroupList = this.sessionFactory
					.getCurrentSession().createCriteria(ReportGroup.class)
					.setProjection(Projections.distinct(projectionList))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("reportGroupCode")).list();

			Iterator<Object[]> it = reportGroupList.iterator();
			while (it.hasNext()) {
				Object[] reportGroupObj = (Object[]) it.next();
				reportGroupArray.add(reportGroupObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return reportGroupArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
