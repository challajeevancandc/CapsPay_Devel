package com.capspay.dao.timecard;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

import com.capspay.dto.timecard.FringeDto;
import com.capspay.dto.timecard.FringeRuleDetailDto;
import com.capspay.dto.timecard.OneDayPayAssignmentDto;
import com.capspay.dto.timecard.TimecardFringeDayDataDto;
import com.capspay.dto.timecard.TimecardFringeDto;
import com.capspay.dto.timecard.TimecardHeaderDto;
import com.capspay.model.client.TimecardFringe;
import com.capspay.model.timecard.Fringe;


public interface FringeDao {
	
	public List<FringeDto> getTimecardFringeList(Long timecardHeaderId, Integer isShowFringesByDay, Integer isShowEmployeeFringes);
	
	public Fringe saveOrUpdateFringes(Fringe fringe);

	public BigDecimal fetchCurrentPaycardGrossFringeForTimecardHeader(long timecardHeaderId);

	public boolean deleteTimecardGrossFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean deleteFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean deleteEmployerFringeByPrimaryHeaderKey(long timecardHeaderId);

	public boolean getContractCalculateFringes(long timecardHeaderId);
	
	public List<FringeRuleDetailDto> getFringeRuleDetailList(Long timecardHeaderId, Integer pass, Integer calculateAccruals);
	
	public boolean updateTimecardHeaderNoPensionFlag(long timecardHeaderId, Integer noPension);
	
	public boolean updateTimecardHeaderTotalGross(long timecardHeaderId, Integer timecardHeaderUpdateCount, BigDecimal fringeDifference);
	
	public boolean setTimecardHeaderErrorFlag(long timecardHeaderId);
	
	public boolean clearTimecardHeaderErrorFlag(long timecardHeaderId);
	
	public BigDecimal getActualWorkedHours(long timecardHeaderId, long timecardDayId);
	
	public List<TimecardFringeDto> getTimecardFringeDayTotalsList(TimecardFringeDto timecardFringeDto);
	
	public TimecardFringe updateTimecardFringeData(TimecardFringe fringe);
	
	public TimecardHeaderDto fetchTimecardHeaderDataById(long timecardHeaderId);
	
	public OneDayPayAssignmentDto fetchOneDayPayAssignmentData(OneDayPayAssignmentDto oneDayPayAssignmentDto);
	
	public Integer insertPayCardGrossForEmployeeFringe(TimecardFringeDto fringeRuleDetailDto);
	
	public Integer refreshTimecardHeader(TimecardHeaderDto timecardHeaderDto);
	
	public Integer checkTimecardIsErrored(Long timecardHeaderId);
	
	public Integer saveIdleDayFringes(long timecardHeaderId, Integer userId);
	
	public TimecardFringeDayDataDto getFringeDayData(long timecardHeaderId, String workDate, Integer clientId, Integer fringeLineId);

	Integer calculateFringesFor401k(Integer eorEmployeeId, Long timecardHeaderId);

	Integer checkFringeableForPayType(String payTypeCode);

	Map<String,Object> getFringeDetailId(Integer fringeLineId, String workStartDate);

	Map<String, Integer> getPartialShiftsByTimecard(Integer timecardHeaderId, Integer fringeLineDetailId);

	Integer getNoOfWelfareDaysByPartialShifts(Integer fringeLineDetailId, BigDecimal noOfPartialShifts);

}
