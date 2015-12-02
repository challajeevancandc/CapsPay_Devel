package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.HashMap;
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

import com.capspay.dao.client.ClientDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.model.client.Client;
import com.capspay.utils.ApplicationConstants;

/**
 * DB layer for cl_client(Clients) table
 * 
 * @author svangara
 * 
 */
@Repository
@SuppressWarnings("unchecked")
public class ClientDaoImpl implements ClientDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	@Autowired
	private SqlSessionTemplate sessionTemplate;
	
	/**
	 * Get Clients list for combo
	 */
	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) {
		logger.info("ClientDaoIpml -> getClientHeaderComboList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("clientName", clientName);
		return sessionTemplate.selectList("clientHeaderComboSqlMap.getClientHeaderComboList", params);
	}
	
	@Override
	public List<ClientDto> getClientList(Long eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) {
		logger.info("ClientDaoIpml -> getClientList");
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = "t1.client_name";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = "ASC";
		}
		String orderCols = ApplicationConstants.EMPTY_STRING;
		if ("clientName".equalsIgnoreCase(sortColumn)) {
			orderCols = "t1.client_name "+sortOrder+", t1.client_type";
		} else {
			if ("clientType".equalsIgnoreCase(sortColumn)) {
				orderCols = "t1.client_type "+sortOrder+", t1.client_name";
			}
			else {
				orderCols = "t1.am_dept "+sortOrder+", t1.client_name";
			}
		}
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("startIndex", startIndex);
		params.put("orderCols", orderCols);
		return sessionTemplate.selectList("clientSqlMap.getClientList", params);
	}

	@Override
	public Long getTotalClients(Long eorId) {
		logger.info("ClientDaoIpml -> getTotalClients");
		return sessionTemplate.selectOne("clientSqlMap.getTotalClients", eorId);
	}
	
	@Override
	public List<Object[]> getCurrentClientDetailByClientId(final Long clientId) {
		logger.info("ClientDaoIpml -> getCurrentClientDetailByClientId");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		resultQuery = entityManager.createNativeQuery("SELECT t1.idclient, t1.client_name, t1.client_type, t1.idtracking_key_set, "
					+ "t1.wcomp_type_code, t1.am_dept, t1.user_id_prefix, t1.time_card_sow, t1.waive_mp, t1.ignore_premium_ot, "
					+ "t1.calc_fringes, t1.calc_taxes, t1.allow_client_use, t1.project_special_rule, t1.am_customer_num, "
					+ "t1.client_coordinator_email, COALESCE(t1.idclient_parent,'') AS idclientParent, "
					+ "t1.producers_week_sow, t1.incl_gold_hrs_in_weekly_gty, t1.use_costcode_mapping, "
					+ "COALESCE(t1.hide_gross_from_project_user,0) AS hideGrossFromProjectUser, "
					+ "COALESCE(t1.start_of_producers_week, '') AS startOfProducersWeek, "
					+ "COALESCE(t1.unlock_comm_occ_pay_rates,0) AS unlockCommOccPayRates, "
					+ "COALESCE(t1.ideor, '') AS ideor, "
					+ "COALESCE(t1.idclient_billing_pool, '') AS idClientBillingPool, "
					+ "COALESCE(t1.idreport_group, '') AS idreportGroup, "
					+ "COALESCE(t1.iddisk_format, '') AS iddiskFormat, "
					+ "COALESCE(t1.idcost_group, '') AS idcostGroup, "
					+ "COALESCE(t1.idproduct_line, '') AS idproductLine, "
					+ "COALESCE(t1.idwc_group, '') AS idwcGroup, "
					+ "COALESCE(t1.home_venue,'') AS homeVenue, "
					+ "COALESCE(t1.is_auto_timecard_refresh, 0) AS isAutoTimecardRefresh, "
					+ "COALESCE(t1.is_use_show_maint, 0) AS isUseShowMaint, "
					+ "COALESCE(t1.is_send_check_to_client, 0) AS isSendCheckToClient, "
					+ "COALESCE(t1.check_stub_detail, 'none') AS checkStubDetail, "
					+ "COALESCE(t1.is_no_billing_cutoffs, 0) AS isNoBillingCutoffs, "
					+ "t1.is_calc_flat_percent, t1.is_allow_employee_punches, t1.is_force_sui_on_res, t1.is_force_wc_on_res, "
					+ "t1.is_force_no_fringe_calc, t1.is_no_bill_futa_cr, t1.is_active, t1.external_client_id, t1.external_client_id_len, "
					+ "COALESCE(t1.credit_limit, 0) AS creditLimit, "
					+ "COALESCE(t1.credit_terms, '') AS creditTerms, "
					+ "COALESCE(convert(varchar,t1.create_date,121), 'UNKNOWN') AS createDate, "
					+ "COALESCE(t1.start_of_work_period, '') AS startOfWorkPeriod, "
					+ "t1.deleted, t1.update_count, t2.user_id, "
					+ "COALESCE(t1.update_datetime, '') AS updateDatetime, "
					+ "(SELECT count(*) FROM cl_project p WHERE p.idclient = t1.idclient AND p.deleted = 0) AS projectCount, "
					+ "t1.wage_base_per_client, t1.fein_number, "
					+ "(SELECT COALESCE(COUNT(idinvoice_group), '0') FROM pr_invoice_group ig "
					+ "WHERE ig.idclient = t1.idclient AND ig.deleted = 0 AND ig.is_finalized = 1 ) AS invoiceGroupCount, "
					+ "t1.is_sick_time_accrual AS isSickTimeAccrual "
					+ "FROM cl_client t1   WITH (NOLOCK) "
					+ "LEFT OUTER JOIN sys_security_user t2   WITH (NOLOCK) ON t1.update_user = t2.idsecurity_user "
					+ "WHERE t1.deleted = 0 AND t1.idclient = :clientId ");
			
			resultQuery.setParameter("clientId", clientId);
			resultList = (List<Object[]>) resultQuery.getResultList();
		    return resultList;
	}
	
	@Override
	public Client saveOrUpdateClient(Client client) {
		logger.info("ClientDaoIpml -> saveOrUpdateClient");
		client = entityManager.merge(client);
		return client;
	}
	
	@Override
	public List<ClientComboDto> getClientItemSelectorList(Long eorId) {
		logger.info("ClientDaoIpml -> getClientItemSelectorList");
		return sessionTemplate.selectList("clientSqlMap.getClientItemSelectorList", eorId);
	}

	@Override
	public List<ClientComboDto> getBillingPoolClientItemSelectorList(Long eorId, Long clientBillingPoolId) {
		logger.info("ClientDaoIpml -> getBillingPoolClientItemSelectorList");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientBillingPoolId", clientBillingPoolId);
		return sessionTemplate.selectList("clientSqlMap.getBillingPoolClientItemSelectorList", params);
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}

}
