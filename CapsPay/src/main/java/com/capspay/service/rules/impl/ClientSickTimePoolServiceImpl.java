package com.capspay.service.rules.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.rules.ClientSickTimePoolDao;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.combo.ClientSickTimePoolComboDto;
import com.capspay.dto.rules.ClientSickTimePoolDto;
import com.capspay.model.rules.ClientSickTimePool;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.rules.ClientSickTimePoolService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "clientSickTimePoolService")
@Transactional
public class ClientSickTimePoolServiceImpl extends ConcurrencyControllServiceUtility implements ClientSickTimePoolService {
	private static final Logger logger = LoggerFactory.getLogger(ClientSickTimePoolServiceImpl.class);

	@Autowired
	ClientSickTimePoolDao clientSickTimePoolDao;

	@Override
	public List<ClientSickTimePoolDto> getClientSickTimePoolList(Integer eorId) {
		logger.info("ClientSickTimePoolServiceImpl -> getClientSickTimePoolList");
		List<ClientSickTimePoolDto> clientSickTimePoolList = clientSickTimePoolDao.getClientSickTimePoolList(eorId);
		return clientSickTimePoolList;
	}

	@Override
	public ClientSickTimePoolDto saveOrUpdateClientSickTimePool(ClientSickTimePoolDto clientSickTimePoolDto) throws Exception {
		logger.info("ClientSickTimePoolServiceImpl -> saveOrUpdateClientSickTimePool");
		try {
			ClientSickTimePool clientSickTimePool = new ClientSickTimePool();
			// Concurrency Control
			if (clientSickTimePoolDto.getClientSickTimePoolId() != null && clientSickTimePoolDto.getClientSickTimePoolId() > 0) {
				clientSickTimePool = getEntityById(ClientSickTimePool.class, clientSickTimePoolDto.getClientSickTimePoolId());
				checkConcurrencyControl(clientSickTimePool.getUpdateCount(), clientSickTimePoolDto.getUpdateCount());
			}

			// Save/Update/Delete
			BeanUtils.copyProperties(clientSickTimePoolDto, clientSickTimePool);
			if (clientSickTimePool.getClientSickTimePoolId() == null || clientSickTimePool.getClientSickTimePoolId() < 1) {
				clientSickTimePool.setClientSickTimePoolId(null);
				clientSickTimePool.setUpdateCount(0);
				clientSickTimePool.setCreatedBy(clientSickTimePoolDto.getUpdateUser());
				clientSickTimePool.setCreateDatetime(new Date());
			} else {
				clientSickTimePool.setUpdateCount(clientSickTimePoolDto.getUpdateCount() + 1);
			}
			clientSickTimePool.setUpdateDatetime(new Date());
			clientSickTimePool = this.clientSickTimePoolDao.saveOrUpdateClientSickTimePool(clientSickTimePool);
			BeanUtils.copyProperties(clientSickTimePool, clientSickTimePoolDto);

			if (clientSickTimePoolDto.getSickTimePoolClientDtoList() != null && !clientSickTimePoolDto.getSickTimePoolClientDtoList().isEmpty() && clientSickTimePoolDto.getDeleted() == 0) {
				String selectedClientIds = ApplicationConstants.EMPTY_STRING;
				int clientSickTimePoolId = 0;
				int updateUser = 0;
				for (int i = 0; i < clientSickTimePoolDto.getSickTimePoolClientDtoList().size(); i++) {
					if (selectedClientIds.length() > 0)
						selectedClientIds += ApplicationConstants.STR_COMMA_SPACE;
					selectedClientIds += clientSickTimePoolDto.getSickTimePoolClientDtoList().get(i).getClientId();
					clientSickTimePoolId = clientSickTimePoolDto.getClientSickTimePoolId();
					updateUser = clientSickTimePoolDto.getUpdateUser();
				}
				String clientIds = "(" + selectedClientIds + ")";
				this.clientSickTimePoolDao.updatePoolSickTimeClient(clientIds, clientSickTimePoolId, updateUser);
			} else {
				this.clientSickTimePoolDao.removeAllFromPoolSickTimeClient(clientSickTimePoolDto.getClientSickTimePoolId(), clientSickTimePoolDto.getUpdateUser());
			}
			return clientSickTimePoolDto;
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}

	}

	
	@Override
	public List<ClientSickTimePoolComboDto> getClientSickTimePoolComboList(final Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolServiceImpl -> getClientSickTimePoolComboList");
		List<ClientSickTimePoolComboDto> clientSickTimePoolComboList = new ArrayList<ClientSickTimePoolComboDto>();
		try {
			clientSickTimePoolComboList = this.clientSickTimePoolDao.getClientSickTimePoolComboList(eorId);
		} catch (Exception e) {
			logger.error(e.getMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return clientSickTimePoolComboList;
	}
	 

	@Override
	public List<ClientComboDto> getSubscribedClientList(final Integer clientSickTimePoolId, final Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolServiceImpl -> getSubscribedClientList");
		try {
			return clientSickTimePoolDao.getSubscribedClientList(clientSickTimePoolId, eorId);
		} catch (Exception e) {
			logger.error(e.getMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public List<ClientComboDto> getUnSubscribedClientList(final Integer clientSickTimePoolId, final Integer eorId) throws Exception {
		logger.info("ClientSickTimePoolServiceImpl -> getUnsubscribedClientList");
		try {
			return clientSickTimePoolDao.getUnSubscribedClientList(clientSickTimePoolId, eorId);
		} catch (Exception e) {
			logger.error(e.getMessage());
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientSickTimePoolDao(ClientSickTimePoolDao clientSickTimePoolDao) {
		this.clientSickTimePoolDao = clientSickTimePoolDao;
	}

}