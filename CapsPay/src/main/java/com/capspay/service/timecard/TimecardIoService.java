package com.capspay.service.timecard;

import java.lang.reflect.InvocationTargetException;

import com.capspay.dto.timecard.CrewTimecardHeaderDto;

public interface TimecardIoService {

	void saveTimecard(CrewTimecardHeaderDto crewTimecardDto) throws Exception;

	void deleteTimecardGross(Long timecardHeaderId, Integer updateUser) throws Exception;

	void updatePayCodes(Long timecardHeaderId, Long batchId) throws Exception;

	void saveClientAndProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception;

	void verifyAndCreateProjectEmployee(CrewTimecardHeaderDto crewTimecardDto) throws Exception;

}
