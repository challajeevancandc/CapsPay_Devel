package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.model.eor.TimecardMessage;

@Repository
public class TimecardMessageDaoImpl implements TimecardMessageDao {

	private static final Logger logger = LoggerFactory.getLogger(TimecardMessageDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public TimecardMessage insertTimecardMessageData(TimecardMessage timecardMessage) {
		logger.info("TimecardMessageDaoImpl -> insertTimecardMessageData");
		TimecardMessage result = null;
		timecardMessage.setIsDeleted(0);
		timecardMessage.setCreatedOn(new Date());
		try {
			result = entityManager.merge(timecardMessage);
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
		}
		return result;
	}
	
	@Override
	public boolean deleteTimecardMessage(Map<String, Object> params) {
		logger.info("TimecardMessageDaoImpl -> deleteTimecardMessageData");
		boolean result = true;
		try {
			sessionTemplate.update("timecardMessageSqlMap.deleteTimecardMessage", params);
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
			result = false;
		}
		return result;
	}
	
	public List<TimeCardMessageDto> getTimecardMessagesList(Integer timecardHeaderId) {
		logger.info("TimecardMessageDaoImpl -> getTimecardMessagesList");
		
		List<TimeCardMessageDto> timecardMessage = new ArrayList<TimeCardMessageDto>();
		
		try {
			timecardMessage =  sessionTemplate.selectList("timecardMessageSqlMap.getTimecardMessagesList", timecardHeaderId);
					
		} catch (Exception e) {
			logger.info(e.getLocalizedMessage());
			e.printStackTrace();
		}
		return timecardMessage;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
