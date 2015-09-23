package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.SystemPrinterDao;
import com.capspay.model.setup.Office;
import com.capspay.model.system.SystemPrinter;

@Repository
public class SystemPrinterDaoImpl implements SystemPrinterDao {
	
	private static final Logger logger = LoggerFactory.getLogger(SystemPrinterDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * get all SystemPrinter values from database and assign it to list of
	 * SystemPrinter dtos.
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<SystemPrinter> getAllSystemPrintersList() {
		logger.info("SystemPrinterDaoImpl -> getAllSystemPrintersList");
		List<SystemPrinter> systemPrinter = new ArrayList<SystemPrinter>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(SystemPrinter.GET_ALL_SYSTEM_PRINTERS_LIST);
			systemPrinter = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return systemPrinter;
	}
	
	/**
	 * adding/updating/deleting  SystemPrinter values to database.
	 */

	@Override
	public SystemPrinter saveOrUpateSystemPrinters(SystemPrinter systemPrinter) {
		logger.info("SystemPrinterDaoImpl -> saveOrUpateSystemPrinters");
		try {
			systemPrinter = entityManager.merge(systemPrinter);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return systemPrinter;
	}

	/**
	 * Get office information based upon officeId
	 */
	
	@Override
	public Office getOfficeById(final Long officeId){
		logger.info("SystemPrinterDaoImpl -> getOfficeById");
		Office office = new Office();
		try {
			office = (Office)entityManager.find(Office.class, officeId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return office;
	}
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
