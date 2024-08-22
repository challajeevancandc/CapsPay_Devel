package com.capspay.dao.venueInterface.impl;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;

import com.capspay.utils.CommonUtil;
import org.apache.commons.lang.StringUtils;
import org.mybatis.spring.SqlSessionTemplate;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import com.capspay.dao.venueInterface.VenueInterfaceTimecardDao;
import com.capspay.dto.setup.OfficeDto;
import com.capspay.dto.system.LocationDto;
import com.capspay.dto.system.TrackingKeySetDto;
import com.capspay.dto.timecard.PayTypeDto;
import com.capspay.dto.venueInterface.VenueInterfaceTimecardDto;
import com.capspay.utils.VenueInterfaceStatusEnum;

@Repository
public class VenueInterfaceTimecardDaoImpl implements VenueInterfaceTimecardDao {

	private static final Logger logger = LoggerFactory.getLogger(VenueInterfaceTimecardDaoImpl.class);

	@PersistenceContext
	private EntityManager entityManager;

	@Autowired
	private SqlSessionTemplate sessionTemplate;

	public List<VenueInterfaceTimecardDto> getVenueInterfaceTimecardListForBatch(Long interfaceBatchId) {
		return sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getVenueInterfaceTimecardListForBatch", interfaceBatchId);

	}

	public void updateTimecardStatus(List<Long> timecardIds, VenueInterfaceStatusEnum status, String message, Integer updateUser) {
		if (message != null && message.length() > 255)
			message = message.substring(0, 255);
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("status", status);
		params.put("message", message);
		params.put("updateUser", updateUser);
		params.put("ids", timecardIds);
		sessionTemplate.update("venueInterfaceTimecardSqlMap.updateVenueInterfaceBatchStatus", params);
	}

	public String getScheduleOccupationCodeForClient(Integer contractId) {
		return sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getScheduleOccupationCodeForClient", contractId);
	}

	public String getGeocode(String zipcode) {
		return sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getGeocode", zipcode);

	}

	@Override
	public Integer deleteTimecards(Integer updateUser, Long batchId) {
		logger.info("TimecardDaoImpl -> deleteTimecards");
		Map<String, Object> params = new HashMap<String, Object>();
		params.put("batchId", batchId);
		params.put("updateUser", updateUser);
		params.put("return", 0);
		return sessionTemplate.update("timecardSqlMap.deleteTimecards", params);
	}

	public List<PayTypeDto> getPayTypeListForPayTypes(List<String> payTypeData) {

		String payType = null;
		payType = StringUtils.join(payTypeData, ',');
		String payTypes = payType.substring(0, payType.length()).replaceAll(",", "','");
		return sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getPayTypeListForPayTypes", "('" + payTypes + "')");
	}

	@Override
	public LocationDto getLocationByState(String state) {
		return sessionTemplate.selectOne("locationSqlMap.getLocationByState", state);
	}

	@Override
	public void updateTimecardHeaderTotals(Long timecardHeaderId) {
		sessionTemplate.update("timecardSqlMap.updateTimecardHeaderTotals", timecardHeaderId);
	}

	@Override
	public OfficeDto getOffceByAbrev(String abrev) {
		return sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getOfficeByAbrev", abrev);
	}

	public TrackingKeySetDto getTrackingKeySetByProject(Integer projectId) {
		return sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.getTrakingKeySetByProjectId", projectId);
	}
	
	@Override
	public List<Map<String, String>> getVenueInterfaceTimecardTaxOverrideDataByBatch(Long interfaceBatchId) {
		Map<String, Object> obj=new HashMap<String,Object>();
		return sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getVenueInterfaceTimecardTaxOverrideDataByBatch", interfaceBatchId);
	}

	@Override
	public Integer fetchReportGroupId(Integer projectId) throws Exception {
		try {
			Integer reportGroupId = null;
			reportGroupId = sessionTemplate.selectOne("venueInterfaceTimecardSqlMap.fetchReportGroupId", projectId);

			if (CommonUtil.nullCheck(reportGroupId) == 0) {
				throw new Exception("Failed to fetch Report Group Id");
			}
			return reportGroupId;
		} catch (Exception ex) {
			throw new Exception("Failed to fetch Report Group Id");
		}
	}

	public List<Integer> getInterfaceBatchIds() {
		return sessionTemplate.selectList("venueInterfaceTimecardSqlMap.getInterfaceBatchIds");
	}
}
