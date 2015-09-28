package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import javax.transaction.Transactional;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorsDto;
import com.capspay.model.client.ClientCoordinators;
import com.capspay.service.client.ClientCoordinatorsService;

@Service(value = "clientCoordinatorsService")
@Transactional
public class ClientCoordinatorsServiceImpl implements ClientCoordinatorsService{

	@Autowired
	ClientCoordinatorDao ClientCoordinatorDao;

	/**
	 * get all ClientCoordinators values from database and assign it to list of
	 * ClientCoordinators dtos.
	 */

	public List<ClientCoordinatorsDto> getClientCoordinatorsList(final Long clientId) {
		List<ClientCoordinators> ClientCoordinatorsList = ClientCoordinatorDao.getClientCoordinatorsList(clientId);
	/*	logger.info("ClientCoordinatorsServiceImpl -> getClientCoordinatorsList");*/
		List<ClientCoordinatorsDto> result = new ArrayList<ClientCoordinatorsDto>();
		for (ClientCoordinators ClientCoordinators : ClientCoordinatorsList) {
			ClientCoordinatorsDto ClientCoordinatorsDto = new ClientCoordinatorsDto();
			BeanUtils.copyProperties(ClientCoordinators, ClientCoordinatorsDto);
			result.add(ClientCoordinatorsDto);
		}
		return result;
	}

	/**
	 * adding/updating  ClientCoordinators values to database.
	 */

	public ClientCoordinatorsDto saveOrUpdateClientCoordinators(ClientCoordinatorsDto ClientCoordinatorsDto) {
		ClientCoordinators ClientCoordinators = new ClientCoordinators();
		BeanUtils.copyProperties(ClientCoordinatorsDto, ClientCoordinators);
		if (ClientCoordinators.getCoordinatorId() == null || ClientCoordinators.getCoordinatorId() < 1) {
			ClientCoordinators.setCoordinatorId(null);
		}
		
		ClientCoordinators.setUpdateDatetime(new Date());
		ClientCoordinators = this.ClientCoordinatorDao.saveOrUpdateClientCoordinators(ClientCoordinators);
		//logger.info("ClientCoordinatorsServiceImpl -> saveOrUpdateClientCoordinators");
		BeanUtils.copyProperties(ClientCoordinators, ClientCoordinatorsDto);
		return ClientCoordinatorsDto;
	}

	
	public void setClientCoordinatorDao(ClientCoordinatorDao ClientCoordinatorDao) {
		this.ClientCoordinatorDao = ClientCoordinatorDao;
	}

	
	
	
	
	
	
}
