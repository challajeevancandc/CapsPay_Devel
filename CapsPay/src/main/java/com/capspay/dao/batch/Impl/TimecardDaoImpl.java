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
import com.capspay.utils.ApplicationConstants;

@Repository
public class TimecardDaoImpl implements TimecardDao {
	
	private static final Logger logger = LoggerFactory.getLogger(TimecardDaoImpl.class);
	
	@Autowired
	SqlSessionTemplate sessionTemplate;

	@Override
	public List<TimecardDto> getTimecardsList(Long batchId, String lastName, Integer isShowFlagged, Integer isShowErrored, Integer isShowNotes, Integer startIndex, String sortColumn, String sortOrder) {
		
		logger.info("TimecardDaoImpl -> getTimecardsList");
		
		List<TimecardDto> tcList = new ArrayList<TimecardDto>();
		
		Map<String, Object> params = new HashMap<String, Object>();
		
		String orderCols = ApplicationConstants.EMPTY_STRING;
		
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
		
		System.out.println("batchId::" + batchId);
		System.out.println("lastName::" + lastName);
		System.out.println("isShowFlagged::" + isShowFlagged);
		System.out.println("isShowErrored::" + isShowErrored);
		System.out.println("isShowNotes::" + isShowNotes);
		System.out.println("startIndex::" + startIndex);
		System.out.println("sortColumn::" + sortColumn);
		System.out.println("sortOrder::" + sortOrder);
		System.out.println("orderCols::" + orderCols);
		tcList = sessionTemplate.selectList("timecardSqlMap.getTimecardsList", params);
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
		System.out.println("batchId::" + batchId);
		System.out.println("lastName::" + lastName);
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardsListTotal", params);
	}

	@Override
	public TimecardDto getTimecardHeaderDetails(Long batchId) {
		logger.info("TimecardDaoImpl -> getTimecardHeaderDetails");
		return sessionTemplate.selectOne("timecardSqlMap.getTimecardHeaderDetails", batchId);
	}

}
