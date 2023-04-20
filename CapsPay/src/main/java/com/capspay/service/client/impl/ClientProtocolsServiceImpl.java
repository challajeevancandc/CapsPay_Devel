package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientProtcolsDao;
import com.capspay.dto.client.ClientProtocolsDto;
import com.capspay.model.client.ClientProtocols;
import com.capspay.service.client.ClientProtocolsService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientProtocolsService")
@Transactional
public class ClientProtocolsServiceImpl extends ConcurrencyControllServiceUtility implements ClientProtocolsService {

	private static final Logger logger = LoggerFactory.getLogger(ClientProtocolsServiceImpl.class);

	@Autowired
	ClientProtcolsDao clientProtocolsDao;

	/*
	 * (non-Javadoc)
	 * @see com.capspay.service.client.ClientProtocolsService#getClientProtocolsDetails(java.lang.Integer)
	 */
	@Override
	public List<ClientProtocolsDto> getClientProtocolsDetails(Long clientId) throws Exception {
		logger.info("Entry into getClientProtocolsDetails method clientId : " + clientId);
		try {
			return clientProtocolsDao.getClientProtocolsList(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	/*
	 * (non-Javadoc)
	 * @see com.capspay.service.client.ClientProtocolsService#saveOrUpdateClientProtocols(com.capspay.dto.client.ClientProtocolsDto)
	 */
	@Override
	public ClientProtocolsDto saveOrUpdateClientProtocols(ClientProtocolsDto clientProtocolsDto) throws Exception {
		logger.info("Entry into saveOrUpdateClientProtocols method ");
		ClientProtocols clientProtocols = new ClientProtocols();
		BeanUtils.copyProperties(clientProtocolsDto, clientProtocols);
		if (clientProtocols.getClientProtocolId() == null || clientProtocols.getClientProtocolId() < 1) {
			clientProtocols.setClientProtocolId(null);
			clientProtocols.setUpdateCount(0);
		} else {
			clientProtocols.setUpdateCount(clientProtocolsDto.getUpdateCount() == null ?0:clientProtocolsDto.getUpdateCount() + 1);
		}
		clientProtocols.setUpdateDatetime(new Date());
		if(clientProtocols.getDeleted() == null) {
			clientProtocols.setDeleted(0);
		}
		clientProtocols = clientProtocolsDao.saveClientProtocols(clientProtocols);
		BeanUtils.copyProperties(clientProtocols, clientProtocolsDto);
		clientProtocolsDto.setClientProtocolId(clientProtocols.getClientProtocolId());
		return clientProtocolsDto;
	}

	public void setClientProtocolsDao(ClientProtcolsDao clientProtocolsDao) {
		this.clientProtocolsDao = clientProtocolsDao;
	}
	
	@Override
	public Integer getExistingClientProtocol(Integer clientId) throws Exception {
		logger.info("Entry into getExistingClientProtocol method clientId : " + clientId);
		try {
			return clientProtocolsDao.getExistingClientProtocol(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
}
