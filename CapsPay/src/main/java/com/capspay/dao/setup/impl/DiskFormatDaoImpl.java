package com.capspay.dao.setup.impl;

import java.io.Serializable;
import java.util.List;

import org.hibernate.Session;
import org.hibernate.SessionFactory;
import org.hibernate.criterion.Order;
import org.hibernate.criterion.Restrictions;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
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
	private static final Logger logger = LoggerFactory
			.getLogger(DiskFormatDaoImpl.class);

	@Autowired
	SessionFactory sessionFactory;

	@Override
	@SuppressWarnings("unchecked")
	public List<DiskFormat> getDiskFormatList() {
		logger.info("DiskFormatDaoImpl -> getDiskFormatList");
		return (List<DiskFormat>) this.sessionFactory.getCurrentSession()
				.createCriteria(DiskFormat.class)
				.add(Restrictions.ne("deleted", 1))
				.addOrder(Order.asc("diskFormat"))
				.addOrder(Order.asc("amCustomerNumber")).list();
	}

	/**
	 * saving or update DiskFormat data to database .
	 */
	@Override
	public DiskFormat saveOrUpdateDiskFormat(DiskFormat diskFormat) {
		Serializable idDiskformat = null;
		Session session = this.sessionFactory.getCurrentSession();
		logger.info("DiskFormatDaoImpl -> saveOrUpdateDiskFormat");
		try {
			// To update/delete DiskFormat if idDiskFormat is already exist
			if (diskFormat.getId() != null) {
				logger.info("DiskFormatDaoImpl -> Update DiskFormat");
				session.update(diskFormat);
				idDiskformat = diskFormat.getId();
			} else { // save DiskFormat in case of new or copy
				logger.info("DiskFormatDaoImpl -> save DiskFormat");
				idDiskformat = session.save(diskFormat);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		Object obj = session.get(DiskFormat.class, idDiskformat);
		DiskFormat diskFormatObj = (DiskFormat) obj;
		return diskFormatObj;
	}

	public void setSessionFactory(SessionFactory sessionFactory) {
		this.sessionFactory = sessionFactory;
	}
}
