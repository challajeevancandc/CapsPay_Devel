package com.capspay.service.timecard;

import com.capspay.dto.timecard.HourTimecardDto;

public interface HourTimecardService {

	public HourTimecardDto getEmployeeDetailsBySSN(Integer eorId, Integer clientId, Integer projectId, Long batchId, String ssn, Integer eorEmployeeId, Long timecardHeaderId) throws Exception;
	
	public HourTimecardDto fetchHourTimecardFromBatch(Integer batchId, Integer timecardHeaderId, String lastName, String firstName, String ssn, String startOfWeek,String type) throws Exception;
	
	public HourTimecardDto saveOrUpdateHourTimecard(HourTimecardDto hourTimecardDto) throws Exception;
}
