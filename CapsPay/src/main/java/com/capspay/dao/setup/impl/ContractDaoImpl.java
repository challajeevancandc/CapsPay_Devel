package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.ContractDao;
import com.capspay.model.setup.Contract;

/**
 * DB layer for hg_contract(contracts) table
 * 
 * @author kshahu
 *
 */
@Repository
public class ContractDaoImpl implements ContractDao {

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Contract> getContractList() {
		return (List<Contract>) this.sessionFactory.getCurrentSession()
				.createCriteria(Contract.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("contractName"))
				.addOrder(Order.asc("description")).list();
	}

	/**
	 * saving or update contract data to database .
	 */
	@Override
	public Contract saveOrUpdateContract(Contract contract) {
		Serializable idContract = null;
		Session session = this.sessionFactory.getCurrentSession();
		// session.saveOrUpdate(contract);
		// To update/delete contract if contract id is already exist
		if (contract.getId() != null) {
			session.update(contract);
			idContract = contract.getId();
		} else { // save contract in case of new or copy
			idContract = session.save(contract);
		}
		// idContract=session.save(contract);
		Object obj = session.get(Contract.class, idContract);
		Contract contractObj = (Contract) obj;
		return contractObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
