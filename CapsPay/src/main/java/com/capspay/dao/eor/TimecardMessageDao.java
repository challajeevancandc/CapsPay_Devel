package com.capspay.dao.eor;

import java.util.Map;

import com.capspay.model.eor.TimecardMessage;

public interface TimecardMessageDao {

	TimecardMessage insertTimecardMessageData(TimecardMessage timecardMessage);

	boolean deleteTimecardMessage(Map<String, Object> params);

}
