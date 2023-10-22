package com.capspay.service.timecard;

import java.util.List;
import java.util.Map;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;
import com.capspay.dto.timecard.ExpenseDto;
import com.capspay.model.common.TcHtgLog;

public interface TimecardIoService {

	void saveTimecard(CrewTimecardHeaderDto crewTimecardDto, boolean isExempt, boolean isShowDailyRate, boolean isPaidFullWeek, Map<String, TcHtgLog> htgLog) throws Exception;

	void deleteTimecardGross(Long timecardHeaderId, Integer updateUser) throws Exception;

	void updatePayCodes(Long timecardHeaderId, Long batchId) throws Exception;

	void saveClientAndProjectEmployee(CrewTimecardHeaderDto crewTimecardDto,Map<String, TcHtgLog> htgLog) throws Exception;

	void verifyAndCreateProjectEmployee(CrewTimecardHeaderDto crewTimecardDto,Map<String, TcHtgLog> logs) throws Exception;
	
	void saveOrUpdateTimecardNotes(NoteDto noteDto) throws Exception;
	
	void updateSickTimeHours(Long timecardHeaderId) throws Exception;
	
	List<ExpenseDto> checkExistingProjectEmployeeExpenses(CrewTimecardHeaderDto crewTimecardDto)  throws Exception;

	void insertTimecardMessage(Long batchId, String ssn,Long timecardHeaderId, Integer updateUser) throws Exception;
	
}
