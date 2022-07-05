package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.springframework.transaction.annotation.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientGrossCostCodeDao;
import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.model.client.ClientGrossCostCode;
import com.capspay.service.client.ClientGrossCostCodeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service("clientGrossCostCodeService")
@Transactional
public class ClientGrossCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements ClientGrossCostCodeService {

	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeServiceImpl.class);

	@Autowired
	ClientGrossCostCodeDao clientGrossCostCodeDao;

	@Override
	public List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Integer clientId) throws Exception {
		logger.info("ClientGrossCostCodeServiceImpl -> getClientGrossCostCodeList");
		List<ClientGrossCostCodeDto> clientGrossCostCodeDtoList = new ArrayList<ClientGrossCostCodeDto>();
		try {
			clientGrossCostCodeDtoList = clientGrossCostCodeDao.getClientGrossCostCodeList(clientId);
			return clientGrossCostCodeDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(ClientGrossCostCodeDto clientGrossCostCodeDto) throws Exception {
		logger.info("ClientGrossCostCodeServiceImpl -> saveOrUpdateClientGrossCostCode");
		try {
			ClientGrossCostCode clientGrossCostCode = new ClientGrossCostCode();
			
			//Concurrency
			if (clientGrossCostCodeDto.getClientGrossCostCodeId() != null && clientGrossCostCodeDto.getClientGrossCostCodeId() > 0) {
				clientGrossCostCode = getEntityById(ClientGrossCostCode.class, clientGrossCostCodeDto.getClientGrossCostCodeId());
				checkConcurrencyControl(clientGrossCostCode.getUpdateCount(), clientGrossCostCodeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientGrossCostCodeDto, clientGrossCostCode);
			//Save/Update
			if (clientGrossCostCode.getClientGrossCostCodeId() == null || clientGrossCostCode.getClientGrossCostCodeId() <= 0) {
				clientGrossCostCode.setClientGrossCostCodeId(null);
				clientGrossCostCode.setUpdateCount(0);
			} else {
				clientGrossCostCode.setUpdateCount(clientGrossCostCodeDto.getUpdateCount() + 1);
			}
			if (clientGrossCostCode.getClientId() == null || clientGrossCostCode.getClientId() == 0) {
				clientGrossCostCode.setClientId(null);
			}
			if (clientGrossCostCode.getContractId() == null || clientGrossCostCode.getContractId() == 0) {
				clientGrossCostCode.setContractId(null);
			}
			if (clientGrossCostCode.getContractUnionScheduleId() == null || clientGrossCostCode.getContractUnionScheduleId() == 0) {
				clientGrossCostCode.setContractUnionScheduleId(null);
			}
			if (clientGrossCostCode.getContractUnionScheduleOccupationId() == null || clientGrossCostCode.getContractUnionScheduleOccupationId() == 0) {
				clientGrossCostCode.setContractUnionScheduleOccupationId(null);
			}
			if (clientGrossCostCode.getContractUnionId() == null || clientGrossCostCode.getContractUnionId() == 0) {
				clientGrossCostCode.setContractUnionId(null);
			}
			
			clientGrossCostCode.setUpdateDatetime(new Date());
			clientGrossCostCode = clientGrossCostCodeDao.saveOrUpdateClientGrossCostCode(clientGrossCostCode);
			BeanUtils.copyProperties(clientGrossCostCode, clientGrossCostCodeDto);
			return clientGrossCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientGrossCostCodeDao(ClientGrossCostCodeDao clientGrossCostCodeDao) {
		this.clientGrossCostCodeDao = clientGrossCostCodeDao;
	}

}
