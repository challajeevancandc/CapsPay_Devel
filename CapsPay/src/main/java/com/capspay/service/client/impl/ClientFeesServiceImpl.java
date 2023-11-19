package com.capspay.service.client.impl;

import java.text.DateFormat;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Calendar;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import com.capspay.dao.client.ClientFeesDao;
import com.capspay.dto.client.ClientFeesDto;
import com.capspay.dto.combo.RulesEffectiveDateComboDto;
import com.capspay.model.client.ClientFees;
import com.capspay.service.client.ClientFeesService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.CommonUtil;
import com.capspay.utils.DateUtil;

@Service(value = "clientFeesService")
@Transactional
public class ClientFeesServiceImpl extends ConcurrencyControllServiceUtility implements ClientFeesService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientFeesServiceImpl.class);
		
	@Autowired
	ClientFeesDao clientFeesDao;
	
	
	@Override
	public List<ClientFeesDto> getClientFeesList(final Integer clientId) throws Exception {
		logger.info("ClientFeesServiceImpl -> getClientFeesList");
		List<ClientFeesDto> clientFeesDtoList = new ArrayList<ClientFeesDto>();
		try {
			clientFeesDtoList = clientFeesDao.getClientFeesList(clientId);
			return clientFeesDtoList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	
	
	@Override
	public ClientFeesDto saveOrUpdateClientFees(ClientFeesDto clientFeesDto) throws Exception {
		logger.info("ClientFeesServiceImpl -> saveOrUpdateClientFees");
		try {
			ClientFees clientFees = new ClientFees();
			//Concurrency Check
			if (clientFeesDto.getClientFeeId() != null && clientFeesDto.getClientFeeId() > 0) {
				clientFees = getEntityById(ClientFees.class, clientFeesDto.getClientFeeId());
				checkConcurrencyControl(clientFees.getUpdateCount(), clientFeesDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientFeesDto, clientFees);
			if (clientFees.getClientFeeId() == null || clientFees.getClientFeeId() <= 0) {
				clientFees.setClientFeeId(null);
				clientFees.setUpdateCount(0);
				clientFees.setCreateDatetime(new Date());
			} else {
				clientFees.setUpdateCount(clientFeesDto.getUpdateCount() + 1);
			}
		if(clientFees.getIsTechFee()==0) {
			clientFees.setTechFeeRate(null);
		}
			//Save/Update
			if (clientFees.getNotBeforePayDate() == null || clientFees.getNotBeforePayDate().toString().equals(ApplicationConstants.EMPTY_STRING)) {
				clientFees.setNotBeforePayDate("1900-01-01");
			}
			
			if(CommonUtil.nullCheck(clientFees.getExpiryDate()).isEmpty()) {
				clientFees.setExpiryDate(null);
			}
			ClientFeesDto clientFeeDto = clientFeesDao.getclientExistingEffectiveDate(clientFees.getFeeTypeId(), clientFees.getEffectiveDate());
			if(clientFeeDto!=null && (!CommonUtil.nullCheck(clientFeeDto.getEffectiveDate()).isEmpty())&& (CommonUtil.nullCheck(clientFeeDto.getExpiryDate()).isEmpty())) {
				Date date1=new SimpleDateFormat("yyyy-MM-dd").parse(clientFees.getEffectiveDate());
				Calendar calendar = Calendar.getInstance();
				calendar.setTime(date1);
				calendar.add(Calendar.DATE, -1);
				Date expDate = calendar.getTime();
				SimpleDateFormat formatter = new SimpleDateFormat("yyyy-MM-dd");
				String expiryDate = formatter.format(expDate);
				clientFeesDao.updateExistingExpDate(clientFees.getFeeTypeId(), clientFeeDto.getEffectiveDate(), expiryDate);
			}			
			clientFees.setUpdateDatetime(new Date());
			
			clientFees = clientFeesDao.saveOrUpdateClientFees(clientFees);
			BeanUtils.copyProperties(clientFees, clientFeesDto);
			return clientFeesDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientFeesDao(ClientFeesDao clientFeesDao) {
		this.clientFeesDao = clientFeesDao;
	}
	
	@Override
	public ClientFeesDto getclientDetails(final Integer feeTypeId, String effectiveDate, Integer clientId) throws Exception {
		logger.info("ClientFeesServiceImpl -> getclientDetails");
		try {
			Date dbEffectiveDate = null;
			if (!StringUtils.isEmpty(effectiveDate)) {
				dbEffectiveDate = DateUtil.parseDate(effectiveDate);
			} else {
				dbEffectiveDate = new Date();
			}
			return clientFeesDao.getclientDetails(feeTypeId, dbEffectiveDate, clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	} 
	
	@Override
	public List<RulesEffectiveDateComboDto> getClientFeeEffectiveDateList(final Integer feeTypeId, Integer clientId) throws Exception {
		try {
			logger.info("ClientFeesServiceImpl -> getClientFeeEffectiveDateList");
			return clientFeesDao.getClientEffectiveDateList(feeTypeId,clientId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}	

}
