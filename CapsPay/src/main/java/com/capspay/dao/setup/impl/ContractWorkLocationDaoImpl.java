package com.capspay.dao.setup.impl;

import java.io.Serializable;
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
	public List<ContractWorkLocation> getContractWorkLocationsList(int id, String filterByParam,String orderByParam) {
		return (List<ContractWorkLocation>) this.sessionFactory.getCurrentSession().createCriteria(ContractWorkLocation.class).add(Restrictions.eq("idContract", id)).list();
	}

	/**
	 * saving or update contract work location data to database .
	 */
	@Override
	public ContractWorkLocation saveOrUpdateContractWorkLocation(ContractWorkLocation contractWorkLocation) {
		Serializable idContractWorkLocation = null;
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete contract work location if contractworklocation id is already exist
		if (contractWorkLocation.getId() != null) {
			session.update(contractWorkLocation);
			idContractWorkLocation = contractWorkLocation.getId();
		} else { // save contract in case of new or copy
			idContractWorkLocation = session.save(contractWorkLocation);
		}
		Object obj = session.get(ContractWorkLocation.class, idContractWorkLocation);
		ContractWorkLocation contractWorkLocationObj = (ContractWorkLocation) obj;
		return contractWorkLocationObj;
	}
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
