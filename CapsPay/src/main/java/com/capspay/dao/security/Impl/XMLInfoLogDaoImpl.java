package com.capspay.dao.security.Impl;

import java.util.Date;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.security.XMLInfoLogDao;
import com.capspay.model.security.XMLInfoLog;

@Repository
public class XMLInfoLogDaoImpl implements XMLInfoLogDao {
private static final Logger logger = LoggerFactory.getLogger(XMLInfoLogDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public void saveXMLInfoLog(String xmlId, String xmlName) {
		logger.info("UserDaoImpl -> saveXMLInfoLog");
		XMLInfoLog XMLInfoLog = new XMLInfoLog();
		XMLInfoLog.setDeleted(0);
		XMLInfoLog.setUpdateDatetime(new Date());
		XMLInfoLog.setXmlId(xmlId);
		XMLInfoLog.setXmlName(xmlName);
		entityManager.merge(XMLInfoLog);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
