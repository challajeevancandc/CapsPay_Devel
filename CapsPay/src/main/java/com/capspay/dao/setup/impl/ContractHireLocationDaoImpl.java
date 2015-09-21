package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractHireLocationDao;
import com.capspay.model.setup.ContractHireLocation;

@Repository
public class ContractHireLocationDaoImpl implements ContractHireLocationDao {
	private static final Logger logger = LoggerFactory.getLogger(ContractHireLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<ContractHireLocation> getContractHireLocationsList(final Long contractId,final String filterByParam, final String orderByParam) {
		logger.info("ContractHireLocationDaoImpl -> getContractHireLocationsList");
		List<ContractHireLocation> contractHireLocationList = new ArrayList<ContractHireLocation>();
		Query query = entityManager.createNamedQuery(ContractHireLocation.GET_CONTRACT_HIRE_LOCATION_LIST);
//		query.setParameter("contractId", contractId);
		contractHireLocationList =  (List<ContractHireLocation>) query.getResultList();
		return contractHireLocationList;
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

	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
