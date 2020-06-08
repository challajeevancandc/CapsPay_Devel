package com.capspay.queue.rabbit;


import java.util.UUID;

import org.springframework.amqp.core.AmqpTemplate;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageProperties;
import org.springframework.amqp.rabbit.connection.CachingConnectionFactory;
import org.springframework.beans.factory.annotation.Required;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.dto.eor.QueueLogVO;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;

public class GtnProducer extends CommonProducer {

	protected AmqpTemplate amqpTemplate;
	
	CachingConnectionFactory connectionFactory ;
	
    
    private QueueLogDao queueLogDao;
    
	
   
    @Required
   	public void setQueueLogDao(QueueLogDao queueLogDao) {
   		this.queueLogDao = queueLogDao;
   	}

	@Required
	public void setConnectionFactory(CachingConnectionFactory connectionFactory) {
		this.connectionFactory = connectionFactory;
	}

	@Required
	public void setAmqpTemplate(AmqpTemplate amqpTemplate) {
		this.amqpTemplate = amqpTemplate;
	}

	@Override
	public boolean sendToQueue(String obj, String type, Priority priority) throws Exception {
		try {
			QueueLogVO vo = new QueueLogVO();
			vo.setMessage("");
			vo.setQueueName("gtnQueue");
			vo.setStatus("PENDING");
			vo.setUniqueId(UUID.randomUUID().toString());
			queueLogDao.saveQueueLog(vo);
			MessageProperties messageProperties = new MessageProperties();
			messageProperties.setContentType("text/plain");
			messageProperties.setHeader("messageId", vo.getUniqueId());
			messageProperties.setHeader("type", type);
			messageProperties.setPriority(priority.getValue());
			System.out.println(messageProperties.getPriority());
			Message message = new Message(obj.getBytes(), messageProperties);
			
			amqpTemplate.send(message);
			System.out.println("Sent message from GtnProducer.");
			return true;
		} catch (Exception e) {
			return false;
		}
		
	}
}
