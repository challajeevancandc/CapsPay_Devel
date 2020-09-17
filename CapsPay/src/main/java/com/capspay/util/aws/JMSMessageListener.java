/**
 * 
 */
package com.capspay.util.aws;

import java.io.IOException;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;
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

	private static final String START_MESSAGE="Started Process";
	private static final String END_MESSAGE="Completed Process";
	private static final String START_STATUS="STARTED";
	private static final String END_STATUS="COMPLETED";
	private static final String FAILED_STATUS="FAILED";
	@Override
	public void onMessage(Message message) {
		try {
			MessageVO messageVO = SQSUtil.handleMessage(message);
			this.processOnMessage(message, messageVO);
		} catch (JMSException | IOException e) {
			e.printStackTrace();
		}
	}
	
	
	private void saveQueueLog(String message, String queueName, String status, String messageId) {
		QueueLogVO vo = new QueueLogVO();
		if(message != null) {
			message = message.length() > 100 ?message.substring(0, 100) : message;
		}
		vo.setMessage(message);
		vo.setQueueName(queueName);
		vo.setStatus(status);
		vo.setUniqueId(messageId);
		queueLogDao.saveQueueLog(vo);
	}

	private void processOnMessage(Message message, MessageVO messageVO) throws JMSException {
		String queueAttribute = null;
		try {
			boolean duplicateMessageCheck = this.getQueueLogDataByMessageId(message.getJMSMessageID());
			if(duplicateMessageCheck && messageVO != null && messageVO.getMessageAttributes() != null && messageVO.getMessageAttributes().containsKey(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE)) {
				queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
				this.saveQueueLog(START_MESSAGE, queueAttribute, START_STATUS, message.getJMSMessageID());
				consumerProcessService.processConsumer(queueAttribute, messageVO.getMessage());
				message.acknowledge();
				this.saveQueueLog(END_MESSAGE, queueAttribute, END_STATUS, message.getJMSMessageID());
			}	
		} catch (Exception e) {
			this.saveQueueLog(e.getLocalizedMessage(), messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue(), FAILED_STATUS, message.getJMSMessageID());
		}
		
	}
	
	private boolean getQueueLogDataByMessageId(String messageId) {
		return queueLogDao.checkMessageExistByMessageId(messageId, START_STATUS);
	}

	public void setConsumerProcessService(ConsumerProcessService consumerProcessService) {
		this.consumerProcessService = consumerProcessService;
	}

	public void setQueueLogDao(QueueLogDao queueLogDao) {
		this.queueLogDao = queueLogDao;
	}
}
