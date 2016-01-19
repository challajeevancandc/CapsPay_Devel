package com.capspay.dao.batch.Impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.batch.TimecardDao;
import com.capspay.dto.batch.TimecardDto;
import com.capspay.dto.batch.TimecardHeaderDetailsDto;
import com.capspay.utils.ApplicationConstants;

@Repository
public class TimecardDaoImpl implements TimecardDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardDaoImpl.class);
	
	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder, Integer isClientUser) {
		logger.info("TimecardDaoImpl -> getTimecardsList");
		
		List<TimecardDto> tcList = new ArrayList<TimecardDto>();
		String orderCols = ApplicationConstants.EMPTY_STRING;
		Map<String, Object> params = new HashMap<String, Object>();
		
		if ((sortColumn == null) || (sortColumn.length() < 1)) {
			sortColumn = " lastName";
		}
		if ((sortOrder == null) || (sortOrder.length() < 1)) {
			sortOrder = " ASC";
		}
		
		if ("firstName".equalsIgnoreCase(sortColumn)) {
			orderCols = "t3.first_name "+ sortOrder +", t3.last_name, t3.ssn, startOfWeek"; 
		} 
		if ("lastName".equalsIgnoreCase(sortColumn)) {
			orderCols = "t3.last_name "+ sortOrder +", t3.first_name, t3.ssn, startOfWeek";
		}
		if ("ssn".equalsIgnoreCase(sortColumn)) {
			orderCols = "t3.ssn "+sortOrder+", t3.last_name, t3.first_name, startOfWeek";
		}
		if ("occupationCode".equalsIgnoreCase(sortColumn)) {
			orderCols = "t6.occ_code "+sortOrder+", t3.last_name, t3.first_name, t3.ssn, startOfWeek";
		}
		if ("jobTitle".equalsIgnoreCase(sortColumn)) {
			orderCols = "t6.description "+sortOrder+", t3.last_name, t3.first_name, t3.ssn, startOfWeek";
		}
		if ("totalgross".equalsIgnoreCase(sortColumn)) {
			orderCols = "total_gross "+sortOrder+", t3.last_name, t3.first_name, t3.ssn, startOfWeek";
		}
		if (orderCols.isEmpty()) {
			orderCols = "t3.last_name "+sortOrder+", t3.first_name, t3.ssn, startOfWeek";
		}
		
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		
		params.put("batchId", batchId);
		params.put("lastName", lastName);
		params.put("isShowFlagged", isShowFlagged);
		params.put("isShowErrored", isShowErrored);
		params.put("isShowNotes", isShowNotes);
		params.put("startIndex", startIndex);
		params.put("sortColumn", sortColumn);
		params.put("sortOrder", sortOrder);
		params.put("orderCols", orderCols);
		params.put("pageLimit", 101);
		
		if (isClientUser == 1) {
			tcList = sessionTemplate.selectList("timecardSqlMap.getTimecardsListforClientUser", params);
		} else {
			tcList = sessionTemplate.selectList("timecardSqlMap.getTimecardsList", params);
		}
		return tcList;
	}

	@Override
	public Integer getTimecardsListTotal(Long batchId, String lastName) {
		logger.info("TimecardDaoImpl -> getTimecardsListTotal");
		Map<String, Object> params = new HashMap<String, Object>();
		if (lastName == null) {
		    lastName = "%";
		} else {
		    lastName = lastName + "%";
		}
		params.put("batchId", batchId);
		params.put("lastName", lastName);
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardsListTotal", params);
	}

	@Override
	public TimecardHeaderDetailsDto getBatchTotals(Long batchId) {
		logger.info("TimecardDaoImpl -> getTimecardHeaderDetails");
		return sessionTemplate.selectOne("timecardSqlMap.getBatchTotals", batchId);
	}

	@Override
	public TimecardHeaderDetailsDto getTimecardFlagsAndErrorCount(Long batchId) {
		logger.info("TimecardDaoImpl -> getTimecardFlagsAndErrorCount");
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardFlagsAndErrorCount", batchId);
	}

	@Override
	public TimecardHeaderDetailsDto getTimecardStatus(Long batchId, Integer isClientUser) {
		logger.info("TimecardDaoImpl -> getTimecardStatus");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("isClientUser ", isClientUser);
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardStatus", params);
	}

	@Override
	public Integer approveBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> approveBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.approveBatch", params);
	}

	@Override
	public Integer reOpenBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> reOpenBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.reOpenBatch", params);
	}

	@Override
	public Integer submitBatch(Long batchId, Integer updateUser) {
		logger.info("TimecardDaoImpl -> submitBatch");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		return sessionTemplate.update("timecardSqlMap.submitBatch", params);
	}

	@Override
	public Integer deleteTimecards(Integer updateUser, Long timecardHeaderId) {
		logger.info("TimecardDaoImpl -> deleteTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("timecardHeaderId", timecardHeaderId);
		params.put("updateUser", updateUser);
		params.put("return", 0);
		return sessionTemplate.update("timecardSqlMap.deleteTimecards", params);
	}

}
