package com.capspay.service.client.impl;

import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientGrossCostCodeDao;
import com.capspay.dto.client.ClientGrossCostCodeDto;
import com.capspay.model.client.ClientGrossCostCode;
import com.capspay.service.client.ClientGrossCostCodeService;


@Service("clientGrossCostCodeService")
@Transactional
public class ClientGrossCostCodeServiceImpl implements ClientGrossCostCodeService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientGrossCostCodeServiceImpl.class);
	
	@Autowired
	ClientGrossCostCodeDao clientGrossCostCodeDao;
	
	/**
	 * get all Client Gross CostCode list of client section(admin)
	 * 
	 * @return ClientGrossCostCodeDto
	 */
	@Override
	public List<ClientGrossCostCodeDto> getClientGrossCostCodeList(Long clientId) {
		logger.info("ClientGrossCostCodeServiceImpl -> getClientGrossCostCodeList");
		List<ClientGrossCostCodeDto> clientGrossCostCodeDtoList = new ArrayList<ClientGrossCostCodeDto>();
		try {
			clientGrossCostCodeDtoList = clientGrossCostCodeDao.getClientGrossCostCodeList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientGrossCostCodeDtoList;
	}

	/**
	 * For adding/Updating/Deleting Client Gross CostCode
	 * 
	 */
	@Override
	public ClientGrossCostCodeDto saveOrUpdateClientGrossCostCode(ClientGrossCostCodeDto clientGrossCostCodeDto) {
		logger.info("ClientGrossCostCodeServiceImpl -> saveOrUpdateClientGrossCostCode");
		ClientGrossCostCode clientGrossCostCode = new ClientGrossCostCode();
		BeanUtils.copyProperties(clientGrossCostCodeDto, clientGrossCostCode);
		if(clientGrossCostCode.getClientGrossCostCodeId() <= 0){
			clientGrossCostCode.setClientGrossCostCodeId(null);
			clientGrossCostCode.setUpdateCount(0);
		}else{
			clientGrossCostCode.setUpdateCount(clientGrossCostCodeDto.getUpdateCount()+1);
		}
		clientGrossCostCode.setUpdateDatetime(new Date());
		clientGrossCostCode = clientGrossCostCodeDao.saveOrUpdateClientGrossCostCode(clientGrossCostCode);
		BeanUtils.copyProperties(clientGrossCostCode, clientGrossCostCodeDto);
		if(clientGrossCostCodeDto.getDeleted() != 1){
			clientGrossCostCodeDto = clientGrossCostCodeDao.getClientGrossCostCodeListById(clientGrossCostCode.getClientGrossCostCodeId());
		}
		return clientGrossCostCodeDto;
	}

	public void setClientGrossCostCodeDao(ClientGrossCostCodeDao clientGrossCostCodeDao) {
		this.clientGrossCostCodeDao = clientGrossCostCodeDao;
	}
	

}
