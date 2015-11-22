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

@Service(value = "minimumCallSetupService")
@Transactional
public class MinimumCallSetupServiceImpl extends ConcurrencyControllServiceUtility implements MinimumCallSetupService {

	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupServiceImpl.class);

	@Autowired
	MinimumCallSetupDao minimumCallSetupDao;

	/**
	 * get all Minimum Call Setup values from database and assign it to list of
	 * Minimum Call Setup dtos.
	 */

	@Override
	public List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId) throws Exception {
		logger.info("MinimumCallSetupServiceImpl -> getMinimumCallSetupList");
		try {
			List<MinimumCallSetupDto> minimumCallSetupList = minimumCallSetupDao.getMinimumCallSetupList(contractId);
			return minimumCallSetupList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	/**
	 * adding Minimum Call Setup values to database.
	 */
	@Override
	public MinimumCallSetupDto saveOrUpdateMinimumCallSetup(MinimumCallSetupDto minimumCallSetupDto) throws Exception {
		logger.info("minCallSetup -> saveOrUpdateMinCallSetup");
		try {
			MinimumCallSetup minimumCallSetup = new MinimumCallSetup();
			if (minimumCallSetupDto.getMinimumCallSetupId() != null && minimumCallSetupDto.getMinimumCallSetupId() > 0) {
				minimumCallSetup = getEntityById(MinimumCallSetup.class,minimumCallSetupDto.getMinimumCallSetupId());
				checkConcurrencyControl(minimumCallSetup.getUpdateCount(),minimumCallSetupDto.getUpdateCount());
			}
			BeanUtils.copyProperties(minimumCallSetupDto, minimumCallSetup);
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
			if (minimumCallSetup.getUnionContractId() == null || minimumCallSetup.getUnionContractId() == 0) {
				minimumCallSetup.setUnionContractId(null);
			}
			
			minimumCallSetup = this.minimumCallSetupDao.saveOrUpdateMinimumCallSetup(minimumCallSetup);

			BeanUtils.copyProperties(minimumCallSetup, minimumCallSetupDto);
			if (minimumCallSetupDto.getDeleted() != 1) {
				minimumCallSetupDto = minimumCallSetupDao.getMinimumCallSetupListById(minimumCallSetupDto.getMinimumCallSetupId());
			}
			return minimumCallSetupDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	public void setMinimumCallSetupDao(MinimumCallSetupDao minimumCallSetupDao) {
		this.minimumCallSetupDao = minimumCallSetupDao;
	}

}
