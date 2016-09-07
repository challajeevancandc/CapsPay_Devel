package com.capspay.service.timecard;

import com.capspay.dto.common.NoteDto;
import com.capspay.dto.timecard.CrewTimecardHeaderDto;

public interface TimecardIoService {

	void saveTimecard(CrewTimecardHeaderDto crewTimecardDto, boolean isExempt, boolean isShowDailyRate, boolean isPaidFullWeek) throws Exception;

	void deleteTimecardGross(Long timecardHeaderId, Integer updateUser) throws Exception;

	void updatePayCodes(Long timecardHeaderId, Long batchId) throws Exception;

	void saveClientAndProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception;

	void verifyAndCreateProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception;
	
	void deleteTrackingKeysetValues(Long timecardHeaderId, Integer updateUser) throws Exception;

	void saveOrUpdateTimecardNotes(NoteDto noteDto) throws Exception;

}
