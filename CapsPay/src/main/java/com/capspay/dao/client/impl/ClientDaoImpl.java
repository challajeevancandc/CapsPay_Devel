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
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.model.client.Client;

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
		List<ClientHeaderComboDto> clientHeaderComboDto = new ArrayList<ClientHeaderComboDto>();
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("eorId", eorId);
		params.put("clientId", clientId);
		params.put("clientName", clientName);
		try {
			clientHeaderComboDto = sessionTemplate.selectList("clientHeaderComboSqlMap.getClientHeaderComboList", params);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientHeaderComboDto;
	}
	
	@Override
	public List<Client> getClientList(final Long eorId, final String filterParam, final String sortOrder, final int offset) {
		logger.info("ClientDaoIpml -> getClientsComboList");
		List<Client> clientList = new ArrayList<Client>();
		try {
			Query resultQuery = entityManager.createNamedQuery(Client.GET_ALL_CLIENTS_FOR_COMBO);
			resultQuery.setMaxResults(offset);
			resultQuery.setParameter("eorId", 1l);
			clientList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientList;
	}

	@Override
	public List<Object[]> getCurrentClientDetailByClientId(final Long clientId) {
		logger.info("ClientDaoIpml -> getCurrentClientDetailByClientId");
		List<Object[]> resultList = new ArrayList<Object[]>();
		Query resultQuery = null;
		try {
			resultQuery = entityManager.createNativeQuery("SELECT t1.IDCLIENT, t1.CLIENT_NAME, t1.client_type, t1.idTracking_key_set, "
					+ "t1.wcomp_type_code, t1.am_dept, t1.user_id_prefix, t1.time_card_sow, t1.WAIVE_MP, t1.IGNORE_PREMIUM_OT, "
					+ "t1.CALC_FRINGES, t1.CALC_TAXES, t1.ALLOW_CLIENT_USE, t1.project_special_rule, t1.AM_CUSTOMER_NUM, "
					+ "t1.client_coordinator_email, coalesce(t1.IDCLIENT_PARENT,'') as idclientParent, "
					+ "t1.producers_week_sow, t1.incl_gold_hrs_in_weekly_gty, t1.use_costcode_mapping, "
					+ "coalesce(t1.hide_gross_from_project_user,0) as hideGrossFromProjectUser, "
					+ "coalesce(t1.START_OF_PRODUCERS_WEEK, '') AS startOfProducersWeek, "
					+ "coalesce(t1.unlock_comm_occ_pay_rates,0) as unlockCommOccPayRates, "
					+ "coalesce(t1.ideor, '') as ideor, "
					+ "coalesce(t1.idClient_billing_pool, '') as idClientBillingPool, "
					+ "coalesce(t1.idreport_group, '') as idreportGroup, "
					+ "coalesce(t1.iddisk_format, '') as iddiskFormat, "
					+ "coalesce(t1.idcost_group, '') as idcostGroup, "
					+ "coalesce(t1.idproduct_line, '') as idproductLine, "
					+ "coalesce(t1.idwc_group, '') as idwcGroup, "
					+ "coalesce(t1.home_venue,'') as homeVenue, "
					+ "coalesce(t1.is_auto_timecard_refresh, 0) as isAutoTimecardRefresh, "
					+ "coalesce(t1.is_use_show_maint, 0) as isUseShowMaint, "
					+ "coalesce(t1.is_send_check_to_client, 0) as isSendCheckToClient, "
					+ "coalesce(t1.check_stub_detail, 'none') as checkStubDetail, "
					+ "coalesce(t1.is_no_billing_cutoffs, 0) as isNoBillingCutoffs, "
					+ "t1.IS_CALC_FLAT_PERCENT, t1.is_allow_employee_punches, t1.is_force_sui_on_res, t1.is_force_wc_on_res, "
					+ "t1.is_force_no_fringe_calc, t1.is_no_bill_futa_cr, t1.IS_ACTIVE, t1.external_client_id, t1.external_client_id_len, "
					+ "coalesce(t1.credit_limit, 0) as creditLimit, "
					+ "coalesce(t1.credit_terms, '') as creditTerms, "
					+ "coalesce(convert(varchar,t1.create_date,121), 'UNKNOWN') as createDate, "
					+ "coalesce(t1.start_of_work_period, '') AS startOfWorkPeriod, "
					+ "t1.DELETED, t1.UPDATE_COUNT, t2.USER_ID, "
					+ "coalesce(t1.UPDATE_DATETIME, '') as updateDatetime, "
					+ "(SELECT count(*) FROM cl_project p WHERE p.idclient = t1.idclient AND p.deleted = 0) as projectCount, "
					+ "t1.wage_base_per_client, t1.fein_number, "
					+ "(SELECT COALESCE(COUNT(idInvoice_group), '0') FROM pr_invoice_group ig "
					+ "WHERE ig.idclient = t1.idclient AND ig.deleted = 0 AND ig.is_finalized = 1 ) AS invoiceGroupCount, "
					+ "t1.is_sick_time_accrual "
//					+ ", t1.is_egnyte "
					+ "FROM cl_client t1   WITH (NOLOCK) "
					+ "LEFT OUTER JOIN sys_security_user t2   WITH (NOLOCK) ON t1.update_user = t2.idsecurity_user "
					+ "WHERE t1.Deleted = 0 AND t1.IDCLIENT = :clientId ");
			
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

	public void setSessionTemplate(SqlSessionTemplate sessionTemplate) {
		this.sessionTemplate = sessionTemplate;
	}
}
