package com.capspay.service.client.impl;

import java.util.ArrayList;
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

	/**
	 * get all Client Billing Contact values from database and assign it to list of
	 * ClientBillingContact dtos.
	 */
	@Override
	public List<ClientBillingContactDto> getClientBillingContactList(Long clientId) throws Exception {
		logger.info("ClientBillingContactServiceImpl -> saveOrUpdateClientBillingContact");
		try {
			List<ClientBillingContact> clientBillingContactList = clientBillingContactDao.getClientBillingContactList(clientId);
			List<ClientBillingContactDto> result = new ArrayList<ClientBillingContactDto>();
			for (ClientBillingContact clientBillingContact : clientBillingContactList) {
				ClientBillingContactDto clientBillingContactDto = new ClientBillingContactDto();
				BeanUtils.copyProperties(clientBillingContact, clientBillingContactDto);
				result.add(clientBillingContactDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding/updating setup Client Billing Contact values to database.
	 */

	@Override
	public ClientBillingContactDto saveOrUpdateClientBillingContact(ClientBillingContactDto clientBillingContactDto) throws Exception {
		logger.info("ClientBillingContactServiceImpl -> saveOrUpdateClientBillingContact");
		try {
			clientBillingContactDto.setClientName("");
			clientBillingContactDto.setContactDear("");
			ClientBillingContact clientBillingContact = new ClientBillingContact();
			if (clientBillingContactDto.getClientBillingContactId() != null && clientBillingContactDto.getClientBillingContactId() > 0) {
				clientBillingContact = getEntityById(ClientBillingContact.class,clientBillingContactDto.getClientBillingContactId());
				checkConcurrencyControl(clientBillingContact.getUpdateCount(),clientBillingContactDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientBillingContactDto, clientBillingContact);
			if (clientBillingContact.getClientBillingContactId() <= 0) {
				clientBillingContact.setClientBillingContactId(null);
			}
			clientBillingContact = this.clientBillingContactDao.saveOrUpdateClientBillingContact(clientBillingContact);
			BeanUtils.copyProperties(clientBillingContact, clientBillingContactDto);
			return clientBillingContactDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientBillingContactDao(ClientBillingContactDao clientBillingContactDao) {
		this.clientBillingContactDao = clientBillingContactDao;
	}
	
}
