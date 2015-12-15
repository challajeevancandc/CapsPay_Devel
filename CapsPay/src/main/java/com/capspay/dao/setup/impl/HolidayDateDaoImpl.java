package com.capspay.dao.setup.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.HolidayDateDao;
import com.capspay.dto.setup.HolidayDateDto;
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

	@Override
	public List<HolidayDateDto> getHolidayDateList(final Integer year) {
		logger.info("HolidayDateDaoImpl -> getHolidayDateList");
		return sessionTemplate.selectList("holidayDateSqlMap.getHolidayDateList", year);
	}

	@Override
	public HolidayDate saveOrUpdateHolidayDate(HolidayDate holidayDate) {
		logger.info("HolidayDateDaoImpl -> saveOrUpdateHolidayDate");
		holidayDate = entityManager.merge(holidayDate);
		return holidayDate;
	}

	@Override
	public void insertPreviousYearHolidayDates(Integer updateUser, Integer year) {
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
