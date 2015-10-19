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
import com.capspay.service.common.ConcurrencyControllServiceUtility;

@Service(value = "clientFeesService")
@Transactional
public class ClientFeesServiceImpl extends ConcurrencyControllServiceUtility implements ClientFeesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesServiceImpl.class);
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	
	@Autowired
	ClientFeesDao clientFeesDao;
	
	/**
	 * gets all Client Fees list of client section(admin)
	 */
	@Override
	public List<ClientFeesDto> getClientFeesList(final Long clientId) throws Exception {
		logger.info("ClientFeesServiceImpl -> getClientFeesList");
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		try {
			clientFeesDtoList = clientFeesDao.getClientFeesList(clientId);
			return clientFeesDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	
	/**
	 * For adding/Updating/Deleting Client Fees
	 * 
	 */
	@Override
	public ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) throws Exception {
		logger.info("ClientFeesServiceImpl -> saveOrUpdateClientFees");
		try {
			Date notBeforePayDate = simpleDateFormat.parse("1900-01-01");
			ClientFees clientFees = new ClientFees();
			if (clientFeesDto.getClientFeeId() != null && clientFeesDto.getClientFeeId() > 0) {
				clientFees = getEntityById(ClientFees.class,clientFeesDto.getClientFeeId());
				checkConcurrencyControl(clientFees.getUpdateCount(),clientFeesDto.getUpdateCount());
			}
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
			return clientFeesDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

}
