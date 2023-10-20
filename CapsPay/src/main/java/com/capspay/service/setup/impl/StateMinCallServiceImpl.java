package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.setup.StateMinCallDao;
import com.capspay.dto.setup.StateMinCallDto;
import com.capspay.model.setup.StateMinCall;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.StateMinCallService;

/**
 * 
 * @author varun.malempati
 * 
 */
@Service(value = "StateMinCallService")
@Transactional
public class StateMinCallServiceImpl extends ConcurrencyControllServiceUtility implements StateMinCallService {
	
	private static final Logger logger = LoggerFactory.getLogger(StateMinCallServiceImpl.class);

	@Autowired
	StateMinCallDao stateMinCallDao;

	@Override
	@Transactional(readOnly = true)
	public List<StateMinCallDto> getStateMinCallList(Integer unionLocalId) throws Exception {
		logger.info("StateMinCallServiceImpl -> getStateMinCallList");
		try {
			return stateMinCallDao.getStateMinCallList(unionLocalId);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	@Transactional (propagation = Propagation.REQUIRES_NEW)
	public StateMinCallDto saveOrUpdateStateMinCall(StateMinCallDto stateMinCallDto) throws Exception {
		logger.info("StateMinCallServiceImpl -> saveOrUpdateStateMinCall");
		try {
			StateMinCall stateMinCall = new StateMinCall();
			Integer isExistingcount = 0;
			
			//Checking Duplicates
			if ((stateMinCallDto.getDeleted() == 0) && (stateMinCallDto.getStateMinCallId() == null || stateMinCallDto.getStateMinCallId() == 0  )) {
				isExistingcount = stateMinCallDao.checkStateMinCallExistsOrNot(stateMinCallDto.getUnionLocalId(), stateMinCallDto.getStateCode(), stateMinCallDto.getLocationId(), stateMinCallDto.getEffectiveDate());
			}
			if (isExistingcount > 0) {
				stateMinCallDto.setUpdateCount(-1);
			}
			else {
			if (stateMinCallDto.getStateMinCallId() != null && stateMinCallDto.getStateMinCallId() > 0) {
				stateMinCall = getEntityById(StateMinCall.class, stateMinCallDto.getStateMinCallId());
				checkConcurrencyControl(stateMinCall.getUpdateCount(), stateMinCallDto.getUpdateCount());
			}
			BeanUtils.copyProperties(stateMinCallDto, stateMinCall);
			if (stateMinCall.getStateMinCallId() == null || stateMinCall.getStateMinCallId() < 1) {
				stateMinCall.setStateMinCallId(null);
				stateMinCall.setUpdateCount(0);
			} else {
				stateMinCall.setUpdateCount(stateMinCallDto.getUpdateCount() + 1);
			}
			stateMinCall.setUpdateDatetime(new Date());
			if (stateMinCall.getLocationId() == null || stateMinCall.getLocationId() == 0) {
				stateMinCall.setLocationId(null);
			}
			stateMinCall = this.stateMinCallDao.saveOrUpdateStateMinCall(stateMinCall);
			BeanUtils.copyProperties(stateMinCall, stateMinCallDto);
			}
			return stateMinCallDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	public void setStateMinCallDao(StateMinCallDao stateMinCallDao) {
		this.stateMinCallDao = stateMinCallDao;
	}

}
