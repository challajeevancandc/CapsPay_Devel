package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ProductLineDao;
import com.capspay.model.setup.ProductLine;

/**
 * DB layer for ax_product_line(Productline) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ProductLineDaoImpl implements ProductLineDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ProductLineDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<ProductLine> getProductLineList() {
		logger.info("ProductLineDaoImpl -> getProductLineList");
		return (List<ProductLine>) this.sessionFactory.getCurrentSession()
				.createCriteria(ProductLine.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("productLine"))
				.addOrder(Order.asc("description"))
				.addOrder(Order.asc("status")).addOrder(Order.asc("acctMask"))
				.list();
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public ProductLine saveOrUpdateProductLine(ProductLine productLine) {
		Serializable idProductline = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("ProductLineDaoImpl -> saveOrUpdateProductLine");
		try {
			// To update/delete Productline if idProductline is already exist
			if (productLine.getId() != null) {
				logger.info("ProductLineDaoImpl -> Update ProductLine");
				session.update(productLine);
				idProductline = productLine.getId();
			} else { // save Productline in case of new or copy
				logger.info("ProductLineDaoImpl -> save ProductLine");
				Date today = new Date();
				productLine.setCreateDatetime(today);
				idProductline = session.save(productLine);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(ProductLine.class, idProductline);
		ProductLine salespersonObj = (ProductLine) obj;
		return salespersonObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
