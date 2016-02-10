package com.capspay.service.timecard.impl;

import java.util.List;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.capspay.dao.timecard.CrewTimecardDao;
import com.capspay.dto.timecard.CrewTimecardDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.TimecardDayDto;
import com.capspay.service.timecard.CrewTimecardService;

@Service(value = "crewTimecardService")
@Transactional
public class CrewTimecardServiceImpl implements CrewTimecardService {

	private static final Logger logger = LoggerFactory.getLogger(CrewTimecardServiceImpl.class);

	@Autowired
	private CrewTimecardDao crewTimecardDao;
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingBySsn(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingBySsn");
		return null;
	}

	@Override
	public CrewTimecardDto getCrewTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek, String type) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardFromBatch");
		try {
			CrewTimecardDto crewTimecardDto = new CrewTimecardDto();
			//CrewTimecardHeaderDto timecardHeaderDto = new CrewTimecardHeaderDto();
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardFromBatch(batchId, timecardHeaderId, lastName, firstName, ssn, startOfWeek, type);

			if(crewTimecardDto != null) {
				crewTimecardDto = getCrewTimecardHeaderDetail(crewTimecardDto.getTimecardHeaderId());
				//timecardHeaderDto.setMessage(ApplicationConstants.EMPTY_STRING);
			} else {
				//timecardHeaderDto.setMessage("No more rows in the batch.");
			}
			return crewTimecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public CrewTimecardHeaderDto getCrewTimecardDefaultsSettingByBatchId(Long batchId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDefaultsSettingByBatchId");
		try {
			CrewTimecardHeaderDto crewTimecardDto = new CrewTimecardHeaderDto();
			crewTimecardDto = this.crewTimecardDao.getCrewTimecardDefaultsSettingByBatchId(batchId);
			return crewTimecardDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	
	@Override
	public CrewTimecardDto saveOrUpdateCrewTimecard(CrewTimecardDto crewTimecardDto) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		try {
			return this.crewTimecardDao.saveOrUpdateCrewTimecard(crewTimecardDto);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}

	@Override
	public List<TimecardDayDto> getCrewTimecardDayList(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getCrewTimecardDayList");
		try {
			return this.crewTimecardDao.getCrewTimecardDayList(timecardHeaderId);
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	@Override
	public CrewTimecardDto getCrewTimecardHeaderDetail(Long timecardHeaderId) throws Exception {
		logger.info("CrewTimecardServiceImpl -> getTimecardHeaderDetail");
		try {
			CrewTimecardDto timecardHeaderDto = new CrewTimecardDto();
			timecardHeaderDto = this.crewTimecardDao.getCrewTimecardHeaderDetail(timecardHeaderId);
			timecardHeaderDto.setTimecardDayList(crewTimecardDao.getCrewTimecardDayList(timecardHeaderId));
			return timecardHeaderDto;
		} catch (Exception e) {
			e.printStackTrace();
			throw e;
		}
	}
	
	public void setCrewTimecardDao(CrewTimecardDao crewTimecardDao) {
		this.crewTimecardDao = crewTimecardDao;
	}

}
