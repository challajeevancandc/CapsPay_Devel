package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Criteria;
import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.MatchMode;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.PaymentTypeDao;
import com.capspay.model.setup.PaymentType;
import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

/**
 * DB layer for pr_pay_type(PaymentType) table
 * 
 * @author svangara
 * 
 */
@Repository
public class PaymentTypeDaoImpl implements PaymentTypeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(PaymentTypeDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<PaymentType> getPaymentTypeList(Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection, String filter) {
		logger.info("PaymentTypeDao -> getPaymentTypeList");

		Criteria criteria = this.sessionFactory.getCurrentSession()
				.createCriteria(PaymentType.class);
		criteria.add(Restrictions.ne("deleted", 1));		

		if (filter != null) {
			JsonElement root = new JsonParser().parse(filter);
			JsonArray jsonArray = root.getAsJsonArray();
			JsonObject jsonObject = jsonArray.get(0).getAsJsonObject();
			String operator = jsonObject.get("operator").getAsString();
			String value = jsonObject.get("value").getAsString();
			String property = jsonObject.get("property").getAsString();

			if (operator.equalsIgnoreCase("like")) {
				criteria.add(Restrictions.like(property, value,
						MatchMode.ANYWHERE));
			}
			criteria.addOrder(Order.asc(property));
		} else {
			if (sortDirection.equalsIgnoreCase("asc")) {
				criteria.addOrder(Order.asc(sortColumn));
				criteria.addOrder(Order.asc("payType"));
			} else {
				criteria.addOrder(Order.desc(sortColumn));
				criteria.addOrder(Order.desc("payType"));
			}
		}
		criteria.setFirstResult(startIndex);
		criteria.setMaxResults(pageSize);
		
		return (List<PaymentType>) criteria.list();

	}

	public Long getTotalPaymentType(String filter) {
		Session session = this.sessionFactory.getCurrentSession();
		Criteria criteria = session.createCriteria(PaymentType.class);
		criteria.add(Restrictions.ne("deleted", 1));
		if (filter != null) {
			JsonElement root = new JsonParser().parse(filter);
			JsonArray jsonArray = root.getAsJsonArray();
			JsonObject jsonObject = jsonArray.get(0).getAsJsonObject();
			String operator = jsonObject.get("operator").getAsString();
			String value = jsonObject.get("value").getAsString();
			String property = jsonObject.get("property").getAsString();

			if (operator.equalsIgnoreCase("like")) {
				criteria.add(Restrictions.like(property, value,
						MatchMode.ANYWHERE));
			}
		}
		logger.info("PaymentTypeDao -> getTotalPaymentType");
		Long totalResult = ((Long) criteria.setProjection(
				Projections.rowCount()).uniqueResult()).longValue();
		return totalResult;

	}

	// @Override
	// @SuppressWarnings("unchecked")
	// public List<PaymentType> getPaymentTypeList() {
	// logger.info("PaymentTypeDao -> getPaymentTypeList");
	// return (List<PaymentType>) this.sessionFactory.getCurrentSession()
	// .createCriteria(PaymentType.class)
	// .add(Restrictions.ne("deleted", 1))
	// .addOrder(Order.asc("description"))
	// .addOrder(Order.asc("payType")).list();
	// }

	/**
	 * saving or update PaymentType data to database .
	 */
	@Override
	public PaymentType saveOrUpdatePaymentType(PaymentType paymentType) {
		Serializable idpayType = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("PaymentTypeDao -> saveOrUpdatePaymentType");
		// To update/delete PaymentType if idpayType is already exist
		if (paymentType.getId() != null) {
			logger.info("PaymentTypeDao -> Update paymentType");
			session.update(paymentType);
			idpayType = paymentType.getId();
		} else { // save PaymentType in case of new or copy
			logger.info("PaymentTypeDao -> save paymentType");
			idpayType = session.save(paymentType);
		}
		Object obj = session.get(PaymentType.class, idpayType);
		PaymentType paymentTypeObj = (PaymentType) obj;
		return paymentTypeObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
