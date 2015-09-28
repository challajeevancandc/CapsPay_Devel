package com.capspay.dao.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.Query;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Repository;

import com.capspay.dao.client.ClientSalesPersonDao;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientSalesPerson;

@Repository
public class ClientSalesPersonDaoImpl implements ClientSalesPersonDao {
	private static final Logger logger = LoggerFactory.getLogger(ClientDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;
	
	/**
	 * Get Client Sales Person list 
	 */
	@SuppressWarnings("unchecked")
	@Override
	public List<ClientSalesPerson> getClientSalesPersonList(final Long clientId) {
		logger.info("ClientSalesPersonDaoIpml -> getClientSalesPersonList");
		List<ClientSalesPerson> clientBenefitGroupList = new ArrayList<ClientSalesPerson>();
		try {
			Query resultQuery = entityManager.createNamedQuery(ClientSalesPerson.GET_CLIENT_SALES_PERSON_LIST);
			resultQuery.setParameter("clientId", clientId);
			clientBenefitGroupList =  resultQuery.getResultList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientBenefitGroupList;
		
	}
	
	/**
	 * Save or update client sales person
	 */
	
	@Override
	public ClientSalesPerson saveOrUpdateClientSalesPerson(ClientSalesPerson clientSalesPerson){
		logger.info("ClientSalesPersonDaoImpl -> saveOrUpdateClientSalesPerson");
		Client clientModel = new Client();
		ClientSalesPerson clientSalesPersonModel=new ClientSalesPerson();
		try {
			if(clientSalesPerson.getDeleted() == 1){
				clientModel = (Client)entityManager.find(Client.class, clientSalesPerson.getClientId());
				clientSalesPersonModel.setCustomerNumber(clientModel.getAmCustomerNum());
				clientSalesPersonModel.setDeleted(1);
				clientSalesPersonModel.setUpdateCount(clientSalesPerson.getUpdateCount());
				clientSalesPersonModel.setUpdateDatetime(clientSalesPerson.getUpdateDatetime());
				clientSalesPerson = entityManager.merge(clientSalesPersonModel);
			}
			else if(clientSalesPerson.getClientSalesPersonId()!= null){
				clientModel = (Client)entityManager.find(Client.class, clientSalesPerson.getClientId());
				clientSalesPersonModel.setClientId(clientSalesPerson.getClientId());
				clientSalesPersonModel.setSalesPersonId(clientSalesPerson.getSalesPersonId());
				clientSalesPersonModel.setSalesPersonCode(clientSalesPerson.getSalesPersonCode());
				clientSalesPersonModel.setCustomerNumber(clientModel.getAmCustomerNum());
				clientSalesPersonModel.setRateYear1(clientSalesPerson.getRateYear1());
				clientSalesPersonModel.setRateYear2(clientSalesPerson.getRateYear2());
				clientSalesPersonModel.setRateYear3(clientSalesPerson.getRateYear3());
				clientSalesPersonModel.setEffectiveDate(clientSalesPerson.getEffectiveDate());
				clientSalesPersonModel.setUpdateCount(clientSalesPerson.getUpdateCount());
				clientSalesPersonModel.setUpdateDatetime(clientSalesPerson.getUpdateDatetime());
				clientSalesPersonModel.setUpdateUser(clientSalesPerson.getUpdateUser());
			
				clientSalesPerson = entityManager.merge(clientSalesPersonModel);
			}
			else{
				clientSalesPerson = entityManager.merge(clientSalesPerson);
			}
			
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientSalesPerson;
	}

}
