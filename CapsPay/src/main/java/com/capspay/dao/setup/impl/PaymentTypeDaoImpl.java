package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.PaymentTypeDao;
import com.capspay.model.setup.PaymentType;

/**
 * DB layer for pr_pay_type(PaymentType) table
 * 
 * @author pdevi
 * 
 */
@Repository
public class PaymentTypeDaoImpl implements PaymentTypeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(PaymentTypeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<PaymentType> getPaymentTypeList(Integer page,
			Integer startIndex, Integer pageSize, String sortColumn,
			String sortDirection, String filter) {
		logger.info("PaymentTypeDaoImpl -> getPaymentTypeList");
		return (List<PaymentType>) entityManager.createNamedQuery(PaymentType.GET_PAYMENT_TYPE_LIST).getResultList();

		/*
		 * Criteria criteria = this.sessionFactory.getCurrentSession()
		 * .createCriteria(PaymentType.class);
		 * criteria.add(Restrictions.ne("deleted", 1));
		 * 
		 * if (filter != null) { JsonElement root = new
		 * JsonParser().parse(filter); JsonArray jsonArray =
		 * root.getAsJsonArray(); JsonObject jsonObject =
		 * jsonArray.get(0).getAsJsonObject(); String operator =
		 * jsonObject.get("operator").getAsString(); String value =
		 * jsonObject.get("value").getAsString(); String property =
		 * jsonObject.get("property").getAsString();
		 * 
		 * if (operator.equalsIgnoreCase("like")) {
		 * criteria.add(Restrictions.like(property, value, MatchMode.ANYWHERE));
		 * } criteria.addOrder(Order.asc(property)); } else { if
		 * (sortDirection.equalsIgnoreCase("asc")) {
		 * criteria.addOrder(Order.asc(sortColumn));
		 * criteria.addOrder(Order.asc("payType")); } else {
		 * criteria.addOrder(Order.desc(sortColumn));
		 * criteria.addOrder(Order.desc("payType")); } }
		 * criteria.setFirstResult(startIndex);
		 * criteria.setMaxResults(pageSize);
		 */

	}

	public Long getTotalPaymentType(String filter) {
		/*
		 * Session session = this.sessionFactory.getCurrentSession(); Criteria
		 * criteria = session.createCriteria(PaymentType.class);
		 * criteria.add(Restrictions.ne("deleted", 1)); if (filter != null) {
		 * JsonElement root = new JsonParser().parse(filter); JsonArray
		 * jsonArray = root.getAsJsonArray(); JsonObject jsonObject =
		 * jsonArray.get(0).getAsJsonObject(); String operator =
		 * jsonObject.get("operator").getAsString(); String value =
		 * jsonObject.get("value").getAsString(); String property =
		 * jsonObject.get("property").getAsString();
		 * 
		 * if (operator.equalsIgnoreCase("like")) {
		 * criteria.add(Restrictions.like(property, value, MatchMode.ANYWHERE));
		 * } } logger.info("PaymentTypeDaoImpl -> getTotalPaymentType"); Long
		 * totalResult = ((Long) criteria.setProjection(
		 * Projections.rowCount()).uniqueResult()).longValue(); return
		 * totalResult;
		 */
		return null;
	}

	/**
	 * saving or update PaymentType data to database .
	 */
	@Override
	public PaymentType saveOrUpdatePaymentType(PaymentType paymentType) {
		/*
		 * Serializable idpayType = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("PaymentTypeDaoImpl -> saveOrUpdatePaymentType"); try {
		 * // To update/delete PaymentType if idpayType is already exist if
		 * (paymentType.getId() != null) {
		 * logger.info("PaymentTypeDaoImpl -> Update paymentType");
		 * session.update(paymentType); idpayType = paymentType.getId(); } else
		 * { // save PaymentType in case of new or copy
		 * logger.info("PaymentTypeDaoImpl -> save paymentType"); idpayType =
		 * session.save(paymentType); } } catch (Exception e) {
		 * e.printStackTrace(); } Object obj = session.get(PaymentType.class,
		 * idpayType); PaymentType paymentTypeObj = (PaymentType) obj;
		 */
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
