package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.model.setup.HolidayDate;
/**
 * DB layer for su_holiday_date(HolidayDate) table
 * 
 * @author apuppala
 * 
 */
@Repository
public class HolidayDateDaoImpl implements HolidayDateDao {
	
	private static final Logger logger = LoggerFactory.getLogger(HolidayDateDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@SuppressWarnings("unchecked")
	@Override
	public List<HolidayDate> getHolidayDateList(final Integer year) {
		logger.info("HolidayDateDaoImpl -> getHolidayDateList");
		List<HolidayDate> holidayDateList = new ArrayList<HolidayDate>();
		/*try {
			Query resultQuery = entityManager.createNativeQuery("SELECT effective_date FROM hg_rule_header WHERE deleted = 0 AND idhg_rule = :otRuleId ORDER BY effective_date DESC ");
			resultQuery.setParameter("year", year);
			holidayDateList = (List<HolidayDate>) resultQuery.getResultList();
		}*/
		try {
			Query query = entityManager.createNamedQuery(HolidayDate.GET_HOLIDAY_DATE_LIST);
			query.setParameter("year", year);
			holidayDateList =  query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return holidayDateList;
	}

	@Override
	public HolidayDate saveOrUpdateHolidayDate(HolidayDate holidayDate) {
		logger.info("HolidayDateDaoImpl -> saveOrUpdateHolidayDate");
		holidayDate = entityManager.merge(holidayDate);
		return holidayDate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
