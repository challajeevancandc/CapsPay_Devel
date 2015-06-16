package com.capspay.dao.setup.impl;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.model.setup.ContractWorkLocation;

@Repository
public class ContractWorkLocationDaoImpl implements ContractWorkLocationDao {

	@Autowired
	private SessionFactory sessionFactory;
	
	@Override
	@SuppressWarnings("unchecked")
	public List<ContractWorkLocation> getContractWorkLocationsList(String filterByParam,String orderByParam) {
		return (List<ContractWorkLocation>) this.sessionFactory.getCurrentSession().createCriteria(ContractWorkLocation.class).add(Restrictions.ne(filterByParam, 1)).addOrder(Order.asc(orderByParam)).list();
	}

	/**
	 * saving or update contract work location data to database .
	 */ 
	@Override
	public void saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation) {
		Session session = this.sessionFactory.getCurrentSession();
		session.saveOrUpdate(contractWorkLocation);
	}
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
