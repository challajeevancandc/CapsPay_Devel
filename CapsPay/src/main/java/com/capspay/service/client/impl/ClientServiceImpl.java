package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.model.client.Client;
import com.capspay.service.client.ClientService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

/**
 * This service class performs CRUD operation for the cl_client(Clients) table
 * 
 * @author svangara
 * 
 */

@Service(value = "clientService")
@Transactional
public class ClientServiceImpl extends ConcurrencyControllServiceUtility implements ClientService {

	private static final Logger logger = LoggerFactory.getLogger(ClientServiceImpl.class);

	@Autowired
	ClientDao clientDao;

	/**
	 * To get the Clients list for Clients combo in header - Clients
	 */

	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Long eorId, Long clientId, String clientName) throws Exception {
		logger.info("ClientServiceImpl -> getClientHeaderComboList");
		try {
			if (clientId == null) {
				clientId = 0L;
			}
			if (clientName == null) {
				clientName = "%";
			} else {
				clientName = "%"+clientName.trim()+"%";
			}
			return clientDao.getClientHeaderComboList(eorId, clientId, clientName);
		} catch(Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientDto> getClientLists(final Long eorId,  final Integer page, final Integer startIndex, final Integer pageSize, final String sortColumn, final String sortOrder, final String filterParam ) throws Exception {
		logger.info("ClientServiceImpl -> getClientLists");
		try {
			return this.clientDao.getClientList(eorId, page, startIndex , pageSize, sortColumn, sortOrder, filterParam);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public Long getTotalClients(Long eorId) throws Exception {
		logger.info("ClientServiceImpl -> getTotalClients");
		try {
			return clientDao.getTotalClients(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<Object[]> getCurrentClientDetailByClientId(final Long clientId) throws Exception {
		logger.info("ClientServiceImpl -> getCurrentClientDetailByClientId");
		try {
			return clientDao.getCurrentClientDetailByClientId(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public ClientDto saveOrUpdateClient(ClientDto clientDto) throws Exception {
		logger.info("ClientServiceImpl -> saveOrUpdateClient");
		try {
			Client client = new Client();
			if (clientDto.getClientId() != null && clientDto.getClientId() > 0) {
				client = getEntityById(Client.class,clientDto.getClientId());
				checkConcurrencyControl(client.getUpdateCount(),clientDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientDto, client);
			if (client.getClientId() == null || client.getClientId() <= 0) {
				client.setClientId(null);
				client.setUpdateCount(0);
			} else {
				 client.setUpdateCount(clientDto.getUpdateCount() + 1);
			}
			if (client.getCalcFringes() == null) {
				client.setCalcFringes(1);
			}
			if (client.getCalcTaxes() == null) {
				client.setCalcTaxes(1);
			}
			if (client.getIsCalcFlatPercent() == null) {
				client.setIsCalcFlatPercent(0);
			}
			if (client.getIsSendCheckToClient() == null) {
				client.setIsSendCheckToClient(0);
			}
			if (client.getAllowClientUse() == null) {
				client.setAllowClientUse(0);
			}
			if(client.getWaiveMp() == null) {
				client.setWaiveMp(0);
			}
			if (client.getIsUseShowMaint() == null) {
				client.setIsUseShowMaint(0);
			}
			client.setUpdateDatetime(new Date());
			client = this.clientDao.saveOrUpdateClient(client);
			BeanUtils.copyProperties(client, clientDto);
			return clientDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientComboDto> getClientItemSelectorList(Long eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientItemSelectorList");
		try {
			return this.clientDao.getClientItemSelectorList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ClientComboDto> getBillingPoolClientItemSelectorList(Long eorId, Long clientBillingPoolId) throws Exception {
		try {
			logger.info("ClientServiceImpl -> getBillingPoolClientItemSelectorList");
			return this.clientDao.getBillingPoolClientItemSelectorList(eorId, clientBillingPoolId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setClientDao(ClientDao clientDao) {
		this.clientDao = clientDao;
	}

}
