package com.capspay.service.timecard;

import java.math.BigDecimal;
import java.text.ParseException;
import java.util.List;
import java.util.Map;

import com.capspay.dto.setup.InvoiceDataVO;
import com.capspay.dto.timecard.*;
import com.capspay.model.common.TcHtgLog;

public interface HourTimecardService {

	public HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception;
	
//	public TimecardHeaderDto getHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception;
	
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto,Map<String,TcHtgLog> htgLog) throws Exception;
	
	public TimecardHeaderDto getHourTimecardHeaderDetail(Long timecardHeaderId, boolean isOverride) throws Exception;
	
	public List<HourTimecardGrossDto> getHourTimecardGrossList(Long timecardHeaderId) throws Exception;
	
	public Integer updateTimecardDay(Long timecardHeaderId) throws Exception;
	
	public HomeStateDto validateHomeState(HomeStateDto homeStateDto) throws Exception;
	
	public void deleteTimecardMessages(Map<String, Object> params) throws Exception;
	
	public void updateTimecardDayOccupation(Long timecardHeaderId) throws Exception;
	
	public String saveModifiedTkValues(String timecardTK) throws Exception;
	
	public List<TaxOverrideDto> getTaxTypeList(Long timecardHeaderId) throws Exception;
	
	public List<TaxOverrideDto> saveOrUpdateTaxOverrideAmount(List<TaxOverrideDto> taxOverrideDto ) throws Exception;

	HourTimecardDto getUpdatedTimecardGross(TimecardPaidGrossHeaderDto timecardHeaderDto) throws Exception;

    List<TimecardHeaderStatusDto> getTimeCardHeaderStatusData(String timecardHeaderId);

	public HomeStateForBDDto validateHomeStateForBatchDefault(HomeStateForBDDto homeStateDto) throws Exception;
	public HourTimecardDto calculateHourlyPayRateForHourTimecard(HourTimecardDto hourTimecardDto) throws ParseException;
}
