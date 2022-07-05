package com.capspay.dao.reports.impl;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.reports.ReportManagerDao;
import com.capspay.dto.reports.ReportManagerDto;
import static com.capspay.utils.ApplicationConstants.EMPTY_STRING;;

@Repository
public class ReportManagerDaoImpl implements ReportManagerDao {
	public static final Logger logger = LoggerFactory.getLogger(ReportManagerDaoImpl.class);


	@Autowired
	private SqlSessionTemplate sessionTemplate;

	@Override
	public List<ReportManagerDto> getReportManagerList(Integer userId, String reportInterval, String searchOptional, Integer basedOnId, String reportType, Integer programType) {
		logger.info("ReportManagerDaoImpl -> getReportManagerList");
		List<ReportManagerDto> reportManagerList = new ArrayList<ReportManagerDto>();
		try {

			Map<String, Object> parameterMap = new HashMap<String, Object>();
			parameterMap.put("userId", userId);
			parameterMap.put("reportInterval", reportInterval);
			parameterMap.put("searchOptional", searchOptional.equals(EMPTY_STRING) ? null : searchOptional);
			parameterMap.put("basedOnId", basedOnId);
			parameterMap.put("reportType", reportType);
			parameterMap.put("programType", programType);
			
			reportManagerList = sessionTemplate.selectList("reportManagerSqlMap.getReportManagerList", parameterMap);
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			throw e;
		}
		return reportManagerList;
	}

}
