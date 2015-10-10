package com.capspay.service.setup.impl;

import java.util.Date;
import java.util.List;
import javax.transaction.Transactional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.BeanUtils;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import com.capspay.dao.setup.MinimumCallSetupDao;
import com.capspay.dto.setup.MinimumCallSetupDto;
import com.capspay.model.setup.MinimumCallSetup;
import com.capspay.service.setup.MinimumCallSetupService;

@Service(value = "minimumCallSetupService")
@Transactional
public class MinimumCallSetupServiceImpl implements MinimumCallSetupService {

	private static final Logger logger = LoggerFactory.getLogger(MinimumCallSetupServiceImpl.class);

	@Autowired
	MinimumCallSetupDao minimumCallSetupDao;

	/**
	 * get all Minimum Call Setup values from database and assign it to list of
	 * Minimum Call Setup dtos.
	 */

	@Override
	public List<MinimumCallSetupDto> getMinimumCallSetupList(Long contractId) {
		logger.info("MinimumCallSetupServiceImpl -> getMinimumCallSetupList");
		List<MinimumCallSetupDto> minimumCallSetupList = minimumCallSetupDao.getMinimumCallSetupList(contractId);
		return minimumCallSetupList;

	}

	/**
	 * adding Minimum Call Setup values to database.
	 */
	@Override
	public MinimumCallSetupDto saveOrUpdateMinimumCallSetup(MinimumCallSetupDto minimumCallSetupDto) {

		MinimumCallSetup minimumCallSetup = new MinimumCallSetup();
		BeanUtils.copyProperties(minimumCallSetupDto, minimumCallSetup);
		if (minimumCallSetup.getHgMinCallAssignmentId() < 1) {
			minimumCallSetup.setHgMinCallAssignmentId(null);
			minimumCallSetup.setUpdateCount(0);
		} else {
			minimumCallSetup.setUpdateCount(minimumCallSetupDto.getUpdateCount() + 1);
		}
		minimumCallSetup.setUpdateDatetime(new Date());

		minimumCallSetup = this.minimumCallSetupDao.saveOrUpdateMinimumCallSetup(minimumCallSetup);
		logger.info("minCallSetup -> saveOrUpdateMinCallSetup");
		BeanUtils.copyProperties(minimumCallSetup, minimumCallSetupDto);
		if(minimumCallSetupDto.getDeleted() != 1) {
			minimumCallSetupDto = minimumCallSetupDao.getMinimumCallSetupListById(minimumCallSetupDto.getHgMinCallAssignmentId());
		}
		return minimumCallSetupDto;
	}

	public void setMinimumCallSetupDao(MinimumCallSetupDao minimumCallSetupDao) {
		this.minimumCallSetupDao = minimumCallSetupDao;
	}

	
}
