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
import com.capspay.service.common.ConcurrencyControllServiceUtility;

/**
 * @author apuppala
 *
 */
@Service("clientExpenseCostCodeService")
@Transactional
public class ClientExpenseCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements ClientExpenseCostCodeService {
	
	private static final Logger logger = LoggerFactory.getLogger(ClientExpenseCostCodeServiceImpl.class);
	
	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");
	
	@Autowired
	ClientExpenseCostCodeDao clientExpenseCostCodeDao;

	@Override
	public List<ClientExpenseCostCodeDto> getClientExpenseCostCodeList(Long clientId, Long contractId) throws Exception {
		logger.info("ClientExpenseCostCodeServiceImpl -> getClientExpenseCostCodeList");
		List<ClientExpenseCostCodeDto> ClientExpenseCostCodeDtoList = new ArrayList<ClientExpenseCostCodeDto>();
		try {
			ClientExpenseCostCodeDtoList = clientExpenseCostCodeDao.getClientExpenseCostCodeList(clientId, contractId);
			return ClientExpenseCostCodeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public ClientExpenseCostCodeDto saveOrUpdateClientExpenseCostCodeDto(ClientExpenseCostCodeDto clientExpenseCostCodeDto) throws Exception {
		
		logger.info("ClientExpenseCostCodeServiceImpl -> saveOrUpdateClientExpenseCostCodeDto");
		
		try {
			Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			
			ClientExpenseCostCode clientExpenseCostCode = new ClientExpenseCostCode();
			
			if(clientExpenseCostCodeDto.getClientExpenseCostCodeId() != null && clientExpenseCostCodeDto.getClientExpenseCostCodeId() > 0) {
				clientExpenseCostCode = getEntityById(ClientExpenseCostCode.class, clientExpenseCostCodeDto.getClientExpenseCostCodeId());
				checkConcurrencyControl(clientExpenseCostCodeDto.getUpdateCount(), clientExpenseCostCode.getUpdateCount());
			}
			BeanUtils.copyProperties(clientExpenseCostCodeDto, clientExpenseCostCode);
			if(clientExpenseCostCode.getClientExpenseCostCodeId() == null || clientExpenseCostCode.getClientExpenseCostCodeId() <=0) {
				clientExpenseCostCode.setClientExpenseCostCodeId(null);
				clientExpenseCostCode.setUpdateCount(0);
			}else{
				clientExpenseCostCode.setUpdateCount(clientExpenseCostCodeDto.getUpdateCount()+1);
			}
			clientExpenseCostCode.setUpdateDatetime(new Date());
			if (clientExpenseCostCode.getContractType() == null) {
				clientExpenseCostCode.setContractType("");
			}
			if (clientExpenseCostCode.getHireLocationId() == null || clientExpenseCostCode.getHireLocationId().toString() == "" || clientExpenseCostCode.getHireLocationId() <= 0) {
				clientExpenseCostCode.setHireLocationId(null);
			}
			if (clientExpenseCostCode.getContractUnionScheduleId() == null || clientExpenseCostCode.getContractUnionScheduleId().toString() == "" || clientExpenseCostCode.getContractUnionScheduleId() <=0 ) {
				clientExpenseCostCode.setContractUnionScheduleId(null);
			}
			
			if (clientExpenseCostCode.getContractUnionScheduleOccupationId() == null || clientExpenseCostCode.getContractUnionScheduleOccupationId().toString() == "" || clientExpenseCostCode.getContractUnionScheduleOccupationId() <=0 ) {
				clientExpenseCostCode.setContractUnionScheduleOccupationId(null);
			}
			clientExpenseCostCode.setEffectiveDate(effectiveDate);
			clientExpenseCostCode = clientExpenseCostCodeDao.saveOrUpdateClientExpenseCostCode(clientExpenseCostCode);
			BeanUtils.copyProperties(clientExpenseCostCode, clientExpenseCostCodeDto);
			if(clientExpenseCostCodeDto.getDeleted()!= 1){
				clientExpenseCostCodeDto = clientExpenseCostCodeDao.getClientExpenseCostCodeListById(clientExpenseCostCodeDto.getClientExpenseCostCodeId());
			}
			return clientExpenseCostCodeDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<ClientExpenseCostCodeBudgetDto> getClientExpenseCostCodeBudgeList() throws Exception {
		logger.info("ClientExpenseCostCodeServiceImpl -> getClientExpenseCostCodeBudgeList");
		List<ClientExpenseCostCodeBudgetDto> ClientExpenseCostCodeBudgetDtoList = new ArrayList<ClientExpenseCostCodeBudgetDto>();
		try {
			ClientExpenseCostCodeBudgetDtoList = clientExpenseCostCodeDao.getClientExpenseCostCodeBudgeList();
			return ClientExpenseCostCodeBudgetDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
		
	
	public void setClientExpenseCostCodeDao(ClientExpenseCostCodeDao clientExpenseCostCodeDao) {
		this.clientExpenseCostCodeDao = clientExpenseCostCodeDao;
	}

}
