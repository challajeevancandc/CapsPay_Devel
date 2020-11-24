package com.capspay.dto.reports;

import java.io.Serializable;

public class MessageQueueLogVO implements Serializable{

	/**
	 * 
	 */
	private static final long serialVersionUID = 1L;
	
	private String messageId;
	
	private Integer isRemoveFromQueue;

	public String getMessageId() {
		return messageId;
	}

	public void setMessageId(String messageId) {
		this.messageId = messageId;
	}

	public Integer getIsRemoveFromQueue() {
		return isRemoveFromQueue;
	}

	public void setIsRemoveFromQueue(Integer isRemoveFromQueue) {
		this.isRemoveFromQueue = isRemoveFromQueue;
	}

}
