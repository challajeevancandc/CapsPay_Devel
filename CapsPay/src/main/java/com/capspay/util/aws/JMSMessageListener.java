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
import com.fasterxml.jackson.databind.ObjectMapper;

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
		if (message instanceof TextMessage) {// we set the converter targetType to text
	        try {
	            String json = ((TextMessage) message).getText(); 
	            ObjectMapper mapper = new ObjectMapper();// here you have your event object as json string
	            MessageVO messageVO = mapper.readValue(json, MessageVO.class); // convert back to event object
	            messageVO.setMessageId(message.getJMSMessageID());
	            this.processOnMessage(message, messageVO);
	        }
	        catch (JMSException | IOException ex) {
	        	try {
					message.acknowledge();
				} catch (JMSException e) {
					e.printStackTrace();
				}
	            throw new RuntimeException(ex);
	        }
	    }
	    else {
	        throw new IllegalArgumentException("Message must be of type TextMessage");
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
