package com.capspay.dao.projects.impl;

import java.util.ArrayList;
import java.util.Iterator;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.projects.ProjectDao;

/**
 * DB layer for cl_project(Projects) table
 * 
 * @author kshahu
 * 
 */

@Repository
public class ProjectDaoImpl implements ProjectDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	

	@Override
	public List<Object[]> getAllProjectComboList(Long clientId, Long projectId) {
		logger.info("ProjectDaoImpl -> getAllProjectList");
		ArrayList<Object[]> projectComboList = new ArrayList<Object[]>();
		try {
			Query query = entityManager.createNativeQuery("SELECT"
			   +" t1.IDPROJECT AS idproject"
			   +" ,t1.PROJ_NAME AS projName"
			   +" ,t1.IDTRACKING_KEY_SET AS idtrackingKeySet"
			   +" ,t1.contract_type AS contractType"
			   +" ,t1.IDCLIENT AS idclient"
			   +" ,t1.DELETED AS deleted"
			   +" ,t1.UPDATE_COUNT AS updateCount"
			   +" ,t1.UPDATE_USER AS updateUser"
			   +" FROM"
			   +" cl_project t1   WITH (NOLOCK) "
			   +" INNER JOIN ("
			   +" SELECT "
					 +" pr.idproject, "
					 +" MAX (CASE WHEN pr.update_datetime > COALESCE(ba.update_datetime, GETDATE()) THEN pr.update_datetime ELSE COALESCE(ba.update_datetime, GETDATE()) END) batch_work_date"
			      +" FROM cl_project pr   WITH (NOLOCK) "
			      +" LEFT OUTER JOIN pa_batch ba   WITH (NOLOCK) ON pr.idproject = ba.idproject AND ba.deleted = 0"
			      +" WHERE pr.idClient =:clientId AND pr.deleted = 0"
				  +" GROUP BY pr.idproject"
			      +" ORDER BY batch_work_date DESC, pr.idproject   "          
			      +" OFFSET 0 ROWS FETCH NEXT 1000 ROWS ONLY"
			      +" ) t2 ON t1.idproject = t2.idproject"
      +" WHERE"
			   +" Deleted = 0 AND t1.IDCLIENT =:clientId AND (0 =:projectId OR t1.IDPROJECT =:projectId)"
      +" ORDER BY t1.PROJ_NAME,t1.IDPROJECT");
			query.setParameter("clientId", clientId);
			query.setParameter("projectId", projectId);
			
			@SuppressWarnings("unchecked")
			List<Object[]> projectList =  query.getResultList();
			Iterator<Object[]> it = projectList.iterator();
			while (it.hasNext()) {
				Object[] projecObject =  (Object[])it.next();
				projectComboList.add(projecObject);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectComboList;
	}

	@Override
	public List<Object[]> getRecentProjectComboListByClientId(Long clientId) {
		logger.info("ProjectDaoImpl -> getRecentProjectListByClientId");
		ArrayList<Object[]> recentProjectComboList = new ArrayList<Object[]>();
		try {
			Query query = entityManager.createNativeQuery("EXEC rp_get_recent_projects :clientId");
			query.setParameter("clientId", clientId);
			@SuppressWarnings("unchecked")
			List<Object[]> projectList =  query.getResultList();
			Iterator<Object[]> it = projectList.iterator();
			while (it.hasNext()) {
				Object[] projecObject =  (Object[])it.next();
				recentProjectComboList.add(projecObject);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return recentProjectComboList;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
