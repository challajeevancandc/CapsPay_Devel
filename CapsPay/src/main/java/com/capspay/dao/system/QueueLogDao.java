package com.capspay.dao.system;

import com.capspay.dto.eor.QueueLogVO;

public interface QueueLogDao {

	void saveQueueLog(QueueLogVO params);

	String checkMessageExistByMessageId(String messageId, String status);

}
