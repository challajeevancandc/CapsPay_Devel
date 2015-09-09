package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.DiskFormatDao;
import com.capspay.model.setup.DiskFormat;

/**
 * DB layer for ax_disk_format(DiskFormat) table
 * 
 * @author svangara
 * 
 */
@Repository
public class DiskFormatDaoImpl implements DiskFormatDao {
	private static final Logger logger = LoggerFactory.getLogger(DiskFormatDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@Override
	@SuppressWarnings("unchecked")
	public List<DiskFormat> getDiskFormatList() {
		logger.info("DiskFormatDaoImpl -> getDiskFormatList");
		List<DiskFormat> diskFormatList = new ArrayList<DiskFormat>();
		try {
			Query resultQuery = entityManager.createNamedQuery(DiskFormat.GET_DISK_FORMAT_LIST);
			diskFormatList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return diskFormatList;
	}

	/**
	 * saving or update DiskFormat data to database .
	 */
	@Override
	public DiskFormat saveOrUpdateDiskFormat(DiskFormat diskFormat) {
		/*
		 * Serializable idDiskformat = null; Session session =
		 * this.sessionFactory.getCurrentSession();
		 * logger.info("DiskFormatDaoImpl -> saveOrUpdateDiskFormat"); try { //
		 * To update/delete DiskFormat if idDiskFormat is already exist if
		 * (diskFormat.getId() != null) {
		 * logger.info("DiskFormatDaoImpl -> Update DiskFormat");
		 * session.update(diskFormat); idDiskformat = diskFormat.getId(); } else
		 * { // save DiskFormat in case of new or copy
		 * logger.info("DiskFormatDaoImpl -> save DiskFormat"); idDiskformat =
		 * session.save(diskFormat); } } catch (Exception e) {
		 * e.printStackTrace(); } Object obj = session.get(DiskFormat.class,
		 * idDiskformat); DiskFormat diskFormatObj = (DiskFormat) obj;
		 */
		return null;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
