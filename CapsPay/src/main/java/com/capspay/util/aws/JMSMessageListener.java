/**
 * 
 */
package com.capspay.util.aws;

import java.io.IOException;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;


import com.amazonaws.services.sqs.AmazonSQSAsync;
import com.amazonaws.services.sqs.model.ReceiveMessageRequest;
import com.amazonaws.services.sqs.model.ReceiveMessageResult;
import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;
import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class JMSMessageListener implements MessageListener {

	private ConsumerProcessService consumerProcessService;
	private QueueLogDao queueLogDao;
	
	public void processQueueConsumer(String url, AmazonSQSAsync  bufferedSqs)throws Exception {
		ReceiveMessageRequest receiveRequest = new ReceiveMessageRequest()
				.withQueueUrl(url)
				.withWaitTimeSeconds(30);
		ReceiveMessageResult result = bufferedSqs.receiveMessage(receiveRequest);
		if(result.getMessages() != null && !result.getMessages().isEmpty()) {
			for (com.amazonaws.services.sqs.model.Message messageData : result.getMessages()) {
				MessageVO message = SQSUtil.handleMessage(messageData);
				try {
					if(message != null && message.getMessageAttributes() != null && message.getMessageAttributes().containsKey("queue_type")) {
						consumerProcessService.processConsumerByType(message.getMessageAttributes().get("queue_type").getValue(), message.getMessage());
						this.saveQueueLog("", message.getMessageAttributes().get("queue_type").getValue(), "COMPLETED", message.getMessageId());
						bufferedSqs.deleteMessage(url, result.getMessages().get(0).getReceiptHandle());
					}	
				} catch (Exception e) {
					this.saveQueueLog(e.getLocalizedMessage(), message.getMessageAttributes().get("queue_type").getValue(), "FAILED", message.getMessageId());
				}

			}

		}
	}

	private void saveQueueLog(String message, String queueName, String status, String messageId) {
		QueueLogVO vo = new QueueLogVO();
		if(message != null) {
			message = message.length() > 50 ?message.substring(0, 50) : message;
		}
		vo.setMessage(message);
		vo.setQueueName(queueName);
		vo.setStatus(status);
		vo.setUniqueId(messageId);
		queueLogDao.saveQueueLog(vo);
	}
	private boolean getQueueLogDataByMessageId(String messageId) {
		return queueLogDao.checkMessageExistByMessageId(messageId, "STARTED");
	}

	public void setConsumerProcessService(ConsumerProcessService consumerProcessService) {
		this.consumerProcessService = consumerProcessService;
	}

	public void setQueueLogDao(QueueLogDao queueLogDao) {
		this.queueLogDao = queueLogDao;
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
			boolean duplicateMessageCheck = this.getQueueLogDataByMessageId(message.getJMSMessageID());
			if(duplicateMessageCheck && messageVO != null && messageVO.getMessageAttributes() != null && messageVO.getMessageAttributes().containsKey(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE)) {
				queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
				this.saveQueueLog("", queueAttribute, "STARTED", message.getJMSMessageID());
				consumerProcessService.processConsumer(queueAttribute, messageVO.getMessage());
				message.acknowledge();
				this.saveQueueLog("", queueAttribute, "COMPLETED", message.getJMSMessageID());
			}	
		} catch (Exception e) {
			this.saveQueueLog(e.getLocalizedMessage(), messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue(), "FAILED", message.getJMSMessageID());
		}
		
	}
	
}
