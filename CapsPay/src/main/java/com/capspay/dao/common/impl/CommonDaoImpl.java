package com.capspay.dao.common.impl;

import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projection;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.Office;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.Location;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.WorkStatus;

@Repository
public class CommonDaoImpl implements CommonDao {

	@Autowired
	private SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<Contract> getContractList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		return (List<Contract>) this.sessionFactory.getCurrentSession()
				.createCriteria(Contract.class)
				.add(Restrictions.ne(filterByParam, 1))
				.addOrder(Order.asc(orderByParam1))
				.addOrder(Order.asc(orderByParam2)).list();
	}

	/**
	 * This is common code to get the list of values of lookup table for combo
	 * field based upon some filter criteria
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Lookup> getLookupComboList(String filterParam) {
		return (List<Lookup>) this.sessionFactory.getCurrentSession()
				.createCriteria(Lookup.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("lookupName", filterParam))
				.addOrder(Order.asc("lookupName")).addOrder(Order.asc("value"))
				.list();
	}

	/**
	 * to get the all country list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Country> getCountryList(String filterParam) {
		return (List<Country>) this.sessionFactory.getCurrentSession()
				.createCriteria(Country.class).list();
	}

	/**
	 * to get the all hire location list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<HireLocation> getHireLocationList(String filterParam) {
		return (List<HireLocation>) this.sessionFactory.getCurrentSession()
				.createCriteria(HireLocation.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("hireLocationName"))
				.addOrder(Order.asc("hireLocationCode")).list();
	}

	/**
	 * to get the all state list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<State> getStateList(String filterParam) {
		return (List<State>) this.sessionFactory.getCurrentSession()
				.createCriteria(State.class).list();
	}

	/**
	 * to get the all Location list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Location> getLocationList(String filterParam) {
		return (List<Location>) this.sessionFactory.getCurrentSession()
				.createCriteria(Location.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("locCode")).addOrder(Order.asc("locName"))
				.list();
	}
	
	/**
	 * to get the all Office list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Office> getOfficeList(String filterParam) {
		return (List<Office>) this.sessionFactory.getCurrentSession()
				.createCriteria(Office.class)
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("virtualOffice", 0))
				.addOrder(Order.asc("officeAbrev")).list();
	}
	
	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<WorkStatus> getWorkStatusListByDistinctStatus(String filterParam) {
		return (List<WorkStatus>) this.sessionFactory.getCurrentSession()
				.createCriteria(WorkStatus.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("workStatusDesc")).list();
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
