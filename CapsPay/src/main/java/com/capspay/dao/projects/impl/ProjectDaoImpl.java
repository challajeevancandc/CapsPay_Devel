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
@SuppressWarnings("unchecked")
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

	@Override
	public List<Object[]> getCurrentProjectDetailByProjectId(final Long projectId) {
		logger.info("ProjectDaoImpl -> getCurrentProjectDetailByProjectId");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNativeQuery("SELECT "
					+ "t1.IDPROJECT AS idproject, "
					+ "t1.PROJ_NAME AS projName,"
					+ "t1.DESCRIPTION AS description, "
					+ "t1.contract_type AS contractType, "
					+ "t1.BUDGET AS budget, "
					+ "COALESCE(t1.ALLOW_WALKING_MEALS, 1) AS allowWalkingMeals, "
					+ "t1.WAIVE_MP AS waiveMp, "
					+ "t1.IS_NO_BILLING_CUTOFFS AS isNoBillingCutoffs, "
					+ "t1.IS_EMAIL_REPORTS_TO_CLIENT as isEmailReportsToClient, "
					+ "t1.IS_ZIP_REPORTS as isZipReports, "
					+ "t1.IS_SEND_CHECK_TO_CLIENT as isSendCheckToClient, "
					+ "t1.CHECK_STUB_DETAIL as checkStubDetail, "
					+ "t1.OPTION_TO_WAIVE_MP AS optionToWaiveMp, "
					+ "t1.JOB_NUMBER AS jobNumber, "
					+ "t1.USE_FRENCH_HOURS AS useFrenchHours, "
					+ "t1.IGNORE_PREMIUM_OT AS ignorePremiumOt, "
					+ "t1.FORCE_ZERO_SCALE AS forceZeroScale, "
					+ "t1.IS_ACTIVE AS isActive, "
					+ "t1.CONTACT_NAME AS contactName, "
					+ "t1.CONTACT_EMAIL AS contactEmail, "
					+ "t1.CONTACT_PHONE AS contactPhone, "
					+ "t1.START_OF_PRODUCERS_WEEK AS startOfProducersWeek, "
					+ "t1.AM_JOB_NUM AS amJobNum, "
					+ "t1.IDTRACKING_KEY_SET AS idtrackingKeySet, "
					+ "t1.IDCLIENT AS idclient, "
					+ "COALESCE(t1.IDUNION_JURISDICTION, '') AS idunionJurisdiction, "
					+ "t1.WCOMP_TYPE_CODE AS wcompTypeCode, "
					+ "t1.allow_pay_below_scale AS allowPayBelowScale, "
					+ "t1.am_dept AS amDept, "
					+ "COALESCE(t1.default_work_zone, '') AS workZone, "
					+ "COALESCE(t1.default_on_prod, '0') AS defaultOnProd, "
					+ "COALESCE(t1.default_time_in, '0') AS defaultTimeIn, "
					+ "COALESCE(t1.default_time_m1_out, '0') AS defaultTimeM1Out, "
					+ "COALESCE(t1.default_time_m1_in, '0') AS defaultTimeM1In, "
					+ "COALESCE(t1.default_time_out, '0') AS defaultTimeOut, "
					+ "COALESCE(t1.default_tk1_val, '') AS tk1Val, "
					+ "COALESCE(t1.default_tk2_val, '') AS tk2Val, "
					+ "COALESCE(t1.default_tk3_val, '') AS tk3Val, "
					+ "COALESCE(t1.default_tk4_val, '') AS tk4Val, "
					+ "COALESCE(t1.default_tk5_val, '') AS tk5Val, "
					+ "coalesce(tks.TK1_name, '') as tk1Name, "
					+ "coalesce(tks.TK1_Allow, '0') as tk1Allow, "
					+ "coalesce(tks.TK2_name, '') as tk2Name, "
					+ "coalesce(tks.TK2_Allow, '0') as tk2Allow, "
					+ "coalesce(tks.TK3_name, '') as tk3Name, "
					+ "coalesce(tks.TK3_Allow, '0') as tk3Allow, "
					+ "coalesce(tks.TK4_name, '') as tk4Name, "
					+ "coalesce(tks.TK4_Allow, '0') as tk4Allow, "
					+ "coalesce(tks.TK5_name, '') as tk5Name, "
					+ "coalesce(tks.TK5_Allow, '0') as tk5Allow, "
					+ "COALESCE(t1.project_category, '') AS projectCategory, "
					+ "COALESCE(t1.project_special_rule, '') AS projectSpecialRule, "
					+ "'' AS projectUserId, "
					+ "COALESCE(pl.idLocation, '') AS idLocation, "
					+ "t1.use_costcode_mapping as useCostcodeMapping, "
					+ "t1.travel_at_OT_prem_rate as travelAtOtPremRate, "
					+ "t1.DELETED AS deleted, "
					+ "t1.UPDATE_COUNT AS updateCount, "
					+ "t1.UPDATE_DATETIME AS updateDatetime, "
					+ "COALESCE(sys.USER_ID, '') AS updateUser, "
					+ "COALESCE(t1.IDREPORT_GROUP, '0') AS idReportGroup "
					+ "FROM cl_project t1 "
					+ "LEFT OUTER JOIN cl_project_location pl ON t1.idProject = pl.idProject AND pl.Deleted = 0 "
					+ "LEFT OUTER JOIN sys_security_user sys ON sys.IDSECURITY_USER = t1.UPDATE_USER "
					+ "LEFT OUTER JOIN su_tracking_key_set tks on t1.idTracking_key_set = tks.idTracking_key_set and tks.Deleted = 0 "
					+ "WHERE "
						+ "t1.Deleted = 0 "
						+ "AND t1.IDPROJECT = :projectId "
					+ "ORDER BY "
						+ "pl.idproject_location "
					+ "OFFSET 0 ROWS "
					+ "FETCH NEXT 1 ROWS ONLY");
			
			resultQuery.setParameter("projectId", projectId);
			
			List<Object[]> projectList =  resultQuery.getResultList();
			Iterator<Object[]> it = projectList.iterator();
			while (it.hasNext()) {
				Object[] projecObject =  (Object[])it.next();
				resultList.add(projecObject);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return resultList;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
