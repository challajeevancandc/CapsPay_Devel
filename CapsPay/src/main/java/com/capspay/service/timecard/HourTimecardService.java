package com.capspay.service.timecard;

import com.capspay.model.timecard.TimecardHeader;
import java.text.ParseException;
import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.timecard.*;

public interface HourTimecardService {

	public HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception;
	
//	public TimecardHeaderDto getHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception;
	
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception;
	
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

	void saveOrUpdateTaxOverrideAmount (List<Map<String, String>> results, Long timecardHeaderId, String ssn)  throws Exception;

	BigDecimal calculateSickTimeHours(String workStartDate, String workEndDate, String occDesc, BigDecimal payUnits, Integer eorId);

	void resolveHourtimecardErrorsAndWarnings (List<ImportTimecardMessageDto> warningMessageDto) throws Exception;

	void resolveHourtimecardErrors(List<ImportTimecardMessageDto> errorMessageDto) throws Exception;

	 List<ImportTimecardMessageDto> getHourTimecardIssues (Long timecardHeaderId);

	 TimecardHeader saveOrUpdateTimecardHeader(TimecardHeader timecardHeader) ;

	String getTaxFrequency(TaxFrequencyHeaderRequest taxFrequencyHeaderRequest);

	void savetimecardMessage(HourTimecardDto hourTimecardDto) throws Exception;

	void deleteExistingGrosses(Long timecardHeaderId);
}
