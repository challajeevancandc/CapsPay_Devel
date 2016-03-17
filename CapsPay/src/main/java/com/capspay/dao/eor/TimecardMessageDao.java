package com.capspay.dao.eor;

import com.capspay.model.eor.TimecardMessage;

public interface TimecardMessageDao {

	TimecardMessage insertTimecardMessageData(TimecardMessage timecardMessage);

	boolean deleteTimecardMessage(TimecardMessage timecardMessage);

}
