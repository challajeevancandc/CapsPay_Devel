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
		logger.info("PaymentTypeDaoImpl -> saveOrUpdatePaymentType");
		try {
			paymentType = entityManager.merge(paymentType);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return paymentType;

	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
