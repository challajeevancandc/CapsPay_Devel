package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.Date;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<SignatoryMaintenance> getSignatoryMaintenanceList(Long ideor) {
		logger.info("SignatoryMaintenanceDaoImpl -> getSignatoryMaintenanceList");
		return (List<SignatoryMaintenance>) this.sessionFactory
				.getCurrentSession().createCriteria(SignatoryMaintenance.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("ideor", ideor)).list();
	}

	/**
	 * saving or update SignatoryMaintenance data to database .
	 */
	@Override
	public SignatoryMaintenance saveOrUpdateSignatoryMaintenance(
			SignatoryMaintenance signatoryMaintenance) {
		Serializable idsignatory = null;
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
		return signatoryMaintenanceObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
