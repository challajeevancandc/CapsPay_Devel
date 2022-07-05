package com.capspay.dao.system.impl;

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

import com.capspay.dao.system.SystemPrinterDao;
import com.capspay.dto.system.SystemPrinterDto;
import com.capspay.model.setup.Office;
import com.capspay.model.system.SystemPrinter;

@Repository
public class SystemPrinterDaoImpl implements SystemPrinterDao {

	private static final Logger logger = LoggerFactory.getLogger(SystemPrinterDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<SystemPrinterDto> getAllSystemPrintersList() {
		logger.info("SystemPrinterDaoImpl -> getAllSystemPrintersList");
		List<SystemPrinterDto> systemPrinter = new ArrayList<SystemPrinterDto>();
		systemPrinter = sessionTemplate.selectList("systemPrinterSqlMap.getAllSystemPrintersList");
		return systemPrinter;
	}

	@Override
	public SystemPrinter saveOrUpateSystemPrinters(SystemPrinter systemPrinter) {
		logger.info("SystemPrinterDaoImpl -> saveOrUpateSystemPrinters");
		systemPrinter = entityManager.merge(systemPrinter);
		return systemPrinter;
	}

	@Override
	public Office getOfficeById(final Integer officeId) {
		logger.info("SystemPrinterDaoImpl -> getOfficeById");
		Office office = new Office();
		office = (Office) entityManager.find(Office.class, officeId);
		return office;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	@Override
	public List<SystemPrinterDto> getCheckPrinterListByOfficeId(int officeId, String printerType) throws Exception {
		logger.info("SystemPrinterDaoImpl -> getCheckPrinterList");
		List<SystemPrinterDto> checkPrinterList = null;
		Map<String,Integer> params = new HashMap<String,Integer>();
		if(printerType.equals("reportPrinter"))
			params.put("reportPrinter",1);
		else
			params.put("checkPrinter",1);
		params.put("officeId",officeId);
		try {
			checkPrinterList = this.sessionTemplate.selectList("checkPrintSqlMap.getCheckPrinterListByOfficeId", params);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return checkPrinterList;
	}

}
