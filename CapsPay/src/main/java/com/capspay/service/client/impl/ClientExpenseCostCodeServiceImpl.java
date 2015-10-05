package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientExpenseCostCodeDao;
import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.service.client.ClientExpenseCostCodeService;

/**
 * @author apuppala
 *
 */
@Service("clientExpenseCostCodeService")
@Transactional
public class ClientExpenseCostCodeServiceImpl implements ClientExpenseCostCodeService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeServiceImpl.class);
	
	@Autowired
	ClientExpenseCostCodeDao clientExpenseCostCodeDao;

	@Override
	public List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Long clientId, Long contractId) {
		logger.info("ClientExpenseCostCodeServiceImpl -> getClientExpenseCostCodeList");
		List<ClientExpenseCostCodeDto> ClientExpenseCostCodeDtoList = new ArrayList<ClientExpenseCostCodeDto>();
		try {
			ClientExpenseCostCodeDtoList = clientExpenseCostCodeDao.getClientExpenseCostCodeList(clientId, contractId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ClientExpenseCostCodeDtoList;
	}

	@Override
	public ClientExpenseCostCodeDto saveOrUpdateClientExpenseCostCodeDto(ClientExpenseCostCodeDto clientExpenseCostCodeDto) {
		logger.info("ClientExpenseCostCodeServiceImpl -> saveOrUpdateClientExpenseCostCodeDto");
		return clientExpenseCostCodeDto;
	}

	public void setClientExpenseCostCodeDao(
			ClientExpenseCostCodeDao clientExpenseCostCodeDao) {
		this.clientExpenseCostCodeDao = clientExpenseCostCodeDao;
	}

}
