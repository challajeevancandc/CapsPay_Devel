package com.capspay.service.client.impl;

import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.client.ClientOtherPayCostCodeDao;
import com.capspay.dto.client.ClientOtherPayCostCodeDto;
import com.capspay.model.client.ClientOtherPayCostCode;
import com.capspay.service.client.ClientOtherPayCostCodeService;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.utils.ApplicationConstants;

/**
 * @author apuppala
 * 
 */
@Service("clientOtherPayCostCodeService")
@Transactional
public class ClientOtherPayCostCodeServiceImpl extends ConcurrencyControllServiceUtility implements ClientOtherPayCostCodeService {

	private static final Logger logger = LoggerFactory.getLogger(ClientOtherPayCostCodeServiceImpl.class);

	SimpleDateFormat simpleDateFormat = new SimpleDateFormat("yyyy-M-dd");

	@Autowired
	ClientOtherPayCostCodeDao clientOtherPayCostCodeDao;

	@Override
	public List<ClientOtherPayCostCodeDto> getClientOtherPayCostCodeList(Integer clientId, Integer contractId) throws Exception {
		logger.info("ClientOtherPayCostCodeServiceImpl -> getClientOtherPayCostCodeList");
		List<ClientOtherPayCostCodeDto> clientOtherPayCostCodeDto = new ArrayList<ClientOtherPayCostCodeDto>();
		try {
			clientOtherPayCostCodeDto = clientOtherPayCostCodeDao.getClientOtherPayCostCodeList(clientId, contractId);
			return clientOtherPayCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public ClientOtherPayCostCodeDto saveOrUpdateClientExpenseCostCode(ClientOtherPayCostCodeDto clientOtherPayCostCodeDto) throws Exception {
		logger.info("ClientOtherPayCostCodeServiceImpl -> saveOrUpdateClientExpenseCostCode");

		try {
			Date effectiveDate = simpleDateFormat.parse("2008-01-01");
			ClientOtherPayCostCode clientOtherPayCostCode = new ClientOtherPayCostCode();
			if (clientOtherPayCostCodeDto.getClientOtherPayCostCodeId() != null && clientOtherPayCostCodeDto.getClientOtherPayCostCodeId() > 0) {
				clientOtherPayCostCode = getEntityById(ClientOtherPayCostCode.class, clientOtherPayCostCodeDto.getClientOtherPayCostCodeId());
				checkConcurrencyControl(clientOtherPayCostCode.getUpdateCount(), clientOtherPayCostCodeDto.getUpdateCount());
			}
			BeanUtils.copyProperties(clientOtherPayCostCodeDto, clientOtherPayCostCode);
			if (clientOtherPayCostCode.getClientOtherPayCostCodeId() == null || clientOtherPayCostCode.getClientOtherPayCostCodeId() <= 0) {
				clientOtherPayCostCode.setClientOtherPayCostCodeId(null);
				clientOtherPayCostCode.setUpdateCount(0);
			} else {
				clientOtherPayCostCode.setUpdateCount(clientOtherPayCostCodeDto.getUpdateCount() + 1);
			}
			/*if (clientOtherPayCostCode.getContractType() == null) {
				clientOtherPayCostCode.setContractType(ApplicationConstants.EMPTY_STRING);
			}

			if (clientOtherPayCostCode.getHireLocationId() == null || clientOtherPayCostCode.getHireLocationId().toString() == ApplicationConstants.EMPTY_STRING || clientOtherPayCostCode.getHireLocationId() <= 0) {
				clientOtherPayCostCode.setHireLocationId(null);
			}*/

			if (clientOtherPayCostCode.getContractUnionScheduleId() == null || clientOtherPayCostCode.getContractUnionScheduleId().toString().equals(ApplicationConstants.EMPTY_STRING) || clientOtherPayCostCode.getContractUnionScheduleId() <= 0) {
				clientOtherPayCostCode.setContractUnionScheduleId(null);
			}

			if (clientOtherPayCostCode.getContractUnionScheduleOccupationId() == null || clientOtherPayCostCode.getContractUnionScheduleOccupationId().toString().equals(ApplicationConstants.EMPTY_STRING) || clientOtherPayCostCode.getContractUnionScheduleOccupationId() <= 0) {
				clientOtherPayCostCode.setContractUnionScheduleOccupationId(null);
			}
			
			if (clientOtherPayCostCode.getBudgetTypeId() == null || clientOtherPayCostCode.getBudgetTypeId() == 0) {
				clientOtherPayCostCode.setBudgetTypeId(null);
			}
			
			if (clientOtherPayCostCode.getHireLocationId() == null || clientOtherPayCostCode.getHireLocationId() == 0) {
				clientOtherPayCostCode.setHireLocationId(null);
			}
			clientOtherPayCostCode.setUpdateDatetime(new Date());
			clientOtherPayCostCode.setEffectiveDate(effectiveDate);
			clientOtherPayCostCode = clientOtherPayCostCodeDao.saveOrUpdateClientExpenseCostCode(clientOtherPayCostCode);
			BeanUtils.copyProperties(clientOtherPayCostCode, clientOtherPayCostCodeDto);
			/*if (clientOtherPayCostCodeDto.getDeleted() != 1) {
				clientOtherPayCostCodeDto = clientOtherPayCostCodeDao.getClientOtherPayCostCodeListById(clientOtherPayCostCodeDto.getClientOtherPayCostCodeId());
			}*/
			return clientOtherPayCostCodeDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setClientOtherPayCostCodeDao(ClientOtherPayCostCodeDao clientOtherPayCostCodeDao) {
		this.clientOtherPayCostCodeDao = clientOtherPayCostCodeDao;
	}

}
