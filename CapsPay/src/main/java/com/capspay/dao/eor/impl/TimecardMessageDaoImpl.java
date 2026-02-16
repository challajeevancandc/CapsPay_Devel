package com.capspay.dao.eor.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Date;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.model.timecard.TimecardHeader;
import com.capspay.utils.CommonUtil;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.eor.TimecardMessageDao;
import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.model.eor.TimecardMessage;
import org.springframework.transaction.annotation.Transactional;
import com.capspay.dao.common.CommonDao;

@Repository
public class TimecardMessageDaoImpl implements TimecardMessageDao {

	private static final Logger logger = LoggerFactory.getLogger(TimecardMessageDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Autowired
	private CommonDao commonDao;
	
	@Override
	public TimecardMessage insertTimecardMessageData(TimecardMessage timecardMessage) {
		logger.info("TimecardMessageDaoImpl -> insertTimecardMessageData");
		timecardMessage.setIsResolved(CommonUtil.nullCheck(timecardMessage.getIsResolved()));
		timecardMessage = entityManager.merge(timecardMessage);
		entityManager.flush();
		return timecardMessage;
	}
	
	@Override
	public boolean deleteTimecardMessage(Map<String, Object> params) {
		logger.info("TimecardMessageDaoImpl -> deleteTimecardMessageData");
		boolean result = true;
		try {
			sessionTemplate.update("timecardMessageSqlMap.deleteTimecardMessage", params);
		} catch (Exception e) {
			result = false;
		}
		return result;
	}
	
	@Override
	public boolean deleteTimecardFringeMessage(Map<String, Object> params) {
		logger.info("TimecardMessageDaoImpl -> deleteTimecardMessageData");
		boolean result = true;
		try {
			sessionTemplate.update("timecardMessageSqlMap.deleteTimecardFringeMessage", params);
		} catch (Exception e) {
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
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return timecardMessage;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

	@Override
	public List<String> getFpsTimecardWarningMessages(Integer timecardHeaderId){
		return sessionTemplate.selectList("timecardMessageSqlMap.getFpsTimecardWarningMessages", timecardHeaderId);
	}

	@Override
	public List<String> getFpsTimecardErrorMessages(Integer timecardHeaderId){
		return sessionTemplate.selectList("timecardMessageSqlMap.getFpsTimecardErrorMessages", timecardHeaderId);
	}

	@Override
	public List<String> checkUnresolvedMsgExists (Long timecardHeaderId, List<String> computeMessages) {
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("computeMessages", computeMessages);
		List<String> existingMessages = sessionTemplate.selectList("timecardMessageSqlMap.checkUnresolvedMsgExists", params);
		return (existingMessages == null || existingMessages.isEmpty()) ? new ArrayList<>() : existingMessages;
	}

	@Override
	@Transactional
	public void saveTimecardMessage(TimecardMessage timecardMessage) {		
		logger.info("TimecardMessageDaoImpl -> saveTimecardMessage");
		timecardMessage.setIsResolved(CommonUtil.nullCheck(timecardMessage.getIsResolved()));
		timecardMessage = entityManager.merge(timecardMessage);
		if("E".equalsIgnoreCase(timecardMessage.getSeverity())){
			TimecardHeader tch = commonDao.getEntityById(TimecardHeader.class ,timecardMessage.getTimecardHeaderId());
			if(CommonUtil.nullCheck(tch.getCalcError()) == 0){
				tch.setCalcError(1);
				tch.setUpdateUser(timecardMessage.getUpdateUser());
				tch.setUpdateDatetime(new Date());
				entityManager.merge(tch);
			}
		}
	}

	@Override
	@Transactional
    public void removeErrorMessage(Long timecardHeaderId){
		sessionTemplate.update("timecardMessageSqlMap.removeErrorMessage", timecardHeaderId);
	}
}
