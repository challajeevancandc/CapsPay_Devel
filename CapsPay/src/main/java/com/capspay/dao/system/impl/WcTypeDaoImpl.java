package com.capspay.dao.system.impl;

import java.util.List;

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
				.add(Restrictions.ne("deleted", 1)).add(Restrictions.eq("contractType", contractType)).list();
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
