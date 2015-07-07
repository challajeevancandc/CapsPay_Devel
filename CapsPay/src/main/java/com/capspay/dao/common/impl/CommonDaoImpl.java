package com.capspay.dao.common.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.ProjectionList;
import org.hibernate.criterion.Projections;
import org.hibernate.criterion.Restrictions;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.common.CommonDao;
import com.capspay.model.common.Country;
import com.capspay.model.common.State;
import com.capspay.model.eor.GLAccount;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.Office;
import com.capspay.model.system.HireLocation;
import com.capspay.model.system.HolidayDefinition;
import com.capspay.model.system.Location;
import com.capspay.model.system.Lookup;
import com.capspay.model.system.WorkStatus;

@Repository
public class CommonDaoImpl implements CommonDao {

	@Autowired
	private SessionFactory sessionFactory;

	/**
	 * to get the all Contract list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getContractList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		ArrayList<Object[]> contractArray = new ArrayList<Object[]>();
		List contractList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Contract.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("contractName"))
								.add(Projections.property("contractType"))
								.add(Projections.property("isHideDriveTime")))
				.add(Restrictions.ne(filterByParam, 1))
				.addOrder(Order.asc(orderByParam1))
				.addOrder(Order.asc(orderByParam2)).list();
		Iterator i = contractList.iterator();
		while (i.hasNext()) {
			Object[] contractObj = (Object[]) i.next();
			contractArray.add(contractObj);
		}
		return contractArray;
	}

	/**
	 * This is common code to get the list of values of lookup table for combo
	 * field based upon some filter criteria
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getLookupComboList(String filterParam) {
		ArrayList<Object[]> lookupArray = new ArrayList<Object[]>();
		List lookupList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Lookup.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("lookupName"))
								.add(Projections.property("value"))
								.add(Projections.property("description")))
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("lookupName", filterParam))
				.addOrder(Order.asc("lookupName")).addOrder(Order.asc("value"))
				.list();
		Iterator i = lookupList.iterator();
		while (i.hasNext()) {
			Object[] lookupObj = (Object[]) i.next();
			lookupArray.add(lookupObj);
		}
		return lookupArray;
	}

	/**
	 * to get the all hire location list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getHireLocationList(String filterParam) {
		ArrayList<Object[]> hireLocationArray = new ArrayList<Object[]>();
		List hireLocationList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(HireLocation.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("hireLocationCode"))
								.add(Projections.property("hireLocationName")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("hireLocationName"))
				.addOrder(Order.asc("hireLocationCode")).list();
		Iterator i = hireLocationList.iterator();
		while (i.hasNext()) {
			Object[] hireLocationObj = (Object[]) i.next();
			hireLocationArray.add(hireLocationObj);
		}
		return hireLocationArray;
	}

	/**
	 * to get the all country list
	 * 
	 * @author kshahu
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCountryList(String filterParam) {
		ArrayList<Object[]> countryArray = new ArrayList<Object[]>();
		List countryList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Country.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("iso"))
								.add(Projections.property("name"))).list();
		Iterator i = countryList.iterator();
		while (i.hasNext()) {
			Object[] countryObj = (Object[]) i.next();
			countryArray.add(countryObj);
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
		List stateList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(State.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("state"))
								.add(Projections.property("name"))).list();
		Iterator i = stateList.iterator();
		while (i.hasNext()) {
			Object[] stateObj = (Object[]) i.next();
			stateArray.add(stateObj);
		}
		return stateArray;
	}

	/**
	 * to get the all Location list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getLocationList(String filterParam) {
		ArrayList<Object[]> arrayLocation = new ArrayList<Object[]>();
		List locationList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Location.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("locCode"))
								.add(Projections.property("locName")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("locCode")).addOrder(Order.asc("locName"))
				.list();
		Iterator it = locationList.iterator();
		while (it.hasNext()) {
			Object[] locationObj = (Object[]) it.next();
			arrayLocation.add(locationObj);
		}

		return arrayLocation;
	}

	/**
	 * to get the all Office list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOfficeList(String filterParam) {
		ArrayList<Object[]> officeArray = new ArrayList<Object[]>();
		List officeList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Office.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("officeName"))
								.add(Projections.property("officeAbrev"))
								.add(Projections.property("virtualOffice")))
				.add(Restrictions.ne("deleted", 1))
				.add(Restrictions.eq("virtualOffice", 0))
				.addOrder(Order.asc("officeAbrev")).list();
		Iterator it = officeList.iterator();
		while (it.hasNext()) {
			Object[] officeObj = (Object[]) it.next();
			officeArray.add(officeObj);
		}

		return officeArray;
	}

	/**
	 * to get the all Work Status List By Distinct Status
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWorkStatusListByDistinctStatus(String filterParam) {
		ArrayList<Object[]> workStatusArray = new ArrayList<Object[]>();
		ProjectionList projectionList = Projections.projectionList();
		// projectionList.add(Projections.property("id"));
		projectionList.add(Projections.property("workStatusDesc"));
		projectionList.add(Projections.property("workStatus"));

		List workStatusList = this.sessionFactory.getCurrentSession()
				.createCriteria(WorkStatus.class)
				.setProjection(Projections.distinct(projectionList))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("workStatusDesc")).list();
		Iterator it = workStatusList.iterator();
		while (it.hasNext()) {
			Object[] workStatusObj = (Object[]) it.next();
			workStatusArray.add(workStatusObj);
		}

		return workStatusArray;
	}

	/**
	 * to get the all BenefitGroup list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getBenefitGroupList(String filterParam) {
		ArrayList<Object[]> benefitGroupArray = new ArrayList<Object[]>();
		List benefitGroupList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(BenefitGroup.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("benefitGroup"))
								.add(Projections.property("description")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("benefitGroup"))
				.addOrder(Order.asc("description")).list();
		Iterator it = benefitGroupList.iterator();
		while (it.hasNext()) {
			Object[] benefitGroupObj = (Object[]) it.next();
			benefitGroupArray.add(benefitGroupObj);
		}

		return benefitGroupArray;
	}

	/**
	 * to get the all HolidayDefinition combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getHolidayList(String filterParam) {
		ArrayList<Object[]> holidayArray = new ArrayList<Object[]>();
		List holidayList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(HolidayDefinition.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("holidayCode"))
								.add(Projections.property("holidayName"))
								.add(Projections.property("holidayOrder")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("holidayOrder")).list();
		Iterator it = holidayList.iterator();
		while (it.hasNext()) {
			Object[] holidayObj = (Object[]) it.next();
			holidayArray.add(holidayObj);
		}

		return holidayArray;
	}

	/**
	 * to get the all GLAccount combo list
	 * 
	 * @author svangara
	 */

	public List<Object[]> getGLAccountList(String filterParam) {
		ArrayList<Object[]> glAccountArray = new ArrayList<Object[]>();
		ProjectionList projectionList = Projections.projectionList();
		// projectionList.add(Projections.property("id"));
		projectionList.add(Projections.property("glAcct"));
		projectionList.add(Projections.property("description"));
		
		List glAccountList = this.sessionFactory.getCurrentSession()
				.createCriteria(GLAccount.class)
				.setProjection(Projections.distinct(projectionList))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("glAcct"))
				.addOrder(Order.asc("description"))
				.setFirstResult(0).setMaxResults(50)
				.list();
		
		Iterator it = glAccountList.iterator();
		while (it.hasNext()) {
			Object[] glAccountObj = (Object[]) it.next();
			glAccountArray.add(glAccountObj);
		}

		return glAccountArray;
	}
	
	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
