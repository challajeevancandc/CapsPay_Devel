package com.capspay.dao.eor;

import java.util.List;
import java.util.Map;

import com.capspay.dto.eor.TimeCardMessageDto;
import com.capspay.model.eor.TimecardMessage;

public interface TimecardMessageDao {

	TimecardMessage insertTimecardMessageData(TimecardMessage timecardMessage);

	boolean deleteTimecardMessage(Map<String, Object> params);
	
	List<TimeCardMessageDto> getTimecardMessagesList(Integer timecardHeaderId);

	boolean deleteTimecardFringeMessage(Map<String, Object> params);

	List<String> getFpsTimecardWarningMessages(Integer timecardHeaderId);

	List<String> getFpsTimecardErrorMessages(Integer timecardHeaderId);

	List<String> checkUnresolvedMsgExists (Long timecardHeaderId, List<String> computeMessages);

	void saveTimecardMessage(TimecardMessage timecardMessage);

	void removeErrorMessage(Long timecardHeaderId);
}
