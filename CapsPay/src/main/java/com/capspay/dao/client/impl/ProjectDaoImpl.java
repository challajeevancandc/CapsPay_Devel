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
			resultQuery = entityManager
					.createNativeQuery("SELECT  t1.project_id AS idProject,"
							+ " t1.proj_name AS projName,"
							+ " t1.description AS description,"
							+ " t1.contract_type AS contractType,"
							+ " t1.budget AS budget,"
							+ " COALESCE(t1.is_allow_walking_meals, 1) AS allowWalkingMeals,"
							+ " t1.is_waive_mp AS waiveMp,"
							+ " t1.is_no_billing_cutoffs AS isNoBillingCutoffs,"
							+ " t1.is_email_reports_to_client AS isEmailReportsToClient,"
							+ " t1.is_send_check_to_client AS isSendCheckToClient,"
							+ " t1.check_stub_detail AS checkStubDetail,"
							+ " t1.is_option_to_waive_mp AS optionToWaiveMp,"
							+ " t1.job_number AS jobNumber,"
							+ " t1.is_use_french_hours AS useFrenchHours,"
							+ " t1.is_ignore_premium_ot AS ignorePremiumOt,"
							+ " t1.is_force_zero_scale AS forceZeroScale,"
							+ " t1.is_active AS isActive,"
							+ " t1.contact_name AS contactName,"
							+ " t1.contact_email AS contactEmail,"
							+ " t1.contact_phone AS contactPhone,"
							+ " t1.start_of_producers_week AS startOfProducersWeek,"
							+ " t1.am_job_num AS amJobNum,"
							+ " t1.tracking_key_set_id AS idtrackingKeySet,"
							+ " t1.client_id AS idclient,"
							+ " COALESCE(t1.union_jurisdiction_id, '') AS hireLocationId,"
							+ " t1.wcomp_type_code AS wcompTypeCode,"
							+ " t1.is_allow_pay_below_scale AS allowPayBelowScale,"
							+ " COALESCE(t1.default_work_zone, '') AS workZone,"
							+ " COALESCE(t1.is_default_on_prod, '0') AS defaultOnProd,"
							+ " COALESCE(t1.default_time_in, '0') AS defaultTimeIn,"
							+ " COALESCE(t1.default_time_m1_out, '0') AS defaultTimeM1Out,"
							+ " COALESCE(t1.default_time_m1_in, '0') AS defaultTimeM1In,"
							+ " COALESCE(t1.default_time_out, '0') AS defaultTimeOut,"
							+ " COALESCE(t1.default_tk1_val, '') AS tk1Val,"
							+ " COALESCE(t1.default_tk2_val, '') AS tk2Val,"
							+ " COALESCE(t1.default_tk3_val, '') AS tk3Val,"
							+ " COALESCE(t1.default_tk4_val, '') AS tk4Val,"
							+ " COALESCE(t1.default_tk5_val, '') AS tk5Val,"
							+ " COALESCE(tks.tk1_name, '') AS tk1Name,"
							+ " COALESCE(tks.is_tk1_allow, '0') AS tk1Allow,"
							+ " COALESCE(tks.tk2_name, '') AS tk2Name,"
							+ " COALESCE(tks.is_tk2_allow, '0') AS tk2Allow,"
							+ " COALESCE(tks.tk3_name, '') AS tk3Name,"
							+ " COALESCE(tks.is_tk3_allow, '0') AS tk3Allow,"
							+ " COALESCE(tks.tk4_name, '') AS tk4Name,"
							+ " COALESCE(tks.is_tk4_allow, '0') AS tk4Allow,"
							+ " COALESCE(tks.tk5_name, '') AS tk5Name,"
							+ " COALESCE(tks.is_tk5_allow, '0') AS tk5Allow,"
							+ " COALESCE(t1.project_category, '') AS projectCategory,"
							+ " COALESCE(t1.project_special_rule, '') AS projectSpecialRule,"
							+ " '' AS projectUserId,"
							+ " COALESCE(pl.location_id, '') AS idLocation,"
							+ " t1.is_use_costcode_mapping AS useCostcodeMapping,"
							+ " t1.is_travel_at_ot_prem_rate AS travelAtOtPremRate,"
							+ " t1.is_deleted AS deleted,"
							+ " t1.update_count AS updateCount,"
							+ " t1.updated_on AS updateDatetime,"
							+ " COALESCE(sys.user_id, '') AS updateUser,"
							+ " COALESCE(t1.report_group_id, '0') AS idReportGroup"
							+ " FROM    capspay.cl_project t1"
							+ " LEFT OUTER JOIN capspay.cl_project_location pl ON t1.project_id = pl.project_id"
							+ " AND pl.is_deleted = 0"
							+ " LEFT OUTER JOIN capspay.sys_security_user sys ON sys.security_user_id = t1.updated_by"
							+ " LEFT OUTER JOIN capspay.su_tracking_key_set tks ON t1.tracking_key_set_id = tks.tracking_key_set_id"
							+ " AND tks.is_deleted = 0"
							+ " WHERE   t1.is_deleted = 0"
							+ " AND t1.project_id =:projectId"
							+ " ORDER BY pl.project_location_id"
							+ " OFFSET 0 ROWS FETCH NEXT 1 ROWS ONLY;"
					);
			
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
