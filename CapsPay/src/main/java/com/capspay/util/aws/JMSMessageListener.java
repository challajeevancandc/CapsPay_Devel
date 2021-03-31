/**
 * 
 */
package com.capspay.util.aws;

import java.io.IOException;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;
import javax.jms.TextMessage;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class JMSMessageListener implements MessageListener {
	private static final Logger logger = LoggerFactory.getLogger(JMSMessageListener.class);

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
		try {
			queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
			String invoiceGroupId = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue();
			logger.info("******************************Invoice started consuming **************************************************" + invoiceGroupId);
			if(message != null && message.getJMSRedelivered() == false) {
				consumerProcessService.processConsumer(queueAttribute, messageVO.getMessage(), message, invoiceGroupId, 0);	
			} else {
				message.acknowledge();
			}
			
		} catch (Exception e) {
			message.acknowledge();
		}

	}

	 
}
