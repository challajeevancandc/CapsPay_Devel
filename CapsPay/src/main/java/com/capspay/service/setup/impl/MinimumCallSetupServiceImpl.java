package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;
import org.springframework.transaction.annotation.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.setup.MinimumCallSetupDao;
import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.model.setup.MinimumCallSetup;
import com.capspay.service.common.ConcurrencyControllServiceUtility;
import com.capspay.service.setup.MinimumCallSetupService;
import com.capspay.utils.ApplicationConstants;

@Service(value = "minimumCallSetupService")
@Transactional
public class MinimumCallSetupServiceImpl extends ConcurrencyControllServiceUtility implements MinimumCallSetupService {

	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupServiceImpl.class);

	@Autowired
	MinimumCallSetupDao minimumCallSetupDao;

	@Override
	public List<MinimumCallSetupDto> getMinimumCallSetupList(Integer contractId) throws Exception {
		logger.info("MinimumCallSetupServiceImpl -> getMinimumCallSetupList");
		try {
			List<MinimumCallSetupDto> minimumCallSetupList = minimumCallSetupDao.getMinimumCallSetupList(contractId);
			return minimumCallSetupList;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}

	@Override
	public MinimumCallSetupDto saveOrUpdateMinimumCallSetup(MinimumCallSetupDto minimumCallSetupDto) throws Exception {
		logger.info("MinimumCallSetupServiceImpl -> saveOrUpdateMinCallSetup");
		try {
			MinimumCallSetup minimumCallSetup = new MinimumCallSetup();
			//Concurrency Control
			if (minimumCallSetupDto.getMinimumCallSetupId() != null && minimumCallSetupDto.getMinimumCallSetupId() > 0) {
				minimumCallSetup = getEntityById(MinimumCallSetup.class, minimumCallSetupDto.getMinimumCallSetupId());
				checkConcurrencyControl(minimumCallSetup.getUpdateCount(), minimumCallSetupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(minimumCallSetupDto, minimumCallSetup);
			
			//Save/Update/Delete MinimumCallSetup
			if (minimumCallSetup.getMinimumCallSetupId() == null || minimumCallSetup.getMinimumCallSetupId() <= 0) {
				minimumCallSetup.setMinimumCallSetupId(null);
				minimumCallSetup.setUpdateCount(0);
			} else {
				minimumCallSetup.setUpdateCount(minimumCallSetupDto.getUpdateCount() + 1);
			}
			minimumCallSetup.setUpdateDatetime(new Date());
			if (minimumCallSetup.getContractUnionScheduleId() == null || minimumCallSetup.getContractUnionScheduleId() == 0) {
				minimumCallSetup.setContractUnionScheduleId(null);
			}
			if (minimumCallSetup.getContractUnionScheduleOccupationId() == null || minimumCallSetup.getContractUnionScheduleOccupationId() == 0) {
				minimumCallSetup.setContractUnionScheduleOccupationId(null);
			}
			if (minimumCallSetup.getContractUnionId() == null || minimumCallSetup.getContractUnionId() == 0) {
				minimumCallSetup.setContractUnionId(null);
			}
			if (minimumCallSetup.getBudgetTypeId() == null || minimumCallSetup.getBudgetTypeId() == 0) {
				minimumCallSetup.setBudgetTypeId(null);
			}
			if (minimumCallSetup.getContractTypeId() == null || minimumCallSetup.getContractTypeId() == 0) {
				minimumCallSetup.setContractTypeId(null);
			}
			if (minimumCallSetup.getProjectCategoryId() == null || minimumCallSetup.getProjectCategoryId() == 0) {
				minimumCallSetup.setProjectCategoryId(null);
			}
			if (minimumCallSetup.getProjectSpecialRuleId() == null || minimumCallSetup.getProjectSpecialRuleId() == 0) {
				minimumCallSetup.setProjectSpecialRuleId(null);
			}

			minimumCallSetup = this.minimumCallSetupDao.saveOrUpdateMinimumCallSetup(minimumCallSetup);

			BeanUtils.copyProperties(minimumCallSetup, minimumCallSetupDto);
			//Reading Record by Id
		/*	if (minimumCallSetupDto.getDeleted() != 1) {
				minimumCallSetupDto = minimumCallSetupDao.getMinimumCallSetupListById(minimumCallSetupDto.getMinimumCallSetupId());
			}*/
			return minimumCallSetupDto;
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
	}
	public String deleteMinCallSetup(List<MinimumCallSetupDto> minimumCallSetupDto) {
		logger.info("MinimumCallSetupServiceImpl -> deleteMinCallSetup");
		try {
		this.minimumCallSetupDao.deleteMinCallSetup(minimumCallSetupDto);
		return ApplicationConstants.RECORDS_DELETED;
		}
		catch(Exception e) {
			throw e;
		}
	}

	public void setMinimumCallSetupDao(MinimumCallSetupDao minimumCallSetupDao) {
		this.minimumCallSetupDao = minimumCallSetupDao;
	}

}
