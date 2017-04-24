package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientProdJobNumberDao;
import com.capspay.dto.client.ClientProdJobNumberDto;
import com.capspay.model.client.ClientProdJobNumber;
import com.capspay.service.client.ClientProdJobNumberService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

/**
 * This service class performs CRUD operation for the
 * cl_client_prod_job_num(client clientProdJobNum) table
 * 
 * @author pdevi
 * 
 */
@Service(value = "clientProdJobNumberService")
@Transactional
public class ClientProdJobNumberServiceImpl extends ConcurrencyControllServiceUtility implements ClientProdJobNumberService {

	private static final Logger logger = LoggerFactory.getLogger(ClientProdJobNumberServiceImpl.class);

	@Autowired
	ClientProdJobNumberDao clientProdJobNumberDao;

	@Override
	public List<ClientProdJobNumberDto> getClientProdJobNumberList(final Integer clientId) throws Exception {
		logger.info("ClientProdJobNumberServiceImpl -> getClientProdJobNumberList");
		try {
			return clientProdJobNumberDao.getClientProdJobNumberList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ClientProdJobNumberDto saveOrUpdateClientProdJobNumber(ClientProdJobNumberDto clientProdJobNumberDto) throws Exception {

		logger.info("ClientProdJobNumberServiceImpl -> saveOrUpdateClientProdJobNumber");
		try {
			ClientProdJobNumber clientProdJobNumber = new ClientProdJobNumber();
			//Concurrency Control
			if (clientProdJobNumberDto.getClientProductionJobNumberId() != null && clientProdJobNumberDto.getClientProductionJobNumberId() > 0) {
				clientProdJobNumber = getEntityById(ClientProdJobNumber.class, clientProdJobNumberDto.getClientProductionJobNumberId());
				checkConcurrencyControl(clientProdJobNumber.getUpdateCount(), clientProdJobNumberDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientProdJobNumberDto, clientProdJobNumber);
			//Save/Update
			if (clientProdJobNumber.getClientProductionJobNumberId() == null || clientProdJobNumber.getClientProductionJobNumberId() < 1) {
				clientProdJobNumber.setClientProductionJobNumberId(null);
				clientProdJobNumber.setUpdateCount(0);
				clientProdJobNumber.setCreateDatetime(new Date());
			} else {
				clientProdJobNumber.setUpdateCount(clientProdJobNumberDto.getUpdateCount() + 1);
			}
			clientProdJobNumber.setUpdateDatetime(new Date());
			clientProdJobNumber = this.clientProdJobNumberDao.saveOrUpdateClientProdJobNumber(clientProdJobNumber);
			BeanUtils.copyProperties(clientProdJobNumber, clientProdJobNumberDto);
			return clientProdJobNumberDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientProdJobNumberDto> getClientProdJobNumberComboList(Integer clientId) throws Exception {
		logger.info("ClientProdJobNumberServiceImpl -> getClientProdJobNumberComboList");
		List<ClientProdJobNumberDto> clientProdJobNumberList = new ArrayList<ClientProdJobNumberDto>();
		try {
			clientProdJobNumberList = clientProdJobNumberDao.getClientProdJobNumberComboList(clientId);
			return clientProdJobNumberList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ClientProdJobNumberDto> getClientProdJobNumberComboListForTimecard(Integer clientId, Integer projectId, Integer batchId) throws Exception {
		logger.info("ClientProdJobNumberServiceImpl -> getClientProdJobNumberComboListForTimecard");
		List<ClientProdJobNumberDto> clientProdJobNumberList = new ArrayList<ClientProdJobNumberDto>();
		try {
			clientProdJobNumberList = clientProdJobNumberDao.getClientProdJobNumberComboListForTimecard(clientId, projectId, batchId);
			return clientProdJobNumberList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public List<ClientProdJobNumberDto> getClientProdJobNumberSearchList(Integer clientId, String productionJobNumber, String productionJobNumberDescription) throws Exception {
		logger.info("ClientProdJobNumberServiceImpl -> getClientProdJobNumberSearchList");
		List<ClientProdJobNumberDto> clientProdJobNumberList = new ArrayList<ClientProdJobNumberDto>();
		try {
			if (productionJobNumber == null) {
				productionJobNumber = "%";
			} else {
				productionJobNumber = "%" + productionJobNumber + "%";
			}
			if (productionJobNumberDescription == null) {
				productionJobNumberDescription = "%";
			} else {
				productionJobNumberDescription = productionJobNumberDescription + "%";
			}
			clientProdJobNumberList = clientProdJobNumberDao.getClientProdJobNumberSearchList(clientId, productionJobNumber, productionJobNumberDescription);
			return clientProdJobNumberList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setClientProdJobNumberDao(ClientProdJobNumberDao clientProdJobNumberDao) {
		this.clientProdJobNumberDao = clientProdJobNumberDao;
	}

}
