package com.capspay.service.timecard.impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.FringeDao;
import com.capspay.dto.timecard.FringeDto;
import com.capspay.service.timecard.FringeService;

@Service(value = "fringeService")
@Transactional
public class FringeServiceImpl implements FringeService {
	
	private static final Logger logger = LoggerFactory.getLogger(FringeServiceImpl.class);

	@Autowired
	private FringeDao fringeDao;

	@Override
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes) throws Exception {
		logger.info("FringeServiceImpl -> getTimecardFringeList");
		List<FringeDto> fringeDtoList = new ArrayList<FringeDto>();
		try {
			fringeDtoList = fringeDao.getTimecardFringeList(timecardHeaderId, isShowFringesByDay, isShowEmployeeFringes);		
			return fringeDtoList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public boolean calculateTimeCardFringes(long timecardHeaderId, int userId, boolean calculateEmployeeFringes, boolean calculateAccruals) {
		FringeCalculator fringeCalculator = new FringeCalculator();
		return fringeCalculator.calculateTimeCardFringes(timecardHeaderId, userId, calculateEmployeeFringes, calculateAccruals);
	}

	public void setFringeDao(FringeDao fringeDao) {
		this.fringeDao = fringeDao;
	}
	
	

}
