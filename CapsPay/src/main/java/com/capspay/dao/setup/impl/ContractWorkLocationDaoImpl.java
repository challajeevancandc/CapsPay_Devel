package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractWorkLocationDao;
import com.capspay.model.setup.ContractWorkLocation;

@Repository
public class ContractWorkLocationDaoImpl implements ContractWorkLocationDao {
	private static final Logger logger = LoggerFactory.getLogger(ContractWorkLocationDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<ContractWorkLocation> getContractWorkLocationsList(int id,
			String filterByParam, String orderByParam) {
		logger.info("ContractWorkLocationDaoImpl -> getContractWorkLocationsList");
		return (List<ContractWorkLocation>) entityManager.createNamedQuery(ContractWorkLocation.GET_CONTRACT_WORK_LOCATION_LIST).getResultList();
		/*
		 * return (List<ContractWorkLocation>) this.sessionFactory
		 * .getCurrentSession().createCriteria(ContractWorkLocation.class)
		 * .add(Restrictions.eq("idContract", id)).list();
		 */
	}

	/**
	 * saving or update contract work location data to database .
	 */
	@Override
	public ContractWorkLocation saveOrUpdateContractWorkLocation(
			ContractWorkLocation contractWorkLocation) {
		/*
		 * Serializable idContractWorkLocation = null; Session session =
		 * this.sessionFactory.getCurrentSession(); logger.info(
		 * "ContractWorkLocationDaoImpl -> saveOrUpdateContractWorkLocation");
		 * try { // To update/delete contract work location if
		 * contractworklocation // id is // already exist if
		 * (contractWorkLocation.getId() != null) {
		 * logger.info("ContractWorkLocationDaoImpl -> Update ContractWorkLocation"
		 * ); session.update(contractWorkLocation); idContractWorkLocation =
		 * contractWorkLocation.getId(); } else { // save contract in case of
		 * new or copy
		 * logger.info("ContractWorkLocationDaoImpl -> save ContractWorkLocation"
		 * ); idContractWorkLocation = session.save(contractWorkLocation); } }
		 * catch (Exception e) { e.printStackTrace(); } Object obj =
		 * session.get(ContractWorkLocation.class, idContractWorkLocation);
		 * ContractWorkLocation contractWorkLocationObj = (ContractWorkLocation)
		 * obj;
		 */
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
