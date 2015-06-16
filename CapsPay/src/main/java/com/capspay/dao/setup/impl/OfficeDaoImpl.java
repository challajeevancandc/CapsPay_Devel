package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.OfficeDao;
import com.capspay.model.setup.Office;

/**
 * DB layer for ax_office(offices) table
 * 
 * @author kshahu
 *
 */

@Repository
public class OfficeDaoImpl implements OfficeDao {

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Office> getOfficeList() {
		return (List<Office>) this.sessionFactory.getCurrentSession()
				.createCriteria(Office.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("officeAbrev")).list();
	}

	/**
	 * saving or update office data to database .
	 */
	@Override
	public Office saveOrUpdateOffice(Office office) {
		Serializable idOffice = null;
		Session session = this.sessionFactory.getCurrentSession();
		// session.saveOrUpdate(contract);
		// To update/delete Office if office id is already exist
		if (office.getId() != null) {
			session.update(office);
			idOffice = office.getId();
		} else { // save Office in case of new or copy
			idOffice = session.save(office);
		}
		Object obj = session.get(Office.class, idOffice);
		Office contractObj = (Office) obj;
		return contractObj;

	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
