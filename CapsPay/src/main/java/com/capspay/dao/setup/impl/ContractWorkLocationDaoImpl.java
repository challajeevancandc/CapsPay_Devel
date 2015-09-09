package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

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
	public List<ContractWorkLocation> getContractWorkLocationsList(int contractId,
			String filterByParam, String orderByParam) {
		logger.info("ContractWorkLocationDaoImpl -> getContractWorkLocationsList");
		List<ContractWorkLocation> contractWorkLocationList = new ArrayList<ContractWorkLocation>();
		Query query;
		try {
			query = entityManager.createNamedQuery(ContractWorkLocation.GET_CONTRACT_WORK_LOCATION_LIST,ContractWorkLocation.class);
			query.setParameter("contractId", contractId);
			contractWorkLocationList = query.getResultList();
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		}
		
		return contractWorkLocationList;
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
