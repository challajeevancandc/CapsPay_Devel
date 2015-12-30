package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientDao;
import com.capspay.dto.client.ClientDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientHeaderComboDto;
import com.capspay.model.client.Client;
import com.capspay.service.client.ClientService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.Filter;
import com.capspay.utils.JsonUtil;

/**
 * The ClientServiceImpl class performs CRUD operation for the client screen and load the data for client combo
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

	@Override
	public List<ClientHeaderComboDto> getClientHeaderComboList(Integer eorId, Integer clientId, String clientName) throws Exception {
		logger.info("ClientServiceImpl -> getClientHeaderComboList");
		try {
			if (clientId == null) {
				clientId = 0;
			}
			if (clientName == null) {
				clientName = "%";
			} else {
				clientName = "%" + clientName.trim() + "%";
			}
			return clientDao.getClientHeaderComboList(eorId, clientId, clientName);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientDto> getClientLists(Integer eorId, Integer page, Integer startIndex, Integer pageSize, String sortColumn, String sortOrder, String filterParam) throws Exception {
		logger.info("ClientServiceImpl -> getClientLists");
		
		try {
			
			if (sortColumn == null || sortOrder.isEmpty()) {
				sortColumn = "t1.client_name";
			}
			
			if (sortOrder == null || sortOrder.isEmpty()) {
				sortOrder = "ASC";
			}
			
			StringBuilder sortParams = new StringBuilder();
			
			if ("clientName".equalsIgnoreCase(sortColumn)) {
				sortParams.append("t1.client_name " + sortOrder /*+ ", t1.client_type"*/);
			} /*else {
				if ("clientType".equalsIgnoreCase(sortColumn)) {
					sortParams.append("t1.client_type " + sortOrder + ", t1.client_name");
				}
				else {
					sortParams.append("t1.am_dept " + sortOrder + ", " t1.client_name");
				}
			}*/

			StringBuilder filterParams = getFilterParams(filterParam);

			return this.clientDao.getClientList(eorId, page, startIndex, pageSize, sortParams.toString(), filterParams.toString());
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer getTotalClients(final Integer eorId, final String filterParam) throws Exception {
		logger.info("ClientServiceImpl -> getTotalClients");
		try {
			StringBuilder filterParams = getFilterParams(filterParam);
			
			return clientDao.getTotalClients(eorId, filterParams.toString());
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientHeaderComboDto> getCurrentClientDetailByClientId(final Integer clientId) throws Exception {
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
			// check for Concurrency Control
			if (clientDto.getClientId() != null && clientDto.getClientId() > 0) {
				client = getEntityById(Client.class, clientDto.getClientId());
				checkConcurrencyControl(client.getUpdateCount(), clientDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientDto, client);
			//Save/Update
			if (client.getClientId() == null || client.getClientId() <= 0) {
				client.setClientId(null);
				client.setUpdateCount(0);
				client.setCreateDate(new Date());
			} else {
				client.setUpdateCount(clientDto.getUpdateCount() + 1);
			}
			
			if (client.getClientBillingPoolId() == null || client.getClientBillingPoolId() == 0) {
				client.setClientBillingPoolId(null);
			}
			
			/*if (client.getCalcFringes() == null) {
				client.setCalcFringes(1);
			}
			if (client.getCalcTaxes() == null) {
				client.setCalcTaxes(1);
			}
			if (client.getIsCalcFlatPercent() == null) {
				client.setIsCalcFlatPercent(0);
			}*/
			if (client.getIsSendCheckToClient() == null) {
				client.setIsSendCheckToClient(0);
			}
			if (client.getAllowClientUse() == null) {
				client.setAllowClientUse(0);
			}
			if (client.getWaiveMp() == null) {
				client.setWaiveMp(0);
			}
			/*if (client.getIsUseShowMaint() == null) {
				client.setIsUseShowMaint(0);
			}*/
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
	public List<ClientComboDto> getClientItemSelectorList(Integer eorId) throws Exception {
		logger.info("ClientServiceImpl -> getClientItemSelectorList");
		try {
			return this.clientDao.getClientItemSelectorList(eorId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientComboDto> getBillingPoolClientItemSelectorList(Integer eorId, Integer clientBillingPoolId) throws Exception {
		logger.info("ClientServiceImpl -> getBillingPoolClientItemSelectorList");
		try {
			return this.clientDao.getBillingPoolClientItemSelectorList(eorId, clientBillingPoolId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	private StringBuilder getFilterParams(String filterParam) {
		StringBuilder filterParams = new StringBuilder();
		
		if (filterParam != null && !filterParam.isEmpty()) {
			// AND t1.client_name LIKE 'TEST%'
			
			List<Filter> filterList  = JsonUtil.getJsonFilterObject(filterParam);
			
			for (Filter filter : filterList) {
				if ("clientName".equals(filter.getProperty())) {
					filterParams.append(" AND (t1.client_name LIKE '%" + filter.getValue() + "%' OR t1.am_customer_num LIKE '%" + filter.getValue() + "%')");	
				} else if ("clientType".equals(filter.getProperty())) {
					filterParams.append(" AND t1.client_type LIKE '%" + filter.getValue() + "%'");	
				}
			}
		} else {
			filterParams.append(" AND 1 = 1 ");	
		}
		
		return filterParams;
	}
	
	public void setClientDao(ClientDao clientDao) {
		this.clientDao = clientDao;
	}

}
