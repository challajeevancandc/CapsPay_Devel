package com.capspay.dao.setup.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.setup.DiskFormatDao;
import com.capspay.dto.setup.DiskFormatDto;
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
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	@SuppressWarnings("unchecked")
	public List<DiskFormat> getDiskFormatList() {
		logger.info("DiskFormatDaoImpl -> getDiskFormatList");
		List<DiskFormat> diskFormatList = new ArrayList<DiskFormat>();
		Query resultQuery = entityManager.createNamedQuery(DiskFormat.GET_DISK_FORMAT_LIST);
		diskFormatList = resultQuery.getResultList();
		return diskFormatList;
	}

	/**
	 * saving or update DiskFormat data to database .
	 */
	@Override
	public DiskFormat saveOrUpdateDiskFormat(DiskFormat diskFormat) {
		logger.info("DiskFormatDaoImpl -> saveOrUpdateDiskFormat");
		diskFormat = entityManager.merge(diskFormat);
		return diskFormat;
	}
	
	/**
	 * get all DiskFormat values from database for Combo
	 * 
	 */
	@Override
	public List<DiskFormatDto> getDiskFormatComboList() {
		logger.info("DiskFormatDaoImpl -> saveOrUpdateDiskFormat");
		List<DiskFormatDto> diskFormatList = new ArrayList<DiskFormatDto>();
		try {
			diskFormatList = sessionTemplate.selectList("diskFormatComboSqlMap.getDiskFormatComboList");
		} catch (Exception e) {
			e.printStackTrace();
		}
		return diskFormatList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
