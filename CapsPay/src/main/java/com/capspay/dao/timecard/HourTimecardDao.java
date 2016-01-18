package com.capspay.dao.timecard;

import java.util.List;

import com.capspay.dto.projects.BatchDefaultsDto;
import com.capspay.dto.timecard.HourTimecardDto;

public interface HourTimecardDao {
	
	public List<HourTimecardDto> getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId);
	
	public BatchDefaultsDto getBatchDefaultsByBatchId(Long batchId);
	
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type);
	
	/*public String getProjectNameById(Integer projectId);
	
	public Integer checkIsCfwtExcempt(Long batchId);
	
	public Integer checkIsSickTimeAccrual(Long batchId);*/

}
 