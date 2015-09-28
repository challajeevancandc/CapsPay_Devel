package com.capspay.dao.projects.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.BatchDao;

@Repository
@SuppressWarnings("unchecked")
public class BatchDaoImpl implements BatchDao {
	
	private static final Logger logger = LoggerFactory.getLogger(BatchDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Override
	public List<Object[]> getBatchList(final Long projectId, final String batchStatus, final String batchType) {
		logger.info("BatchDaoImpl -> getBatchList");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		try {
			if(batchStatus.isEmpty() && batchType.isEmpty()) {
				
				resultQuery = entityManager.createNativeQuery("SELECT t1.idBatch, t1.idProject, t1.Batch_Type, cl.ideor, "
						+ "case when cl.client_type = 'VENUE' "
						+ "then concat(t1.idBatch, ' - ', FORMAT(t1.Work_Start_Date, '%M/%d'), ' - ', left(t1.Batch_Description,10) ) "
						+ "else concat(t1.idBatch, ' - ', FORMAT(t1.Work_Start_Date, '%M/%d/%y') )"
						+ "end as batchDescription, "
						+ "t1.Deleted, t1.update_count, t1.update_user FROM pa_batch t1 "
						+ "INNER JOIN cl_project pr ON t1.idProject = pr.idProject "
						+ "INNER JOIN cl_client cl ON pr.idClient = cl.idClient "
						+ "WHERE t1.Deleted = 0 AND t1.IDPROJECT = :projectId "
						+ "ORDER BY t1.idBatch desc ");
				
			}
			else {
				logger.info("BatchDaoImpl -> getBatchList param found");
				resultQuery = entityManager.createNativeQuery("SELECT t1.idBatch, t1.idProject, t1.Batch_Type, 0 as ideor, "
						+ "concat(t1.idBatch, ' - ',FORMAT(t1.Work_Start_Date, '%M/%d'), ' - ', left(t1.Batch_Description,10)) as batchDescription, "
						+ "t1.Deleted, t1.update_count, t1.update_user FROM pa_batch t1 "
						+ "WHERE t1.Deleted = 0 AND t1.IDPROJECT = :projectId "
						+ "AND t1.Batch_Status = 'Open' AND t1.Batch_Type = :batchType "
						+ "ORDER BY t1.idBatch desc ");
//				resultQuery.setParameter("batchStatus", batchStatus);
				resultQuery.setParameter("batchType", batchType);
			}
			resultQuery.setParameter("projectId", projectId);
			resultList = (List<Object[]>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}
	
	@Override
	public List<Object[]> getBatchDetailByBatchNumber(final Long batchId, final Integer eorId, final Long clientId) {
		logger.info("BatchDaoImpl -> getBatchDetailByBatchNumber");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNativeQuery("SELECT t2.idClient, t3.Client_Name, t1.idProject, t1.idBatch, t3.ideor, "
					+ "t1.Batch_Type, t1.Batch_Description, t1.Deleted, t1.update_count, t1.update_user FROM pa_batch t1 "
					+ "INNER JOIN cl_project t2 ON t1.idProject = t2.idproject "
					+ "INNER JOIN cl_client t3 ON t3.idClient = t2.idClient "
					+ "WHERE t1.Deleted = 0 AND t2.Deleted = 0 AND t1.idBatch = :batchId "
					+ "AND t3.ideor = :eorId and (t2.idClient = :clientId or 0 = :clientId) "
					+ "ORDER BY t1.idBatch ");
			
			resultQuery.setParameter("batchId", batchId);
			resultQuery.setParameter("eorId", eorId);
			resultQuery.setParameter("clientId", clientId);
			
			resultList = (List<Object[]>) resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
