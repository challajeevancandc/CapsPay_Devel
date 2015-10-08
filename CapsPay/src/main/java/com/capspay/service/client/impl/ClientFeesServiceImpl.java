package com.capspay.service.client.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import javax.transaction.Transactional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.capspay.dao.client.ClientFeesDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.model.client.ClientFees;
import com.capspay.service.client.ClientFeesService;

@Service(value = "clientFeesService")
@Transactional
public class ClientFeesServiceImpl implements ClientFeesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesServiceImpl.class);
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	
	@Autowired
	ClientFeesDao clientFeesDao;
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */
	@Override
	public List<ClientFeesDto> getClientFeesList(final Long clientId) {
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		logger.info("ClientFeesServiceImpl -> getClientFeesList");
		try {
			clientFeesDtoList = clientFeesDao.getClientFeesList(clientId);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFeesDtoList;
	}
	
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@Override
	public ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) {
		logger.info("ClientFeesServiceImpl -> saveOrUpdateClientFees");
		ClientFees clientFees = new ClientFees();
		
		try {
			Date notBeforePayDate = simpleDateFormat.parse("1900-01-01");
			BeanUtils.copyProperties(clientFeesDto, clientFees);
			if(clientFees.getClientFeeId() <= 0){
				clientFees.setClientFeeId(null);
				clientFees.setUpdateCount(0);
				clientFees.setCreateDatetime(new Date());
			}else{
				clientFees.setUpdateCount(clientFeesDto.getUpdateCount()+1);
			}
			if(clientFees.getNotBeforePayDate() == null || clientFees.getNotBeforePayDate().toString().equals("")){
				clientFees.setNotBeforePayDate(notBeforePayDate);
			}
			clientFees.setUpdateDatetime(new Date());
			clientFees = clientFeesDao.saveOrUpdateClientFees(clientFees);
			BeanUtils.copyProperties(clientFees, clientFeesDto);
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientFeesDto;
	}

}
