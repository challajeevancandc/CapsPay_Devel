package com.capspay.dao.common.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.model.common.Country;
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.State;

@Repository
@SuppressWarnings("unchecked")
public class CommonDaoImpl<K, E> implements CommonDao {

	@PersistenceContext
	private EntityManager entityManager;
	
	protected Class<E> entityClass;

	/**
	 * to get the all country list
	 * 
	 * @author kshahu
	 */

	@Override
	public List<Country> getCountryList(String filterParam) {
		List<Country> countryList = new ArrayList<Country>();
		try {
			countryList =  this.entityManager.createNamedQuery(Country.GET_COUNTRY_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return countryList;
	}

	/**
	 * to get the all state list
	 * 
	 * @author kshahu
	 */

	@Override
	public List<State> getStateList(String filterParam) {
		List<State> stateList = new ArrayList<State>();
		try {
			stateList = this.entityManager.createNamedQuery(State.GET_STATE_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return stateList;
	}

	/**
	 * to get the all DeductionClass combo list
	 * 
	 * @author svangara
	 */
	@Override
	public List<DeductionClass> getDeductionClassComboList(String filterParam) {
		List<DeductionClass> deductionClassComboList = new ArrayList<DeductionClass>();
		try {
			deductionClassComboList = this.entityManager.createNamedQuery(DeductionClass.GET_DEDUCTION_CLASS_COMBO_LIST).getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return deductionClassComboList;
	}
	
	/**
	 * to get the all EmployeeType combo list
	 * 
	 * @author svangara
	 *//*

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
	}*/

	
	@Override
	public List<Object[]> getEmployeeTypeComboList(String filterParam) {
		// TODO Auto-generated method stub
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public <T> T  getEntityById(Class<T> entity, Long id) {
		return entityManager.find(entity, id);
	}

}
