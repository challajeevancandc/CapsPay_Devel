package com.capspay.dao.setup.impl;

import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.SignatoryMaintenanceDao;
import com.capspay.model.setup.SignatoryMaintenance;

/**
 * DB layer for aa_signatory(SignatoryMaintenance) table
 * 
 * @author svangara
 * 
 */
@Repository
public class SignatoryMaintenanceDaoImpl implements SignatoryMaintenanceDao {
	private static final Logger logger = LoggerFactory
			.getLogger(SignatoryMaintenanceDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<SignatoryMaintenance> getSignatoryMaintenanceList(Long eorId) {
		logger.info("SignatoryMaintenanceDaoImpl -> getSignatoryMaintenanceList");
		Query resultQuery = entityManager.createNamedQuery(SignatoryMaintenance.GET_SIGNATORY_MAINTENANCE_LIST);
		resultQuery.setParameter("eorId", eorId);
		return (List<SignatoryMaintenance>) resultQuery.getResultList();
	}

	/**
	 * saving or update SignatoryMaintenance data to database .
	 */
	@Override
	public SignatoryMaintenance saveOrUpdateSignatoryMaintenance(
			SignatoryMaintenance signatoryMaintenance) {
		/*Serializable idsignatory = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("SignatoryMaintenanceDaoImpl -> saveOrUpdateSignatoryMaintenance");
		try {
			// To update/delete signatory if idsignatory is already exist
			if (signatoryMaintenance.getSignatoryId() != null) {
				logger.info("SignatoryMaintenanceDaoImpl -> Update SignatoryMaintenance");
				session.update(signatoryMaintenance);
				idsignatory = signatoryMaintenance.getSignatoryId();
			} else { // save signatory in case of new or copy
				logger.info("SignatoryMaintenanceDaoImpl -> save SignatoryMaintenance");
				Date today = new Date();
				signatoryMaintenance.setCreateDatetime(today);
				idsignatory = session.save(signatoryMaintenance);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(SignatoryMaintenance.class, idsignatory);
		SignatoryMaintenance signatoryMaintenanceObj = (SignatoryMaintenance) obj;
		return signatoryMaintenanceObj;*/
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
