package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.model.setup.ContractHireLocation;

@Repository
public class ContractHireLocationDaoImpl implements ContractHireLocationDao {
	private static final Logger logger = LoggerFactory
			.getLogger(ContractHireLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<ContractHireLocation> getContractHireLocationsList(
			String filterByParam, String orderByParam) {
		logger.info("ContractHireLocationDaoImpl -> getContractHireLocationsList");
		return (List<ContractHireLocation>) entityManager
				.createNamedQuery(ContractHireLocation.GET_CONTRACT_HIRE_LOCATION_LIST);
		/*
		 * return (List<ContractHireLocation>) this.sessionFactory
		 * .getCurrentSession().createCriteria(ContractHireLocation.class)
		 * .add(Restrictions.ne(filterByParam, 1))
		 * .addOrder(Order.asc(orderByParam)).list();
		 */
	}

	/**
	 * saving or update contract hire location data to database .
	 */

	@Override
	public void saveOrUpdateContractHireLocation(
			ContractHireLocation contractHireLocation) {
		/*
		 * Session session = this.sessionFactory.getCurrentSession();
		 * session.saveOrUpdate(contractHireLocation); }
		 * 
		 * public void setSessionFactory(SessionFactory sessionFactory) {
		 * this.sessionFactory = sessionFactory; }
		 */

	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
