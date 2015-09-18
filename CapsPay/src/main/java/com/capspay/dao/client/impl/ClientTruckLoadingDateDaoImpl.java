package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientTruckLoadingDateDao;
import com.capspay.model.client.ClientTruckLoadingDate;
/**
 * DB layer for cl_client_venue_load_date(ClientTruckLoadingDate) table
 * 
 * @author svangara
 * 
 */
@Repository
public class ClientTruckLoadingDateDaoImpl implements ClientTruckLoadingDateDao {

	private static final Logger logger = LoggerFactory.getLogger(ClientTruckLoadingDateDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	/**
	 * Get Client Truck Loading Date list
	 */
	@Override
	@SuppressWarnings("unchecked")
	public List<ClientTruckLoadingDate> getClientTruckLoadingDateList(Long clientId, Integer yearKey) {
		logger.info("ClientTruckLoadingDateDaoImpl -> getClientTruckLoadingDateList");
		List<ClientTruckLoadingDate> clientTruckLoadingDateList = new ArrayList<ClientTruckLoadingDate>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientTruckLoadingDate.GET_CLIENT_TRUCK_LOADING_DATE_LIST_BY_YEAR);
			resultQuery.setParameter("clientId", clientId);
			resultQuery.setParameter("yearKey", yearKey);
			clientTruckLoadingDateList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientTruckLoadingDateList;
	}
	
	/**
	 * saving or update Client Truck Loading Date data to database .
	 */
	@Override
	public ClientTruckLoadingDate saveOrUpdateClientTruckLoadingDate(ClientTruckLoadingDate clientTruckLoadingDate) {
		logger.info("ClientTruckLoadingDateDaoImpl -> saveOrUpdateClientTruckLoadingDate");
		try {
			clientTruckLoadingDate = entityManager.merge(clientTruckLoadingDate);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientTruckLoadingDate;
	}

	public void setEntityManager(EntityManager entityManager) {
		this.entityManager = entityManager;
	}
}
