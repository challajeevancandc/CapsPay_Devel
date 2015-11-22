package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;
import com.capspay.service.client.ClientCoordinatorService;

@Service(value = "clientCoordinatorService")
@Transactional
public class ClientCoordinatorServiceImpl implements ClientCoordinatorService {
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorServiceImpl.class);
	
	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;

	/**
	 * get all ClientCoordinators values from database and assign it to list of
	 * ClientCoordinators dtos.
	 */
	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Long clientId) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorList");
		try {
			List<ClientCoordinatorDto> clientCoordinatorList = this.clientCoordinatorDao.getClientCoordinatorList(clientId);
			return clientCoordinatorList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	
	/**
	 * adding/updating  ClientCoordinators values to database.
	 */
	@Override
	public ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> saveOrUpdateClientCoordinator");
		Integer duplicate = 0;
		try {
			ClientCoordinator clientCoordinator = new ClientCoordinator();
			BeanUtils.copyProperties(clientCoordinatorDto, clientCoordinator);
			if (clientCoordinator.getClientCoordinatorId() == null || clientCoordinator.getClientCoordinatorId() < 1) {
				clientCoordinator.setClientCoordinatorId(null);
			}
			clientCoordinator.setUpdateDatetime(new Date());
			
			if(clientCoordinatorDto.getDeleted() != 1) {
				duplicate = this.clientCoordinatorDao.checkDuplicateCoOrdinator(clientCoordinatorDto.getClientId(), clientCoordinatorDto.getSecurityUserId());
			}
			if (duplicate > 0 && clientCoordinator.getClientCoordinatorId() == null) {
				clientCoordinatorDto.setMessage("Cannot Save - Coordinator is already added to this Client");
				clientCoordinatorDto.setUpdateCount(-1);
			} else {
				clientCoordinator = this.clientCoordinatorDao.saveOrUpdateClientCoordinator(clientCoordinator);
				BeanUtils.copyProperties(clientCoordinator, clientCoordinatorDto);
			}
			//getting the user based upon securityUserId
			if(clientCoordinatorDto.getDeleted() != 1 && duplicate <=0) {
				User user = this.clientCoordinatorDao.getUserById(clientCoordinator.getSecurityUserId());
				clientCoordinatorDto.setClientCoordinatorName(user.getLastName() +" "+user.getFirstName());
				Client client = this.clientCoordinatorDao.getClientById(clientCoordinator.getClientId());
				clientCoordinatorDto.setClientName(client.getClientName());
			}
			return clientCoordinatorDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * To get the user list for Client Coordinator combo in Client -
	 * NightPremium
	 */

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorsServiceImpl -> getClientCoordinatorComboList");
		try {
			List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorDao.getClientCoordinatorComboList();
			return clientCoordinatorComboDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}

	}

	public void setClientCoordinatorDao(ClientCoordinatorDao clientCoordinatorDao) {
		this.clientCoordinatorDao = clientCoordinatorDao;
	}

}
