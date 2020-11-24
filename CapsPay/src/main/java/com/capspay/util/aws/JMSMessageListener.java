/**
 * 
 */
package com.capspay.util.aws;

import java.io.IOException;
import java.util.Enumeration;

import javax.jms.BytesMessage;
import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;
import javax.jms.TextMessage;

import org.apache.commons.lang.SerializationUtils;

import com.amazonaws.util.Base64;
import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;
import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * @author vyella
 *
 */
public class JMSMessageListener implements MessageListener {

	private ConsumerProcessService consumerProcessService;
	private QueueLogDao queueLogDao;

	private static final String START_MESSAGE="Started Process";
	private static final String END_MESSAGE="Completed Process";
	private static final String START_STATUS="STARTED";
	private static final String END_STATUS="COMPLETED";
	private static final String FAILED_STATUS="FAILED";
	
	public JMSMessageListener(ConsumerProcessService consumerProcessService, QueueLogDao queueLogDao) {
		super();
		this.consumerProcessService = consumerProcessService;
		this.queueLogDao = queueLogDao;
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
	            throw new RuntimeException(ex);
	        }
	    }
	    else {
	        throw new IllegalArgumentException("Message must be of type TextMessage");
	    }
	}
	
	
	private void saveQueueLog(String message, String queueName, String status, String messageId, String invoiceGroupId) {
		QueueLogVO vo = new QueueLogVO();
		if(message != null) {
			message = message.length() > 100 ?message.substring(0, 100) : message;
		}
		vo.setMessage(message);
		vo.setQueueName(queueName);
		vo.setStatus(status);
		vo.setUniqueId(messageId);
		if(invoiceGroupId != null) {
			vo.setInvoiceGroupId(invoiceGroupId);
		}
		queueLogDao.saveQueueLog(vo);
	}

	private void processOnMessage(Message message, MessageVO messageVO) throws JMSException {
		String queueAttribute = null;
		String invoiceGroupId = null;
		try {
			String queueLogStatus = this.getQueueLogDataByMessageId(message.getJMSMessageID());
			if(queueLogStatus.equals(ApplicationConstants.QUEUE_LOG_STATUS_NEW) && messageVO != null && messageVO.getMessageAttributes() != null && messageVO.getMessageAttributes().containsKey(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE)) {
				queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
				invoiceGroupId = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue();
				
				this.saveQueueLog(START_MESSAGE, queueAttribute, START_STATUS, message.getJMSMessageID(), invoiceGroupId);
				consumerProcessService.processConsumerByType(queueAttribute, messageVO.getMessage());
				message.acknowledge();
			}
			if(queueLogStatus.equals(ApplicationConstants.QUEUE_LOG_STATUS_DELETE)) {
				message.acknowledge();
			}
		} catch (Exception e) {
			this.saveQueueLog(e.getLocalizedMessage(), messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue(), FAILED_STATUS, message.getJMSMessageID(), messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue());
			message.acknowledge();
		}
		
	}
	
	private String getQueueLogDataByMessageId(String messageId) {
		return queueLogDao.checkMessageExistByMessageId(messageId, START_STATUS);
	}
}
