package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;
import com.capspay.dao.setup.OfficeDao;
import com.capspay.model.setup.Office;

/**
 * DB layer for ax_office(offices) table
 * 
 * @author pdevi
 * 
 */

@Repository
public class OfficeDaoImpl implements OfficeDao {
	private static final Logger logger = LoggerFactory
			.getLogger(OfficeDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<Office> getOfficeList() {
		logger.info("OfficeDaoImpl -> getOfficeList");
		return (List<Office>) entityManager
				.createNamedQuery(Office.GET_OFFICE_LIST);
		/*
		 * return (List<Office>) this.sessionFactory.getCurrentSession()
		 * .createCriteria(Office.class) .add(Restrictions.ne("deleted", 1))
		 * .addOrder(Order.asc("officeAbrev")).list();
		 */
	}

	/**
	 * saving or update office data to database .
	 */
	@Override
	public Office saveOrUpdateOffice(Office office) {
		/*
		 * Serializable idOffice = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("OfficeDaoImpl -> saveOrUpdateOffice"); //
		 * session.saveOrUpdate(contract); try { // To update/delete Office if
		 * office id is already exist if (office.getId() != null) {
		 * logger.info("OfficeDaoImpl -> Update Office");
		 * session.update(office); idOffice = office.getId(); } else { // save
		 * Office in case of new or copy
		 * logger.info("OfficeDaoImpl -> save Office"); idOffice =
		 * session.save(office); } } catch (Exception e) { e.printStackTrace();
		 * } Object obj = session.get(Office.class, idOffice); Office
		 * contractObj = (Office) obj; return contractObj;
		 */
		return null;
	}

	/**
	 * to get the all Office Combo list
	 * 
	 * @author svangara
	 */

	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getOfficeComboList(Integer isVirtualOffice) {
		ArrayList<Object[]> officeArray = new ArrayList<Object[]>();
		logger.info("OfficeDaoImpl -> getOfficeComboList");
		try {
			return (List<Object[]>) entityManager
					.createNamedQuery(Office.GET_OFFICE_COMBO_LIST);
			// return (officeArray)
			// entityManager.createNamedQuery(officeArray.GET_OFFICE_COMBO_LIST);
			/*
			 * Criteria criteria=this.sessionFactory .getCurrentSession()
			 * .createCriteria(Office.class); criteria.setProjection(
			 * Projections.projectionList() .add(Projections.property("id"))
			 * .add(Projections.property("officeName"))
			 * .add(Projections.property("officeAbrev"))
			 * .add(Projections.property
			 * ("virtualOffice"))).add(Restrictions.ne("deleted", 1));
			 * if(isVirtualOffice != null){
			 * criteria.add(Restrictions.eq("virtualOffice", isVirtualOffice));
			 * } List<Object[]> officeList =
			 * criteria.addOrder(Order.asc("officeAbrev")).list();
			 * 
			 * 
			 * List<Object[]> officeList = this.sessionFactory
			 * .getCurrentSession() .createCriteria(Office.class)
			 * .setProjection( Projections.projectionList()
			 * .add(Projections.property("id"))
			 * .add(Projections.property("officeName"))
			 * .add(Projections.property("officeAbrev"))
			 * .add(Projections.property("virtualOffice")))
			 * .add(Restrictions.ne("deleted", 1))
			 * .add(Restrictions.eq("virtualOffice", 0))
			 * .addOrder(Order.asc("officeAbrev")).list(); Iterator<Object[]> it
			 * = officeList.iterator(); while (it.hasNext()) { Object[]
			 * officeObj = (Object[]) it.next(); officeArray.add(officeObj); }
			 */
		} catch (Exception e) {
			e.printStackTrace();
		}
		return officeArray;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
