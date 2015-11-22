package com.capspay.service.setup.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.setup.ClientBillingPoolDao;
import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.model.setup.ClientBillingPool;
import com.capspay.service.setup.ClientBillingPoolService;

@Service(value = "clientBillingPoolService")
@Transactional
public class ClientBillingPoolServiceImpl implements ClientBillingPoolService {
	private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolServiceImpl.class);

	@Autowired
	ClientBillingPoolDao clientBillingPoolDao;

	/**
	 * get all Client Billing Pool values from database and assign it to list of
	 * Client Billing Pool dtos.
	 */

	@Override
	public List<ClientBillingPoolDto> getClientBillingPoolList(Long eorId) {
		logger.info("ClientBillingPoolServiceImpl -> getClientBillingPoolList");
		List<ClientBillingPoolDto> clientBillingPoolList = clientBillingPoolDao.getClientBillingPoolList(eorId);
		return clientBillingPoolList;

	}

	/**
	 * adding Client Billing Pool values to database.
	 */
	@Override
	public ClientBillingPoolDto saveOrUpdateClientBillingPool(ClientBillingPoolDto clientBillingPoolDto) {

		ClientBillingPool clientBillingPool = new ClientBillingPool();
		BeanUtils.copyProperties(clientBillingPoolDto, clientBillingPool);
		if (clientBillingPool.getClientBillingPoolId() == null|| clientBillingPool.getClientBillingPoolId() < 1) {
			clientBillingPool.setClientBillingPoolId(null);
			clientBillingPool.setUpdateCount(null);
		} else {
			clientBillingPool.setUpdateCount(clientBillingPoolDto.getUpdateCount() + 1);
		}
		clientBillingPool.setUpdateDatetime(new Date());

		clientBillingPool = this.clientBillingPoolDao.saveOrUpdateClientBillingPool(clientBillingPool);
		logger.info("ClientBillingPoolServiceImpl -> saveOrUpdateClientBillingPool");
		BeanUtils.copyProperties(clientBillingPool, clientBillingPoolDto);
		return clientBillingPoolDto;

	}

	@Override
	public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(Long eorId) throws Exception {
		logger.info("ClientBillingPoolServiceImpl -> getClientBillingPoolComboList");
		List<ClientBillingPoolComboDto> clientBillingPoolComboList = new ArrayList<ClientBillingPoolComboDto>();
		try {
			clientBillingPoolComboList = this.clientBillingPoolDao.getClientBillingPoolComboList(eorId);
		} catch (Exception e) {
			throw e;
		}
		return clientBillingPoolComboList;
	}

	public void setClientBillingPoolDao(ClientBillingPoolDao clientBillingPoolDao) {
		this.clientBillingPoolDao = clientBillingPoolDao;
	}
	
}
