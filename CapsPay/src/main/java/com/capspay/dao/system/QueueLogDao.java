package com.capspay.dao.system;

import com.capspay.dto.eor.QueueLogVO;

public interface QueueLogDao {

	void saveQueueLog(QueueLogVO params);

	boolean checkMessageExistByMessageId(String messageId, String status);

}
