package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientCoordinatorDao;
import com.capspay.dto.client.ClientCoordinatorDto;
import com.capspay.dto.client.StudioPlusClientCoordinatorDto;
import com.capspay.dto.combo.UserClientCoordinatorComboDto;
import com.capspay.model.client.Client;
import com.capspay.model.client.ClientCoordinator;
import com.capspay.model.security.User;
import com.capspay.service.client.ClientCoordinatorService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "clientCoordinatorService")
@Transactional
public class ClientCoordinatorServiceImpl implements ClientCoordinatorService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientCoordinatorServiceImpl.class);

	@Autowired
	ClientCoordinatorDao clientCoordinatorDao;

	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorList(final Integer clientId) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorList");
		try {
			List<ClientCoordinatorDto> clientCoordinatorList = this.clientCoordinatorDao.getClientCoordinatorList(clientId);
			return clientCoordinatorList;
		} catch (Exception e) {
			logger.error("Error message : " + e.getStackTrace());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public ClientCoordinatorDto saveOrUpdateClientCoordinator(ClientCoordinatorDto clientCoordinatorDto) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> saveOrUpdateClientCoordinator");
		Integer duplicate = 0;
		try {
			ClientCoordinator clientCoordinator = new ClientCoordinator();
			BeanUtils.copyProperties(clientCoordinatorDto, clientCoordinator);
			
			//Save/Update
			if (clientCoordinator.getClientCoordinatorId() == null || clientCoordinator.getClientCoordinatorId() < 1) {
				clientCoordinator.setClientCoordinatorId(null);
			}
			if (clientCoordinator.getSecurityUserId() == null || clientCoordinator.getSecurityUserId() == 0) {
				clientCoordinator.setSecurityUserId(null);
			}
			if (clientCoordinator.getCoordinatorType().isEmpty()) {
				clientCoordinator.setCoordinatorType(null);
			}
			clientCoordinator.setUpdateDatetime(new Date());
			//Checking Duplicates
			if (clientCoordinatorDto.getDeleted() != 1) {
				duplicate = this.clientCoordinatorDao.checkDuplicateCoOrdinator(clientCoordinatorDto.getClientId(), clientCoordinatorDto.getSecurityUserId());
			}
			if (duplicate > 0 && clientCoordinator.getClientCoordinatorId() == null) {
				clientCoordinatorDto.setMessage("Cannot Save - Coordinator is already added to this Client");
				clientCoordinatorDto.setUpdateCount(-1);
			} else {
				clientCoordinator = this.clientCoordinatorDao.saveOrUpdateClientCoordinator(clientCoordinator);
				BeanUtils.copyProperties(clientCoordinator, clientCoordinatorDto);
			}
			// getting the user based upon securityUserId
			if (clientCoordinatorDto.getDeleted() != 1 && duplicate <= 0) {
				User user = this.clientCoordinatorDao.getUserById(clientCoordinator.getSecurityUserId());
				clientCoordinatorDto.setClientCoordinatorName(user.getLastName() + ApplicationConstants.EMPTY_STRING + user.getFirstName());
				Client client = this.clientCoordinatorDao.getClientById(clientCoordinator.getClientId());
				clientCoordinatorDto.setClientName(client.getClientName());
			}
			return clientCoordinatorDto;
		} catch (Exception e) {
			logger.error("Error message : " + e.getStackTrace());
			throw e;
		}
	}

	@Override
	public List<UserClientCoordinatorComboDto> getClientCoordinatorComboList() throws Exception {
		logger.info("ClientCoordinatorsServiceImpl -> getClientCoordinatorComboList");
		try {
			List<UserClientCoordinatorComboDto> clientCoordinatorComboDtoList = this.clientCoordinatorDao.getClientCoordinatorComboList();
			return clientCoordinatorComboDtoList;
		} catch (Exception e) {
			logger.error("Error message : " + e.getStackTrace());
			throw e;
		}
	}

	@Override
	public List<ClientCoordinatorDto> getClientCoordinatorComboWorkList(final Integer eorId) throws Exception {
		logger.info("ClientCoordinatorServiceImpl -> getClientCoordinatorComboWorkList");
		try {
			List<ClientCoordinatorDto> clientCoordinatorComboList = this.clientCoordinatorDao.getClientCoordinatorComboWorkList(eorId);
			return clientCoordinatorComboList;
		} catch (Exception e) {
			throw e;
		}
	}
	
	public void setClientCoordinatorDao(ClientCoordinatorDao clientCoordinatorDao) {
		this.clientCoordinatorDao = clientCoordinatorDao;
	}

	@Override
	public Integer checkIsClientOnboardedToStudioPlus(Integer clientId) throws Exception {
		return clientCoordinatorDao.checkIsClientOnboardedToStudioPlus(clientId);
	}

	@Override
	public List<StudioPlusClientCoordinatorDto> getStudioPlusClientCoordinatorList(Integer securityUserId)
			throws Exception {
		return clientCoordinatorDao.getStudioPlusClientCoordinatorList(securityUserId);
	}

}
