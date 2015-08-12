package com.capspay.dao.common.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.EmployeeType;
import com.capspay.model.common.State;

@Repository
public class CommonDaoImpl implements CommonDao {

	@Autowired
	private SessionFactory sessionFactory;

	/**
	 * to get the all country list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCountryList(String filterParam) {
		ArrayList<Object[]> countryArray = new ArrayList<Object[]>();
		try {
			List<Object[]> countryList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(Country.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("iso"))
									.add(Projections.property("name"))).list();
			Iterator<Object[]> it = countryList.iterator();
			while (it.hasNext()) {
				Object[] countryObj = (Object[]) it.next();
				countryArray.add(countryObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return countryArray;
	}

	/**
	 * to get the all state list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getStateList(String filterParam) {
		ArrayList<Object[]> stateArray = new ArrayList<Object[]>();
		try {
			List<Object[]> stateList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(State.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("state"))
									.add(Projections.property("name"))).list();
			Iterator<Object[]> it = stateList.iterator();
			while (it.hasNext()) {
				Object[] stateObj = (Object[]) it.next();
				stateArray.add(stateObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return stateArray;
	}

	/**
	 * to get the all DeductionClass combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getDeductionClassList(String filterParam) {
		ArrayList<Object[]> deductionClassArray = new ArrayList<Object[]>();
		try {
			List<Object[]> deductionClassList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(DeductionClass.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("symmetryTaxId"))
									.add(Projections.property("description")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("description"))
					.addOrder(Order.asc("symmetryTaxId"))
					.addOrder(Order.asc("id")).list();
			Iterator<Object[]> it = deductionClassList.iterator();
			while (it.hasNext()) {
				Object[] deductionClassObj = (Object[]) it.next();
				deductionClassArray.add(deductionClassObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionClassArray;
	}
	
	/**
	 * to get the all EmployeeType combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getEmployeeTypeComboList(String filterParam) {
		ArrayList<Object[]> employeeTypeArray = new ArrayList<Object[]>();
		try {
			List<Object[]> employeeTypeList = this.sessionFactory
					.getCurrentSession()
					.createCriteria(EmployeeType.class)
					.setProjection(
							Projections.projectionList()
									.add(Projections.property("id"))
									.add(Projections.property("employeeType"))
									.add(Projections.property("description")).add(Projections.property("isCorp")).add(Projections.property("allowFedW4Override")))
					.add(Restrictions.ne("deleted", 1))
					.addOrder(Order.asc("displayOrder")).list();
			Iterator<Object[]> it = employeeTypeList.iterator();
			while (it.hasNext()) {
				Object[] employeeTypeObj = (Object[]) it.next();
				employeeTypeArray.add(employeeTypeObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return employeeTypeArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
