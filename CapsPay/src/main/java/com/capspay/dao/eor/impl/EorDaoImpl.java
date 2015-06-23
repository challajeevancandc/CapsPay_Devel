package com.capspay.dao.eor.impl;

import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.EorDao;
import com.capspay.model.eor.Eor;

@Repository
public class EorDaoImpl implements EorDao {

	@Autowired
	private SessionFactory sessionFactory;

	/**
	 * This is common code to get the list of values of EOR table for combo
	 * field based upon some filter criteria
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Eor> getEorComboList(String filterParam) {
		return (List<Eor>) this.sessionFactory.getCurrentSession()
				.createCriteria(Eor.class).add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("corpCode")).list();
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
