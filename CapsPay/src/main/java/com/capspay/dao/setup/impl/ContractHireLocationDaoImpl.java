package com.capspay.dao.setup.impl;

import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.model.setup.ContractHireLocation;

@Repository
public class ContractHireLocationDaoImpl implements ContractHireLocationDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ContractHireLocationDaoImpl.class);

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<ContractHireLocation> getContractHireLocationsList(
			String filterByParam, String orderByParam) {
		logger.info("ContractHireLocationDaoImpl -> getContractHireLocationsList");
		return (List<ContractHireLocation>) this.sessionFactory
				.getCurrentSession().createCriteria(ContractHireLocation.class)
				.add(Restrictions.ne(filterByParam, 1))
				.addOrder(Order.asc(orderByParam)).list();
	}

	/**
	 * saving or update contract hire location data to database .
	 */

	@Override
	public void saveOrUpdateContractHireLocation(
			ContractHireLocation contractHireLocation) {
		Session session = this.sessionFactory.getCurrentSession();
		session.saveOrUpdate(contractHireLocation);
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
