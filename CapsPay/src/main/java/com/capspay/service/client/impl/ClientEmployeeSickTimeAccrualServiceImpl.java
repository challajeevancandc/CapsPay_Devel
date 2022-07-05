package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientEmployeeSickTimeAccrualDao;
import com.capspay.dto.client.ClientEmployeeSickTimeAccrualDto;
import com.capspay.model.client.ClientEmployeeSickTimeAccrual;
import com.capspay.service.client.ClientEmployeeSickTimeAccrualService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientEmployeeSickTimeAccrualService")
@Transactional
public class ClientEmployeeSickTimeAccrualServiceImpl extends ConcurrencyControllServiceUtility implements ClientEmployeeSickTimeAccrualService {

	private static final Logger logger = LoggerFactory.getLogger(ClientEmployeeSickTimeAccrualServiceImpl.class);

	@Autowired
	ClientEmployeeSickTimeAccrualDao clientEmployeeSickTimeAccrualDao;

	
	@Override
	public List<ClientEmployeeSickTimeAccrualDto> getClientEmployeeSickTimeAccrualList(final Integer clientId) throws Exception {
		logger.info("ClientEmployeeSickTimeAccrualServiceImpl -> getClientEmployeeSickTimeAccrualList");
		try {
			return clientEmployeeSickTimeAccrualDao.getClientEmployeeSickTimeAccrualList(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientEmployeeSickTimeAccrualDto saveOrUpdateClientEmployeeSickTimeAccrual(ClientEmployeeSickTimeAccrualDto clientEmployeeSickTimeAccrualDto) throws Exception {
		logger.info("ClientEmployeeSickTimeAccrualServiceImpl -> saveOrUpdateClientEmployeeSickTimeAccrual");
		try {
			ClientEmployeeSickTimeAccrual clientEmployeeSickTimeAccrual = new ClientEmployeeSickTimeAccrual();
			//Concurrency control
			if (clientEmployeeSickTimeAccrualDto.getClientEmployeeSickTimeAccrualId() != null && clientEmployeeSickTimeAccrualDto.getClientEmployeeSickTimeAccrualId() > 0) {
				clientEmployeeSickTimeAccrual = getEntityById(ClientEmployeeSickTimeAccrual.class, clientEmployeeSickTimeAccrualDto.getClientEmployeeSickTimeAccrualId());
				checkConcurrencyControl(clientEmployeeSickTimeAccrual.getUpdateCount(), clientEmployeeSickTimeAccrualDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientEmployeeSickTimeAccrualDto, clientEmployeeSickTimeAccrual);
			if (clientEmployeeSickTimeAccrual.getClientEmployeeSickTimeAccrualId() == null || clientEmployeeSickTimeAccrual.getClientEmployeeSickTimeAccrualId() < 1) {
				clientEmployeeSickTimeAccrual.setClientEmployeeSickTimeAccrualId(null);
				clientEmployeeSickTimeAccrual.setUpdateCount(0);
			} else {
				clientEmployeeSickTimeAccrual.setUpdateCount(clientEmployeeSickTimeAccrualDto.getUpdateCount() + 1);
			}
			clientEmployeeSickTimeAccrual.setUpdateDatetime(new Date());
			clientEmployeeSickTimeAccrual = this.clientEmployeeSickTimeAccrualDao.saveOrUpdateClientEmployeeSickTimeAccrual(clientEmployeeSickTimeAccrual);
			BeanUtils.copyProperties(clientEmployeeSickTimeAccrual, clientEmployeeSickTimeAccrualDto);
			return clientEmployeeSickTimeAccrualDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientEmployeeSickTimeAccrualDao(ClientEmployeeSickTimeAccrualDao clientEmployeeSickTimeAccrualDao) {
		this.clientEmployeeSickTimeAccrualDao = clientEmployeeSickTimeAccrualDao;
	}

}
