package com.capspay.dao.system.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.system.WorkZoneDao;
import com.capspay.model.system.WorkZone;

@Repository
public class WorkZoneDaoImpl implements WorkZoneDao {

private static final Logger logger = LoggerFactory.getLogger(WorkZoneDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * get all WorkZone values from database and assign it to list of
	 * WorkZone dtos.
	 */

	@SuppressWarnings("unchecked")
	@Override
	public List<WorkZone> getWorkZoneList(String contractType, Long unionLocalId) {
		logger.info("WorkZoneDaoImpl -> getWorkZoneList");
		List<WorkZone> workZoneList = new ArrayList<WorkZone>();
		Query query = null;
		try {
			query = entityManager.createNamedQuery(WorkZone.GET_WORK_ZONE_LIST);
			query.setParameter("contractType", contractType);
			if (unionLocalId == null) {
				query.setParameter("unionLocalId", 0L);
			} else {
				query.setParameter("unionLocalId", unionLocalId);
			}
			workZoneList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workZoneList;
	}
	
	/**
	 * adding/updating/deleting  WorkZone values to database.
	 */

	@Override
	public WorkZone saveOrUpateWorkZone(WorkZone workZone) {
		logger.info("WorkZoneDaoImpl -> saveOrUpateWorkZone");
		try {
			workZone = entityManager.merge(workZone);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return workZone;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
