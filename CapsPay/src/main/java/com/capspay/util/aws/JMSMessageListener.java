/**
 * 
 */
package com.capspay.util.aws;

import java.io.IOException;
import java.text.SimpleDateFormat;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;
import javax.jms.TextMessage;


import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class JMSMessageListener implements MessageListener {

	private ConsumerProcessService consumerProcessService;
	

	
	public JMSMessageListener(ConsumerProcessService consumerProcessService) {
		super();
		this.consumerProcessService = consumerProcessService;
	}


	@Override
	public void onMessage(Message message) {
		try {
			MessageVO messageVO = SQSUtil.handleMessage(message);
			this.processOnMessage(message, messageVO);
		} catch (JMSException | IOException e) {
			e.printStackTrace();
		}
	}
	
	
	private void processOnMessage(Message message, MessageVO messageVO) throws JMSException {
		String queueAttribute = null;
		//String invoiceGroupId = null;
		try {
			queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
			//invoiceGroupId = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue();
			if(message != null && message.getJMSRedelivered() == false) {
				consumerProcessService.processConsumerByType(queueAttribute, messageVO.getMessage());	
				message.acknowledge();
			} else {
				message.acknowledge();
			}
			
		} catch (Exception e) {
			message.acknowledge();
		}

	}

	 
}
