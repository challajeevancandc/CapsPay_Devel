package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.Iterator;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ProjectDao;
import com.capspay.dto.client.ProjectDto;
import com.capspay.dto.combo.ProjectHeaderComboDto;
import com.capspay.model.client.Project;

/**
 * DB layer for cl_project(Projects) table
 * 
 * @author svangara
 * 
 */

@Repository
@SuppressWarnings("unchecked")
public class ProjectDaoImpl implements ProjectDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ProjectDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	@Override
	public List<ProjectHeaderComboDto> getProjectHeaderComboList(final Long clientId, final Long projectId) {
		logger.info("ProjectDaoImpl -> getProjectHeaderComboList");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("clientId", clientId);
		params.put("projectId", projectId);
		try {
			projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getProjectHeaderComboList", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDto;
	}

	@Override
	public List<ProjectHeaderComboDto> getRecentProjectHeaderComboListByClientId(final Long clientId) {
		logger.info("ProjectDaoImpl -> getRecentProjectListByClientId");
		List<ProjectHeaderComboDto> projectHeaderComboDto = new ArrayList<ProjectHeaderComboDto>();
		try {
			projectHeaderComboDto = sessionTemplate.selectList("projectHeaderComboSqlMap.getRecentProjectHeaderComboListByClientId", clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return projectHeaderComboDto;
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
					+ "COALESCE(t1.IDUNION_JURISDICTION, '') AS hireLocationId, "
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
					+ "FROM capspay.cl_project t1 "
					+ "LEFT OUTER JOIN capspay.cl_project_location pl ON t1.idProject = pl.idProject AND pl.Deleted = 0 "
					+ "LEFT OUTER JOIN capspay.sys_security_user sys ON sys.security_user_id = t1.Updated_By "
					+ "LEFT OUTER JOIN capspay.su_tracking_key_set tks on t1.idTracking_key_set = tks.idTracking_key_set and tks.Deleted = 0 "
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
	
	@Override
	public List<ProjectDto> getProjectList(Long clientId) {
		logger.info("ProjectDaoImpl -> getProjectList");
		return sessionTemplate.selectList("projectSqlMap.getProjectList", clientId);
	}
	
	@Override
	public Project saveOrUpdateProject(Project project) {
		logger.info("ProjectDaoIpml -> saveOrUpdateProject");
		project = entityManager.merge(project);
		return project;
	}
	
	@Override
	public String checkForDuplicateProjectName(Long clientId, String projectName, Long projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateProjectName");
		String idCheck = "";
		if (projectId == null) {
			projectId = 0L;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("projectName", projectName);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateProjectName", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public String checkForDuplicateJobNumber(Long clientId, String jobNumber, Long projectId) {
		logger.info("ProjectDaoIpml -> checkForDuplicateJobNumber");
		String idCheck = "";
		if (projectId == null) {
			projectId = 0L;
		}
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("clientId", clientId);
		parameterMap.put("jobNumber", jobNumber);
		parameterMap.put("projectId", projectId);
		idCheck = sessionTemplate.selectOne("projectSqlMap.checkForDuplicateJobNumber", parameterMap);
		if (idCheck != null)
			idCheck = idCheck.toString();
		return idCheck;
	}
	
	@Override
	public void insertProjectDefaults(Long projectId, Long updateUser) {
		logger.info("ProjectDaoIpml -> insertProjectDefaults");
		Map<String, Object> parameterMap = new HashMap<String, Object>();
		parameterMap.put("updateUser", updateUser);
		parameterMap.put("projectId", projectId);
		sessionTemplate.insert("projectSqlMap.insertProjectDefaults", parameterMap);
	}
	
	@Override
	public String checkProjectInUse(Long projectId) {
		logger.info("ProjectDaoIpml -> checkProjectInUse");
		String inUse = "";
		inUse = sessionTemplate.selectOne("projectSqlMap.checkProjectInUse", projectId);
		if (inUse != null)
			inUse = inUse.toString();
		return inUse;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
