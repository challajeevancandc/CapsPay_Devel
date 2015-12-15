package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.Iterator;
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
	public List<ClientBillingSui> getClientBillingSuiList(final Integer eorId,final Integer clientId, final Integer year) {
		logger.info("ClientBillingSuiDaoImpl -> getClientBillingSuiList");
		List<ClientBillingSui> clientBillingSuiList = new ArrayList<ClientBillingSui>();
		Query query = entityManager.createNamedQuery(ClientBillingSui.GET_CLIENT_BILLING_SUI_LIST);
		query.setParameter("eorId", eorId);
		query.setParameter("clientId", clientId);
		query.setParameter("year", year);
		clientBillingSuiList = query.getResultList();
		return clientBillingSuiList;
	}
	
	/**
	 * to get the all Year combo list from ClientBillingSui
	 * 
	 * @author svangara
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<Object[]> getClientBillingSuiYearComboList(final Integer eorId, final String filterParam) {
		logger.info("ClientBillingSuiDaoImpl -> getClientBillingSuiYearComboList");
		ArrayList<Object[]> clientBillingSuiYearComboList = new ArrayList<Object[]>();
		Query query = entityManager.createNativeQuery("SELECT DISTINCT"
				+ " cl.year, cl.is_deleted "
				+ " FROM    capspay.cl_client_sui cl"
				+ " WHERE   cl.is_deleted = 0 AND cl.eor_id =:eorId"
				+ " ORDER BY cl.year;");
		query.setParameter("eorId", eorId);
		List<Object[]> yearList = query.getResultList();
		Iterator<Object[]> it = yearList.iterator();
		while (it.hasNext()) {
			Object[] yearObj = (Object[]) it.next();
			clientBillingSuiYearComboList.add(yearObj);
		}
		return clientBillingSuiYearComboList;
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
