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

@Service(value = "clientSalespersonService")
@Transactional
public class ClientSalespersonServiceImpl implements ClientSalespersonService{
	
	private static final Logger logger = LoggerFactory.getLogger(ClientSalespersonServiceImpl.class);

	@Autowired
	ClientSalespersonDao clientSalespersonDao;

	/**
	 * Get all ClientSalesperson values from database and assign it to list of
	 * ClientSalesperson dtos.
	 */
	@Override
	public List<ClientSalespersonDto> getClientSalespersonList(final Long clientId) {
		List<ClientSalesperson> clientSalespersonList = clientSalespersonDao.getClientSalespersonList(clientId);
		logger.info("ClientSalespersonServiceImpl -> getClientSalespersonList");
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
	}
	
	

	/**
	 * adding/updating  ClientSalesperson values to database.
	 */

	@Override
	public ClientSalespersonDto saveOrUpdateClientSalesperson(ClientSalespersonDto clientSalespersonDto) {
		ClientSalesperson clientSalesperson = new ClientSalesperson();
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
		logger.info("ClientSalespersonServiceImpl -> saveOrUpdateClientSalesperson");
		BeanUtils.copyProperties(clientSalesperson, clientSalespersonDto);
		//getting the benefit group based upon benefit group id
		if(clientSalespersonDto.getDeleted() != 1){
		Salesperson salesperson = this.clientSalespersonDao.getSalespersonById(clientSalesperson.getSalespersonId());
		clientSalespersonDto.setSalespersonCode(salesperson.getSalespersonCode());
		clientSalespersonDto.setSalespersonName(salesperson.getName());
		}
		return clientSalespersonDto;
	}

	public void setClientSalespersonDao(ClientSalespersonDao clientSalespersonDao) {
		this.clientSalespersonDao = clientSalespersonDao;
	}

}
