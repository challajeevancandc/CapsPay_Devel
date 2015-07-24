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

import com.capspay.dao.setup.SalespersonDao;
import com.capspay.model.setup.Salesperson;

/**
 * DB layer for ax_salesperson(Salesperson) table
 * 
 * @author svangara
 * 
 */
@Repository
public class SalespersonDaoImpl implements SalespersonDao {
	private static final Logger logger = LoggerFactory
			.getLogger(SalespersonDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Salesperson> getSalespersonList() {
		logger.info("SalespersonDaoImpl -> getSalespersonList");
		return (List<Salesperson>) this.sessionFactory.getCurrentSession()
				.createCriteria(Salesperson.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("salespersonCode"))
				.addOrder(Order.asc("name")).addOrder(Order.asc("isActive"))
				.list();
	}

	/**
	 * saving or update Salesperson data to database .
	 */
	@Override
	public Salesperson saveOrUpdateSalesperson(Salesperson salesperson) {
		Serializable idSalesperson = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("SalespersonDaoImpl -> saveOrUpdateSalesperson");
		try {
			// To update/delete Salesperson if idSalesperson is already exist
			if (salesperson.getId() != null) {
				logger.info("SalespersonDaoImpl -> Update Salesperson");
				session.update(salesperson);
				idSalesperson = salesperson.getId();
			} else { // save Salesperson in case of new or copy
				logger.info("SalespersonDaoImpl -> save Salesperson");
				Date today = new Date();
				salesperson.setCreateDatetime(today);
				idSalesperson = session.save(salesperson);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(Salesperson.class, idSalesperson);
		Salesperson salespersonObj = (Salesperson) obj;
		return salespersonObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
