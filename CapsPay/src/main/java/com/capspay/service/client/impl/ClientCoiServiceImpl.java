package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientCoiDao;
import com.capspay.dto.client.ClientCoiDto;
import com.capspay.model.client.ClientCoi;
import com.capspay.service.client.ClientCoiService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientCoiService")
@Transactional
public class ClientCoiServiceImpl extends ConcurrencyControllServiceUtility implements ClientCoiService {

	private static final Logger logger = LoggerFactory.getLogger(ClientCoiServiceImpl.class);
	
	@Autowired
	ClientCoiDao clientCoiDao;
	
	@Override
	public List<ClientCoiDto> getClientCOIList(Integer clientId) throws Exception {
		logger.info("ClientCoiServiceImpl -> getClientCOIList");
		try {
			return clientCoiDao.getClientCOIList(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	@Override
	public ClientCoiDto saveOrUpdateClientCOI(ClientCoiDto clientCoiDto) throws Exception {
		logger.info("ClientCoiServiceImpl -> saveOrUpdateClientCOI");
		try {
			ClientCoi clientCoi = new ClientCoi();
			//Concurrency control
			if (clientCoiDto.getClientCoiId() != null && clientCoiDto.getClientCoiId() > 0) {
				clientCoi = getEntityById(ClientCoi.class, clientCoiDto.getClientCoiId());
				checkConcurrencyControl(clientCoi.getUpdateCount(), clientCoiDto.getUpdateCount());
			}
			if (clientCoiDto.getGlExpirationStartDate().isEmpty()) {
				clientCoiDto.setGlExpirationStartDate(null);
			}
			if (clientCoiDto.getGlExpirationEndDate().isEmpty()) {
				clientCoiDto.setGlExpirationEndDate(null);
			}
			if (clientCoiDto.getAutoExpirationStartDate().isEmpty()) {
				clientCoiDto.setAutoExpirationStartDate(null);
			}
			if (clientCoiDto.getAutoExpirationEndDate().isEmpty()) {
				clientCoiDto.setAutoExpirationEndDate(null);
			}
			if (clientCoiDto.getUmbrellaExpirationStartDate().isEmpty()) {
				clientCoiDto.setUmbrellaExpirationStartDate(null);
			}
			if (clientCoiDto.getUmbrellaExpirationEndDate().isEmpty()) {
				clientCoiDto.setUmbrellaExpirationEndDate(null);
			}
			if (clientCoiDto.getwCompExpirationStartDate().isEmpty()) {
				clientCoiDto.setwCompExpirationStartDate(null);
			}
			if (clientCoiDto.getwCompExpirationEndDate().isEmpty()) {
				clientCoiDto.setwCompExpirationEndDate(null);
			}
			BeanUtils.copyProperties(clientCoiDto, clientCoi);
			if (clientCoi.getClientCoiId() == null || clientCoi.getClientCoiId() < 1) {
				clientCoi.setClientCoiId(null);
				clientCoi.setUpdateCount(0);
			} else {
				clientCoi.setUpdateCount(clientCoiDto.getUpdateCount() + 1);
			}
			clientCoi.setUpdateDatetime(new Date());
			clientCoi = clientCoiDao.saveOrUpdateClientCOI(clientCoi);
			BeanUtils.copyProperties(clientCoi, clientCoiDto);
			return clientCoiDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientCoiDao(ClientCoiDao clientCoiDao) {
		this.clientCoiDao = clientCoiDao;
	}
	
}
