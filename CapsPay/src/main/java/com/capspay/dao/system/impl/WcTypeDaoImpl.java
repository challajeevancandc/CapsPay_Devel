package com.capspay.dao.system.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WcTypeDao;
import com.capspay.model.system.WcType;

/**
 * DB layer for the ax_work_comp_def table
 * 
 * @author svangara
 *
 */

@Repository
public class WcTypeDaoImpl implements WcTypeDao {

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<WcType> getAllWcTypeList(String contractType) {
		return (List<WcType>) this.sessionFactory.getCurrentSession()
				.createCriteria(WcType.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("contractType", contractType)).list();
	}
	
	/**
	 * saving or update Wc Type data to database .
	 */
	@Override
	public WcType saveOrUpdateWcType(WcType wcType) {
		Serializable idWorkCompdef = null;
		Session session = this.sessionFactory.getCurrentSession();
		// To update/delete wctype if id is already exist
				if (wcType.getId() != null) {
					session.update(wcType);
					idWorkCompdef = wcType.getId();
				} else { // save wctype in case of new or copy
					idWorkCompdef = session.save(wcType);
				}
				Object obj = session.get(WcType.class, idWorkCompdef);
				WcType wcTypeObj = (WcType) obj;
				return wcTypeObj;
	}
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
