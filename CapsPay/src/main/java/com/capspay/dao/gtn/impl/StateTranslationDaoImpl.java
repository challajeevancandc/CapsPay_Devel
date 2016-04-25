package com.capspay.dao.gtn.impl;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.gtn.StateTranslationDao;
import com.capspay.dto.gtn.StateTranslationData;

public class StateTranslationDaoImpl implements StateTranslationDao {
	
	private static final Logger logger = LoggerFactory.getLogger(StateTranslationDaoImpl.class);
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<StateTranslationData> getStateTranslationList() {
		logger.info("StateTranslationDaoImpl -> getStateTranslationList");
		return sessionTemplate.selectList("stateTranslationSqlMap.getStateTranslationList");
	}

}
