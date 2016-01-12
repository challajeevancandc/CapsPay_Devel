package com.capspay.service.batch.Impl;

import java.util.ArrayList;
import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.service.batch.TimecardService;

@Service("timecardService")
@Transactional
public class TimecardServiceImpl implements TimecardService {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardServiceImpl.class);
	
	@Autowired
	TimecardDao timecardDao;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsList");
		try {
			List<TimecardDto> tcList = new ArrayList<TimecardDto>();
			tcList = timecardDao.getTimecardsList(batchId, lastName, isShowFlagged, isShowErrored, isShowNotes, startIndex, sortColumn, sortOrder);
			return tcList;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public Integer getTimecardsListTotal(Long batchId, String lastName) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardsListTotal");
		try {
			return timecardDao.getTimecardsListTotal(batchId, lastName);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId) throws Exception {
		logger.info("TimecardServiceImpl -> getTimecardHeaderDetails");
		return timecardDao.getTimecardHeaderDetails(batchId);
	}

}
