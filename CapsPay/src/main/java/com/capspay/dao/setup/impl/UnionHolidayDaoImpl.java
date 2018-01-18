package com.capspay.dao.setup.impl;

import java.util.ArrayList;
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

import com.capspay.dao.setup.UnionHolidayDao;
import com.capspay.dto.setup.UnionHolidayDto;
import com.capspay.model.setup.UnionHoliday;

/**
 * @author apuppala
 * 
 */
@Repository
public class UnionHolidayDaoImpl implements UnionHolidayDao {

	private static final Logger logger = LoggerFactory.getLogger(UnionHolidayDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<UnionHolidayDto> getUnionHolidayList(final Integer contractId,final Integer unionLocalId) {
		logger.info("UnionHolidayDaoImpl -> getUnionHolidayList");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("unionLocalId", (unionLocalId == null || unionLocalId == 0) ? null : unionLocalId);
		unionHolidayDtoList = sessionTemplate.selectList("unionHolidaySqlMap.getUnionHolidayList", params);
		return unionHolidayDtoList;
	}

	@Override
	public UnionHoliday saveOrUpdateUnionHoliday(UnionHoliday unionHoliday) {
		logger.info("UnionHolidayDaoImpl -> saveOrUpdateUnionHoliday");
		unionHoliday = entityManager.merge(unionHoliday);
		return unionHoliday;
	}

	@Override
	public UnionHolidayDto getUnionHolidayListById(Integer unionHolidayId) {
		logger.info("UnionHolidayDaoImpl -> getUnionHolidayListById");
		UnionHolidayDto unionHolidayDto = new UnionHolidayDto();
		unionHolidayDto = sessionTemplate.selectOne("unionHolidaySqlMap.getUnionHolidayListById", unionHolidayId);
		return unionHolidayDto;
	}

	@Override
	public UnionHolidayDto addHolidayGroup(Integer contractId, Integer unionLocalId, Integer holidayGroup) {
		logger.info("UnionHolidayDaoImpl -> addHolidayGroup");
		Map<String, Object> parameter = new HashMap<String, Object>();
		parameter.put("contractId", contractId);
		parameter.put("unionLocalId", unionLocalId);
		parameter.put("holidayGroup", holidayGroup);
		sessionTemplate.insert("unionHolidaySqlMap.addHolidayGroup", parameter);
		return null;
	}
	
	@Override
	public List<UnionHolidayDto> getUnionHolidayCombo(final Integer contractId,final Integer unionLocalId) {
		logger.info("UnionHolidayDaoImpl -> getUnionHolidayCombo");
		List<UnionHolidayDto> unionHolidayDtoList = new ArrayList<UnionHolidayDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("contractId", contractId);
		params.put("unionLocalId", (unionLocalId == null || unionLocalId == 0) ? null : unionLocalId);
		unionHolidayDtoList = sessionTemplate.selectList("unionHolidaySqlMap.getUnionHolidayCombo", params);
		return unionHolidayDtoList;
	}
}
