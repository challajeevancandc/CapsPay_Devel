package com.capspay.service.system.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.system.TimeCardTypeDao;
import com.capspay.dto.system.TimeCardTypeDto;
import com.capspay.service.system.TimeCardTypeService;

@Service(value = "timeCardTypeService")
@Transactional
public class TimeCardTypeServiceImpl implements TimeCardTypeService {

	private static final Logger logger = LoggerFactory.getLogger(TimeCardTypeServiceImpl.class);

	@Autowired
	TimeCardTypeDao timeCardTypeDao;

	@Override
	@Transactional(readOnly = true)
	public List<TimeCardTypeDto> getTimeCardTypeList() throws Exception {
		logger.info("TimeCardTypeServiceImpl -> getTimeCardTypeList");
		try {
			return this.timeCardTypeDao.getTimeCardTypeList();
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setTimeCardTypeDao(TimeCardTypeDao timeCardTypeDao) {
		this.timeCardTypeDao = timeCardTypeDao;
	}

}
