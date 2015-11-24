package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.model.setup.HolidayDate;

/**
 * 
 * @author apuppala
 * 
 */
@Repository
public class HolidayDateDaoImpl implements HolidayDateDao {

	private static final Logger logger = LoggerFactory.getLogger(HolidayDateDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@SuppressWarnings("unchecked")
	@Override
	public List<HolidayDate> getHolidayDateList(final Integer year) {
		logger.info("HolidayDateDaoImpl -> getHolidayDateList");
		List<HolidayDate> holidayDateList = new ArrayList<HolidayDate>();
		Query query = entityManager.createNamedQuery(HolidayDate.GET_HOLIDAY_DATE_LIST);
		query.setParameter("year", year);
		holidayDateList = query.getResultList();
		return holidayDateList;
	}

	@Override
	public HolidayDate saveOrUpdateHolidayDate(HolidayDate holidayDate) {
		logger.info("HolidayDateDaoImpl -> saveOrUpdateHolidayDate");
		holidayDate = entityManager.merge(holidayDate);
		return holidayDate;
	}

	@Override
	public void insertPreviousYearHolidayDates(Long updateUser, Integer year) {
		logger.info("HolidayDateDaoImpl -> insertPreviousYearHolidayDates");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("updateUser", updateUser);
		parameter.put("year", year);
		sessionTemplate.insert("holidayDateSqlMap.insertPreviousYearHolidayDates", parameter);
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
