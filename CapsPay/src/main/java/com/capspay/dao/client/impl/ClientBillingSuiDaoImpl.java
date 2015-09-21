package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientBillingSuiDao;
import com.capspay.model.client.ClientBillingSui;

@Repository
public class ClientBillingSuiDaoImpl implements ClientBillingSuiDao {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingSuiDaoImpl.class);
	
	@PersistenceContext
	private EntityManager entityManager;

	@SuppressWarnings("unchecked")
	@Override
	public List<ClientBillingSui> getClientBillingSuiList(final Long eorId,final Long clientId, final Integer year) {
		logger.info("ClientBillingSuiDaoImpl -> getClientBillingSuiList");
		List<ClientBillingSui> clientBillingSuiList = new ArrayList<ClientBillingSui>();
		try {
			Query query = entityManager.createNamedQuery(ClientBillingSui.GET_CLIENT_BILLING_SUI_LIST);
			query.setParameter("eorId", eorId);
			query.setParameter("clientId", clientId);
			query.setParameter("year", year);
			clientBillingSuiList = query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return clientBillingSuiList;
	}
	
	@Override
	@SuppressWarnings("unchecked")
	public List<Integer> getYearComboList(final Long eorId, final String filterParam) {
		List<Integer> clientSuiBillingYearList = new ArrayList<Integer>();
		logger.info("ClientBillingSuiDaoImpl -> getYearComboList");
		
		/*try {
			Query query = entityManager.createNativeQuery(ClientBillingSui.GET_CLIENT_BILLING_SUI_YEAR_COMBO_LIST_BY_EOR);
			query.setParameter("eorId",eorId);
			List<Object[]> yearList =  query.getResultList();
			Iterator<Object[]> it = yearList.iterator();
			while (it.hasNext()) {
				Object[] yearObj =  (Object[])it.next();
				clientSuiBillingYearList.add(yearObj);
			}
		} catch (Exception e) {
			e.printStackTrace();
		}*/
		try {
			Query query = entityManager.createNativeQuery("SELECT DISTINCT cl.year, cl.deleted FROM cl_client_sui cl WHERE cl.deleted = 0 AND cl.ideor =:eorId ORDER BY cl.year ");
			query.setParameter("eorId", eorId);
//			query.setParameter("clientId", clientId);
			clientSuiBillingYearList = query.getResultList(); 
			return (List<Integer>) query.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		
		return clientSuiBillingYearList;
	}
	
	@Override
	public ClientBillingSui saveOrUpdateClientBillingSui(ClientBillingSui clientBillingSui) {
		logger.info("ClientBillingSuiDaoImpl -> saveOrUpdateClientBillingSui");
		clientBillingSui = entityManager.merge(clientBillingSui);
		return clientBillingSui;
	}
	
	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}

}
