package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientSalespersonDao;
import com.capspay.dto.client.ClientSalespersonDto;
import com.capspay.model.client.ClientSalesperson;
import com.capspay.model.setup.Salesperson;
import com.capspay.service.client.ClientSalespersonService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientSalespersonService")
@Transactional
public class ClientSalespersonServiceImpl extends ConcurrencyControllServiceUtility implements ClientSalespersonService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonServiceImpl.class);

	@Autowired
	ClientSalespersonDao clientSalespersonDao;

	/**
	 * Get all ClientSalesperson values from database and assign it to list of
	 * ClientSalesperson dtos.
	 */
	@Override
	public List<ClientSalespersonDto> getClientSalespersonList(final Long clientId) throws Exception {
		logger.info("ClientSalespersonServiceImpl -> getClientSalespersonList");
		try {
			List<ClientSalesperson> clientSalespersonList = clientSalespersonDao.getClientSalespersonList(clientId);
			List<ClientSalespersonDto> result = new ArrayList<ClientSalespersonDto>();
			for (ClientSalesperson clientSalesperson : clientSalespersonList) {
				ClientSalespersonDto clientSalespersonDto = new ClientSalespersonDto();
				BeanUtils.copyProperties(clientSalesperson, clientSalespersonDto);
				
				Salesperson salesperson = clientSalesperson.getSalesperson();
				clientSalespersonDto.setSalespersonCode(salesperson.getSalespersonCode());
				clientSalespersonDto.setSalespersonName(salesperson.getName());
				result.add(clientSalespersonDto);
			}
			return result;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	

	/**
	 * adding/updating  ClientSalesperson values to database.
	 */

	@Override
	public ClientSalespersonDto saveOrUpdateClientSalesperson(ClientSalespersonDto clientSalespersonDto) throws Exception {
		logger.info("ClientSalespersonServiceImpl -> saveOrUpdateClientSalesperson");
		try {
			ClientSalesperson clientSalesperson = new ClientSalesperson();
			
			if (clientSalespersonDto.getClientSalespersonId() != null && clientSalespersonDto.getClientSalespersonId() > 0) {
				clientSalesperson = getEntityById(ClientSalesperson.class,clientSalespersonDto.getClientSalespersonId());
				checkConcurrencyControl(clientSalesperson.getUpdateCount(),clientSalespersonDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientSalespersonDto, clientSalesperson);
			
			if (clientSalesperson.getClientSalespersonId() == null || clientSalesperson.getClientSalespersonId() < 1) {
				clientSalesperson.setClientSalespersonId(null);
				clientSalesperson.setUpdateCount(0);
				clientSalesperson.setCreateDatetime(new Date());
			}
			else{
				clientSalesperson.setUpdateCount(clientSalespersonDto.getUpdateCount()+1);
			}
			clientSalesperson.setUpdateDatetime(new Date());
			clientSalesperson = this.clientSalespersonDao.saveOrUpdateClientSalesperson(clientSalesperson);
			BeanUtils.copyProperties(clientSalesperson, clientSalespersonDto);
			//getting the benefit group based upon benefit group id
			if(clientSalespersonDto.getDeleted() != 1){
			Salesperson salesperson = this.clientSalespersonDao.getSalespersonById(clientSalesperson.getSalespersonId());
			clientSalespersonDto.setSalespersonCode(salesperson.getSalespersonCode());
			clientSalespersonDto.setSalespersonName(salesperson.getName());
			}
			return clientSalespersonDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setClientSalespersonDao(ClientSalespersonDao clientSalespersonDao) {
		this.clientSalespersonDao = clientSalespersonDao;
	}

}
