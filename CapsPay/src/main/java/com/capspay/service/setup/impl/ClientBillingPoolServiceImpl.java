package com.capspay.service.setup.impl;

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

import com.capspay.dao.setup.ClientBillingPoolDao;
import com.capspay.dto.combo.ClientBillingPoolComboDto;
import com.capspay.dto.combo.ClientComboDto;
import com.capspay.dto.setup.ClientBillingPoolDto;
import com.capspay.model.setup.ClientBillingPool;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.ClientBillingPoolService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "clientBillingPoolService")
@Transactional
public class ClientBillingPoolServiceImpl extends
	ConcurrencyControllServiceUtility implements ClientBillingPoolService {
    private static final Logger logger = LoggerFactory.getLogger(ClientBillingPoolServiceImpl.class);

    @Autowired
    ClientBillingPoolDao clientBillingPoolDao;

    @Override
    public List<ClientBillingPoolDto> getClientBillingPoolList(Integer eorId) {
	logger.info("ClientBillingPoolServiceImpl -> getClientBillingPoolList");
	List<ClientBillingPoolDto> clientBillingPoolList = clientBillingPoolDao.getClientBillingPoolList(eorId);
	return clientBillingPoolList;

    }

    @Override
    public ClientBillingPoolDto saveOrUpdateClientBillingPool(ClientBillingPoolDto clientBillingPoolDto) throws Exception {
	logger.info("ClientBillingPoolServiceImpl -> saveOrUpdateClientBillingPool");
	try {
	    ClientBillingPool clientBillingPool = new ClientBillingPool();
	    // Concurrency Control
	    if (clientBillingPoolDto.getClientBillingPoolId() != null && clientBillingPoolDto.getClientBillingPoolId() > 0) {
		clientBillingPool = getEntityById(ClientBillingPool.class, clientBillingPoolDto.getClientBillingPoolId());
		checkConcurrencyControl(clientBillingPool.getUpdateCount(), clientBillingPoolDto.getUpdateCount());
	    }

	    // Save/Update/Delete
	    BeanUtils.copyProperties(clientBillingPoolDto, clientBillingPool);
	    if (clientBillingPool.getClientBillingPoolId() == null || clientBillingPool.getClientBillingPoolId() < 1) {
		clientBillingPool.setClientBillingPoolId(null);
		clientBillingPool.setUpdateCount(0);
	    } else {
		clientBillingPool.setUpdateCount(clientBillingPoolDto.getUpdateCount() + 1);
	    }
	    clientBillingPool.setUpdateDatetime(new Date());
	    clientBillingPool = this.clientBillingPoolDao.saveOrUpdateClientBillingPool(clientBillingPool);
	    BeanUtils.copyProperties(clientBillingPool, clientBillingPoolDto);

	    if (clientBillingPoolDto.getBillingPoolClientDtoList() != null && !clientBillingPoolDto.getBillingPoolClientDtoList().isEmpty()) {
		String selectedClientIds = ApplicationConstants.EMPTY_STRING;
		int clientBillingPoolId = 0;
		int updateUser = 0;
		for (int i = 0; i < clientBillingPoolDto.getBillingPoolClientDtoList().size(); i++) {
			if (selectedClientIds.length() > 0)
				selectedClientIds += ApplicationConstants.STR_COMMA_SPACE;
			selectedClientIds += clientBillingPoolDto.getBillingPoolClientDtoList().get(i).getClientId();
			clientBillingPoolId = clientBillingPoolDto.getClientBillingPoolId();
			updateUser = clientBillingPoolDto.getUpdateUser();
		}
		String clientIds = "(" + selectedClientIds + ")";
		this.clientBillingPoolDao.updatePoolBillingClient(clientIds, clientBillingPoolId, updateUser);
	    } else {
		this.clientBillingPoolDao.removeAllFromPoolBillingClient(clientBillingPoolDto.getClientBillingPoolId(), clientBillingPoolDto.getUpdateUser());
	    }
	    return clientBillingPoolDto;
	} catch (BeansException e) {
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}

    }

    @Override
    public List<ClientBillingPoolComboDto> getClientBillingPoolComboList(final Integer eorId) throws Exception {
	logger.info("ClientBillingPoolServiceImpl -> getClientBillingPoolComboList");
	List<ClientBillingPoolComboDto> clientBillingPoolComboList = new ArrayList<ClientBillingPoolComboDto>();
	try {
	    clientBillingPoolComboList = this.clientBillingPoolDao.getClientBillingPoolComboList(eorId);
	} catch (Exception e) {
	    logger.error(e.getMessage());
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
	return clientBillingPoolComboList;
    }

    @Override
    public List<ClientComboDto> getSubscribedClientList(final Integer clientBillingPoolId, final Integer eorId) throws Exception {
	logger.info("ClientBillingPoolServiceImpl -> getSubscribedClientList");
	try {
	    return clientBillingPoolDao.getSubscribedClientList(clientBillingPoolId, eorId);
	} catch (Exception e) {
	    logger.error(e.getMessage());
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }

    @Override
    public List<ClientComboDto> getUnSubscribedClientList(final Integer clientBillingPoolId, final Integer eorId) throws Exception {
	logger.info("ClientBillingPoolServiceImpl -> getUnsubscribedClientList");
	try {
	    return clientBillingPoolDao.getUnSubscribedClientList(clientBillingPoolId, eorId);
	} catch (Exception e) {
	    logger.error(e.getMessage());
	    logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
	    throw e;
	}
    }

    public void setClientBillingPoolDao(ClientBillingPoolDao clientBillingPoolDao) {
	this.clientBillingPoolDao = clientBillingPoolDao;
    }

}
