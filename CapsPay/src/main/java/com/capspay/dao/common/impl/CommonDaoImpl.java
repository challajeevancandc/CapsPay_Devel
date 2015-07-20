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
import com.capspay.model.common.DeductionClass;
import com.capspay.model.common.State;
import com.capspay.model.eor.GLAccount;
import com.capspay.model.setup.BenefitGroup;
import com.capspay.model.setup.CategoryType;
import com.capspay.model.setup.Contract;
import com.capspay.model.setup.CostGroup;
import com.capspay.model.setup.Office;
import com.capspay.model.setup.OverheadType;
import com.capspay.model.setup.Union;
import com.capspay.model.setup.WcCode;
import com.capspay.model.setup.WcGroup;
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

	@SuppressWarnings("unchecked")
	@Override
	public List<Object[]> getContractList(String filterByParam,
			String orderByParam1, String orderByParam2) {
		ArrayList<Object[]> contractArray = new ArrayList<Object[]>();
		List<Object[]> contractList = this.sessionFactory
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
		Iterator<Object[]>  it = contractList.iterator();
		while (it.hasNext()) {
			Object[] contractObj = (Object[]) it.next();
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
		List<Object[]> lookupList = this.sessionFactory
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
		Iterator<Object[]> it = lookupList.iterator();
		while (it.hasNext()) {
			Object[] lookupObj = (Object[]) it.next();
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
		List<Object[]> hireLocationList = this.sessionFactory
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
		Iterator<Object[]> it = hireLocationList.iterator();
		while (it.hasNext()) {
			Object[] hireLocationObj = (Object[]) it.next();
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
		List<Object[]> locationList = this.sessionFactory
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
		Iterator<Object[]> it = locationList.iterator();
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
		List<Object[]> officeList = this.sessionFactory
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
		Iterator<Object[]> it = officeList.iterator();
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

		List<Object[]> workStatusList = this.sessionFactory.getCurrentSession()
				.createCriteria(WorkStatus.class)
				.setProjection(Projections.distinct(projectionList))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("workStatusDesc")).list();
		Iterator<Object[]> it = workStatusList.iterator();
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
		List<Object[]> benefitGroupList = this.sessionFactory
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
		Iterator<Object[]> it = benefitGroupList.iterator();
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
		List<Object[]> holidayList = this.sessionFactory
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
		Iterator<Object[]> it = holidayList.iterator();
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
	
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getGLAccountList(String filterParam) {
		ArrayList<Object[]> glAccountArray = new ArrayList<Object[]>();
		ProjectionList projectionList = Projections.projectionList();
		// projectionList.add(Projections.property("id"));
		projectionList.add(Projections.property("glAcct"));
		projectionList.add(Projections.property("description"));

		List<Object[]> glAccountList = this.sessionFactory.getCurrentSession()
				.createCriteria(GLAccount.class)
				.setProjection(Projections.distinct(projectionList))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("glAcct"))
				.addOrder(Order.asc("description")).setFirstResult(0)
				.setMaxResults(50).list();

		Iterator<Object[]> it = glAccountList.iterator();
		while (it.hasNext()) {
			Object[] glAccountObj = (Object[]) it.next();
			glAccountArray.add(glAccountObj);
		}

		return glAccountArray;
	}

	/**
	 * to get the all CostGroup combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCostGroupList(Long ideor, String filterParam) {
		ArrayList<Object[]> costGroupArray = new ArrayList<Object[]>();
		List<Object[]> costGroupList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(CostGroup.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("costGroup"))
								.add(Projections.property("description"))
								.add(Projections.property("acctType")))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("costGroup")).list();
		Iterator<Object[]> it = costGroupList.iterator();
		while (it.hasNext()) {
			Object[] costGroupObj = (Object[]) it.next();
			costGroupArray.add(costGroupObj);
		}

		return costGroupArray;
	}

	/**
	 * to get the all CategoryType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getCategoryTypeList(Long ideor, String filterParam) {
		ArrayList<Object[]> categoryTypeArray = new ArrayList<Object[]>();
		List<Object[]> categoryTypeList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(CategoryType.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("catType"))
								.add(Projections.property("description")))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("catType"))
				.addOrder(Order.asc("description")).list();
		Iterator<Object[]> it = categoryTypeList.iterator();
		while (it.hasNext()) {
			Object[] categoryTypeObj = (Object[]) it.next();
			categoryTypeArray.add(categoryTypeObj);
		}

		return categoryTypeArray;
	}

	/**
	 * to get the all OverheadType combo list based on eor id
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOverheadTypeList(Long ideor, String filterParam) {
		ArrayList<Object[]> overheadTypeArray = new ArrayList<Object[]>();
		List<Object[]> overheadTypeList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(OverheadType.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("overheadType"))
								.add(Projections.property("description")))
				.add(Restrictions.eq("ideor", ideor))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("overheadType")).list();
		Iterator<Object[]> it = overheadTypeList.iterator();
		while (it.hasNext()) {
			Object[] overheadTypeObj = (Object[]) it.next();
			overheadTypeArray.add(overheadTypeObj);
		}

		return overheadTypeArray;
	}

	/**
	 * to get the all WcGroup combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWcGroupList(String filterParam) {
		ArrayList<Object[]> wcGroupArray = new ArrayList<Object[]>();
		List<Object[]> wcGroupList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(WcGroup.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("wcGroup"))
								.add(Projections.property("description"))
								.add(Projections.property("isExcludeCorp")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("wcGroup")).list();
		Iterator<Object[]> it = wcGroupList.iterator();
		while (it.hasNext()) {
			Object[] wcGroupObj = (Object[]) it.next();
			wcGroupArray.add(wcGroupObj);
		}

		return wcGroupArray;
	}

	/**
	 * to get the all WcCode combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getWcCodeList(String filterParam) {
		ArrayList<Object[]> wcCodeArray = new ArrayList<Object[]>();
		List<Object[]> wcCodeList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(WcCode.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("wcCode"))
								.add(Projections.property("description")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("wcCode"))
				.addOrder(Order.asc("description")).list();
		Iterator<Object[]> it = wcCodeList.iterator();
		while (it.hasNext()) {
			Object[] wcCodeObj = (Object[]) it.next();
			wcCodeArray.add(wcCodeObj);
		}

		return wcCodeArray;
	}

	/**
	 * to get the all Union combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getUnionList(String filterParam) {
		ArrayList<Object[]> unionArray = new ArrayList<Object[]>();
		List<Object[]> unionList = this.sessionFactory
				.getCurrentSession()
				.createCriteria(Union.class)
				.setProjection(
						Projections.projectionList()
								.add(Projections.property("id"))
								.add(Projections.property("unionId"))
								.add(Projections.property("description"))
								.add(Projections.property("parentUnion")))
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("unionId")).list();
		Iterator<Object[]> it = unionList.iterator();
		while (it.hasNext()) {
			Object[] unionObj = (Object[]) it.next();
			unionArray.add(unionObj);
		}

		return unionArray;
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
				.addOrder(Order.asc("symmetryTaxId")).addOrder(Order.asc("id"))
				.list();
		Iterator<Object[]> it = deductionClassList.iterator();
		while (it.hasNext()) {
			Object[] deductionClassObj = (Object[]) it.next();
			deductionClassArray.add(deductionClassObj);
		}

		return deductionClassArray;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}

}
