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

import com.capspay.dao.client.ClientExpenseCostCodeDao;
import com.capspay.dto.client.ClientExpenseCostCodeBudgetDto;
import com.capspay.dto.client.ClientExpenseCostCodeDto;
import com.capspay.model.client.ClientExpenseCostCode;
import com.capspay.service.client.ClientExpenseCostCodeService;

/**
 * @author apuppala
 *
 */
@Service("clientExpenseCostCodeService")
@Transactional
public class ClientExpenseCostCodeServiceImpl implements ClientExpenseCostCodeService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeServiceImpl.class);
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	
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
		
		try {
			Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			
			ClientExpenseCostCode clientExpenseCostCode = new ClientExpenseCostCode();
			BeanUtils.copyProperties(clientExpenseCostCodeDto, clientExpenseCostCode);
			if(clientExpenseCostCode.getClientExpenseCostCodeId() <=0) {
				clientExpenseCostCode.setClientExpenseCostCodeId(null);
				clientExpenseCostCode.setUpdateCount(0);
			}else{
				clientExpenseCostCode.setUpdateCount(clientExpenseCostCodeDto.getUpdateCount()+1);
			}
			clientExpenseCostCode.setUpdateDatetime(new Date());
			if(clientExpenseCostCode.getContractType() == null){
				clientExpenseCostCode.setContractType("");
			}
			clientExpenseCostCode.setEffectiveDate(effectiveDate);
			clientExpenseCostCode = clientExpenseCostCodeDao.saveOrUpdateClientExpenseCostCode(clientExpenseCostCode);
			BeanUtils.copyProperties(clientExpenseCostCode, clientExpenseCostCodeDto);
			if(clientExpenseCostCodeDto.getDeleted()!= 1){
				clientExpenseCostCodeDto = clientExpenseCostCodeDao.getClientExpenseCostCodeListById(clientExpenseCostCodeDto.getClientExpenseCostCodeId());
			}
		} catch (Exception e) {
			e.printStackTrace();
		}
		return clientExpenseCostCodeDto;
	}

	@Override
	public List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList() {
		List<ClientExpenseCostCodeBudgetDto> ClientExpenseCostCodeBudgetDtoList = new ArrayList<ClientExpenseCostCodeBudgetDto>();
		try {
			ClientExpenseCostCodeBudgetDtoList = clientExpenseCostCodeDao.getClientExpenseCostCodeBudgeList();
		} catch (Exception e) {
			e.printStackTrace();
		}
		return ClientExpenseCostCodeBudgetDtoList;
	}
	
	public void setClientExpenseCostCodeDao(ClientExpenseCostCodeDao clientExpenseCostCodeDao) {
		this.clientExpenseCostCodeDao = clientExpenseCostCodeDao;
	}

}
