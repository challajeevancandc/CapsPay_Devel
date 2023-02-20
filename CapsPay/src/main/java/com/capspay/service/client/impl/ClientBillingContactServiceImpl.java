package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientBillingContactDao;
import com.capspay.dto.client.ClientBillingContactDto;
import com.capspay.model.client.ClientBillingContact;
import com.capspay.service.client.ClientBillingContactService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the
 * cl_client_billing_contact(ClientBillingContact) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientBillingContactService")
@Transactional
public class ClientBillingContactServiceImpl extends ConcurrencyControllServiceUtility implements ClientBillingContactService {

	private static final Logger logger = LoggerFactory.getLogger(ClientBillingContactServiceImpl.class);

	@Autowired
	ClientBillingContactDao clientBillingContactDao;

	@Override
	public List<ClientBillingContactDto> getClientBillingContactList(Integer clientId) throws Exception {
		logger.info("ClientBillingContactServiceImpl -> getClientBillingContactList");
		List<ClientBillingContactDto> clientBillingContactList = new ArrayList<ClientBillingContactDto>();
		try {
			clientBillingContactList = clientBillingContactDao.getClientBillingContactList(clientId);
			return clientBillingContactList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientBillingContactDto saveOrUpdateClientBillingContact(ClientBillingContactDto clientBillingContactDto) throws Exception {
		logger.info("ClientBillingContactServiceImpl -> saveOrUpdateClientBillingContact");
		try {
			clientBillingContactDto.setClientName(ApplicationConstants.EMPTY_STRING);
			clientBillingContactDto.setContactDear(ApplicationConstants.EMPTY_STRING);
			ClientBillingContact clientBillingContact = new ClientBillingContact();
			
			//Concurrency Control
			if (clientBillingContactDto.getClientBillingContactId() != null && clientBillingContactDto.getClientBillingContactId() > 0) {
				clientBillingContact = getEntityById(ClientBillingContact.class, clientBillingContactDto.getClientBillingContactId());
				checkConcurrencyControl(clientBillingContact.getUpdateCount(), clientBillingContactDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientBillingContactDto, clientBillingContact);
			
			//Save/Update Record 
			if (clientBillingContact.getClientBillingContactId() == null || clientBillingContact.getClientBillingContactId() <= 0) {
				clientBillingContact.setClientBillingContactId(null);
				clientBillingContact.setUpdateCount(0);
			} else {
				clientBillingContact.setUpdateCount(clientBillingContactDto.getUpdateCount() + 1);
			}
			if (clientBillingContact.getClientId() == null || clientBillingContact.getClientId() == 0) {
				clientBillingContact.setClientId(null);
			}
			if (clientBillingContact.getIsCpas() == null) {
				clientBillingContact.setIsCpas(0);
			}
			if (clientBillingContact.getIsLajit() == null) {
				clientBillingContact.setIsLajit(0);
			}
			if (clientBillingContact.getIsCapspay() == null) {
				clientBillingContact.setIsCapspay(0);
			}
			if (clientBillingContact.getIsEtc() == null) {
				clientBillingContact.setIsEtc(0);
			}
			if (clientBillingContact.getIsProductionIncentives() == null) {
				clientBillingContact.setIsProductionIncentives(0);
			}
			if (clientBillingContact.getIsLaborRelations() == null) {
				clientBillingContact.setIsLaborRelations(0);
			}
			if (clientBillingContact.getIsCommercialFreelancers() == null) {
				clientBillingContact.setIsCommercialFreelancers(0);
			}
			if (clientBillingContact.getIsExecutives() == null) {
				clientBillingContact.setIsExecutives(0);
			}
			if (clientBillingContact.getIsFinance() == null) {
				clientBillingContact.setIsFinance(0);
			}
			if (clientBillingContact.getIsFilmCommissionersOffice() == null) {
				clientBillingContact.setIsFilmCommissionersOffice(0);
			}
			if (clientBillingContact.getIsProductionAccountants() == null) {
				clientBillingContact.setIsProductionAccountants(0);
			}
			if (clientBillingContact.getIsSales() == null) {
				clientBillingContact.setIsSales(0);
			}
			if (clientBillingContact.getIsReceiveARCommunications() == null) {
				clientBillingContact.setIsReceiveARCommunications(0);
			}
			if (clientBillingContact.getIsWorksite() == null) {
				clientBillingContact.setIsWorksite(0);
			}
			if (clientBillingContact.getIsStaffing() == null) {
				clientBillingContact.setIsStaffing(0);
			}
			
			clientBillingContact.setUpdateDatetime(new Date());
			clientBillingContact = this.clientBillingContactDao.saveOrUpdateClientBillingContact(clientBillingContact);
			BeanUtils.copyProperties(clientBillingContact, clientBillingContactDto);
			return clientBillingContactDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ClientBillingContactDto> getClientBillingContactComboList(Integer clientId) throws Exception {
		logger.info("ClientBillingContactServiceImpl -> getClientBillingContactComboList");
		List<ClientBillingContactDto> clientBillingContactComboList = new ArrayList<ClientBillingContactDto>();
		try {
			clientBillingContactComboList = clientBillingContactDao.getClientBillingContactComboList(clientId);
			return clientBillingContactComboList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	public void setClientBillingContactDao(ClientBillingContactDao clientBillingContactDao) {
		this.clientBillingContactDao = clientBillingContactDao;
	}

}
