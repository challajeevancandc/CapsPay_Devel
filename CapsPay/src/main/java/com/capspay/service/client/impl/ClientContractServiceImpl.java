package com.capspay.service.client.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.BeansException;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientContractDao;
import com.capspay.dto.client.ClientContractDto;
import com.capspay.model.client.ClientContract;
import com.capspay.service.client.ClientContractService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

/**
 * This service class performs CRUD operation for the
 * cl_client_contract(ClientContract) table
 * 
 * @author apuppala
 * 
 */
@Service(value = "clientContractService")
@Transactional
public class ClientContractServiceImpl extends ConcurrencyControllServiceUtility implements ClientContractService {

	private static final Logger logger = LoggerFactory.getLogger(ClientContractServiceImpl.class);

	@Autowired
	ClientContractDao clientContractDao;

	@Override
	public List<ClientContractDto> getClientContractsList(final Integer clientId) throws Exception {
		logger.info("ClientContractServiceImpl -> gtClientContractsList");
		try {
			return this.clientContractDao.getClientContractsList(clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientContractDto saveOrUpdateClientContracts(ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractServiceImpl -> saveOrUpdateClientContracts");
		Integer duplicates = 0;
		try {
			ClientContract clientContract = new ClientContract();
			if (clientContractDto.getCopyToClientId() != null && clientContractDto.getCopyToClientId() > 0) {
				
				//Delete Target Client Contracts if they are already existing
				if (clientContractDto.isCopyTargetOverwrite()) {
					this.clientContractDao.deleteTargetClientContracts(clientContractDto.getCopyToClientId());
					clientContractDto.setCopyTargetHasContracts(false);
				} else {
					clientContractDto.setCopyTargetHasContracts(true);
				}
				// Copy Contracts to Client
				if (!clientContractDto.isCopyTargetHasContracts()) {
					clientContract.setClientId(clientContractDto.getClientId());
					clientContract.setDeleted(0);
					clientContract.setUpdateCount(0);
					clientContract.setUpdateDatetime(new Date());
					clientContract.setUpdateUser(clientContractDto.getUpdateUser());
					this.clientContractDao.saveOrUpdateClientContracts(clientContract);
					BeanUtils.copyProperties(clientContract, clientContractDto);
				}
				return clientContractDto;
			} else {
				//Concurrency Control
				if (clientContractDto.getClientContractId() != null && clientContractDto.getClientContractId() > 0) {
					clientContract = getEntityById(ClientContract.class, clientContractDto.getClientContractId());
					checkConcurrencyControl(clientContract.getUpdateCount(), clientContractDto.getUpdateCount());
				}
				BeanUtils.copyProperties(clientContractDto, clientContract);
				
				//Save/Update client Contract
				if (clientContract.getClientContractId() == null || clientContract.getClientContractId() < 1) {
					clientContract.setClientContractId(null);
					clientContract.setUpdateCount(0);
				} else {
					clientContract.setUpdateCount(clientContractDto.getUpdateCount() + 1);
				}
				clientContract.setUpdateDatetime(new Date());
				// checking duplicates
				if (clientContract.getDeleted() != 1 && clientContract.getUpdateCount() == 0) {
					duplicates = this.clientContractDao.checkDuplicate(clientContractDto.getClientId(), clientContractDto.getContractId());
				}
				if (duplicates > 0) {
					clientContractDto.setMessage("The contract has already been added.");
					clientContractDto.setUpdateCount(-1);
				} else {
					clientContract = this.clientContractDao.saveOrUpdateClientContracts(clientContract);
					BeanUtils.copyProperties(clientContract, clientContractDto);
				}
				return clientContractDto;
			}
		} catch (BeansException e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientContractDto checkTargetClientContracts(ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractServiceImpl -> checkTargetClientContracts");
		try {
			if (clientContractDto.getCopyToClientId() != null && clientContractDto.getCopyToClientId() > 0) {
				Integer inUse = this.clientContractDao.checkTargetClientContracts(clientContractDto);
				if (inUse != null && inUse > 0) {
					clientContractDto.setMessage("The target client already has contracts. If you click OK, they will be deleted and these will be copied.");
					clientContractDto.setCopyTargetHasContracts(true);
				} else {
					clientContractDto.setCopyTargetHasContracts(false);
					saveOrUpdateClientContracts(clientContractDto);
				}
			} else {
				saveOrUpdateClientContracts(clientContractDto);
			}
			return clientContractDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientContractDto copyClientContracts(ClientContractDto clientContractDto) throws Exception {
		logger.info("ClientContractServiceImpl -> copyClientContracts");
		try {
			if (clientContractDto.getCopyToClientId() != null && clientContractDto.getCopyToClientId() > 0 && !clientContractDto.isCopyTargetOverwrite()) {
				Integer inUse = this.clientContractDao.checkTargetClientContracts(clientContractDto);
				if (inUse != null && inUse > 0) {
					clientContractDto.setMessage("The target client already has contracts. If you click OK, they will be deleted and these will be copied.");
					clientContractDto.setCopyTargetHasContracts(true);
				} else {
					this.clientContractDao.copyClientContracts(clientContractDto);
					clientContractDto.setCopyTargetHasContracts(false);
				}
			} else {
				if (clientContractDto.isCopyTargetOverwrite()) {
					this.clientContractDao.deleteTargetClientContracts(clientContractDto.getCopyToClientId());
					this.clientContractDao.copyClientContracts(clientContractDto);
					clientContractDto.setCopyTargetHasContracts(false);
				}
			}
			return clientContractDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteclientContracts(List<ClientContractDto> clientContractDto) {
		logger.info("ClientContractServiceImpl -> deleteclientContracts");
		try {
		this.clientContractDao.deleteclientContracts(clientContractDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	public List<String> getContractWorkLocatList(Integer clientParentId, Integer clientId,Integer projectId,String searchString) {
		logger.info("ClientContractServiceImpl -> getContractWorkLocatList clientParentId: " + clientParentId + " clientId: " + clientId);
		return clientContractDao.getContractWorkLocatList(clientParentId, clientId,projectId,searchString);
	}

	public void setClientContractDao(ClientContractDao clientContractDao) {
		this.clientContractDao = clientContractDao;
	}

}
