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

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;
import com.capspay.service.client.ClientCoordinatorService;

@Service(value = "clientCoordinatorsService")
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
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Long clientId) {
		List<ClientCoordinator> clientCoordinatorList = clientCoordinatorDao.getClientCoordinatorList(clientId);
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorList");
		List<ClientCoordinatorDto> result = new ArrayList<ClientCoordinatorDto>();
		for (ClientCoordinator clientCoordinator : clientCoordinatorList) {
			ClientCoordinatorDto clientCoordinatorDto = new ClientCoordinatorDto();
			BeanUtils.copyProperties(clientCoordinator, clientCoordinatorDto);
			
			User user = clientCoordinator.getUserObj();
			clientCoordinatorDto.setClientCoordinatorName(user.getLastName()+" "+user.getFirstName());
			Client client = clientCoordinator.getClientObj();
			clientCoordinatorDto.setClientName(client.getClientName());
			result.add(clientCoordinatorDto);
		}
		return result;
	}
	
//	public List<ClientCoordinatorListDto> getClientCoordinatorList(final Long clientId) {
//		List<ClientCoordinatorListDto> clientCoordinatorListDtos = new ArrayList<ClientCoordinatorListDto>(); 
//		List<Object[]> ClientCoordinatorList = clientCoordinatorDao.getClientCoordinatorList(clientId);
//		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorList");
//		for (Object[] clientCoordinator : ClientCoordinatorList) {
//			ClientCoordinatorListDto clientCoordinatorListDto = new ClientCoordinatorListDto();
//			clientCoordinatorListDto.setClientCoordinatorId((BigInteger) clientCoordinator[0]);
//			clientCoordinatorListDto.setClientId((BigInteger) clientCoordinator[1]);
//			clientCoordinatorListDto.setClientName((String) clientCoordinator[2]);
//			clientCoordinatorListDto.setSecurityUserId((BigInteger) clientCoordinator[3]);
//			clientCoordinatorListDto.setClientCoordinatorName((String) clientCoordinator[4]);
//			clientCoordinatorListDto.setDeleted((Integer) clientCoordinator[5]);
//			clientCoordinatorListDto.setUpdateUser((BigInteger) clientCoordinator[6]);
//			clientCoordinatorListDtos.add(clientCoordinatorListDto);
//		}
//		return clientCoordinatorListDtos;
//	}
	
	/**
	 * adding/updating  ClientCoordinators values to database.
	 */
	@Override
	public ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) {
		ClientCoordinator clientCoordinator = new ClientCoordinator();
		BeanUtils.copyProperties(clientCoordinatorDto, clientCoordinator);
		if (clientCoordinator.getClientCoordinatorId() == null || clientCoordinator.getClientCoordinatorId() < 1) {
			clientCoordinator.setClientCoordinatorId(null);
		}
		clientCoordinator.setUpdateDatetime(new Date());
		clientCoordinator = this.clientCoordinatorDao.saveOrUpdateClientCoordinator(clientCoordinator);
		logger.info("ClientCoordinatorServiceImpl -> saveOrUpdateClientCoordinator");
		BeanUtils.copyProperties(clientCoordinator, clientCoordinatorDto);
		
		//getting the user based upon securityUserId
		if(clientCoordinatorDto.getDeleted() != 1) {
			User user = this.clientCoordinatorDao.getUserById(clientCoordinator.getSecurityUserId());
			clientCoordinatorDto.setClientCoordinatorName(user.getLastName() +" "+user.getFirstName());
			Client client = this.clientCoordinatorDao.getClientById(clientCoordinator.getClientId());
			clientCoordinatorDto.setClientName(client.getClientName());
		}
		return clientCoordinatorDto;
	}

	/**
	 * To get the user list for Client Coordinator combo in Client -
	 * NightPremium
	 */

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() {
		logger.info("ClientCoordinatorsServiceImpl -> getClientCoordinatorComboList");
		//List<User> userArray = this.clientCoordinatorDao.getClientCoordinatorComboList();
		List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorDao.getClientCoordinatorComboList();
		/*for (User user : userArray) {
			UserClientCoordinatorComboDto clientCoordinatorComboDto = new UserClientCoordinatorComboDto();
			clientCoordinatorComboDto.setSecurityUserId(user.getSecurityUserId());
			clientCoordinatorComboDto.setFirstName(user.getFirstName());
			clientCoordinatorComboDto.setLastName(user.getLastName());
			clientCoordinatorComboDtoList.add(clientCoordinatorComboDto);
		}*/
		return clientCoordinatorComboDtoList;

	}

	public void setClientCoordinatorDao(ClientCoordinatorDao clientCoordinatorDao) {
		this.clientCoordinatorDao = clientCoordinatorDao;
	}

	
	
	
	
	
	
}
