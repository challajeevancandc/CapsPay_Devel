package com.capspay.queue.rabbit;


import java.util.Properties;

import org.springframework.amqp.core.AmqpTemplate;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageProperties;
import org.springframework.amqp.rabbit.connection.CachingConnectionFactory;
import org.springframework.amqp.rabbit.core.RabbitAdmin;
import org.springframework.beans.factory.annotation.Required;

import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;

public class GtnProducer extends CommonProducer {

	protected AmqpTemplate amqpTemplate;
	
	CachingConnectionFactory connectionFactory ;
	
    private RabbitAdmin admin;
	
    
    @Required
	public void setAdmin(RabbitAdmin admin) {
		this.admin = admin;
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
	public void sendToQueue(String obj, String type, Priority priority) throws Exception {
		MessageProperties messageProperties = new MessageProperties();
		messageProperties.setContentType("text/plain");
		messageProperties.setHeader("test", type);
		messageProperties.setHeader("type", type);
		Integer messagesCount = this.getCounts();
		messageProperties.setPriority(priority.getValue());
		System.out.println(messageProperties.getPriority());
		
		Message message = new Message(obj.getBytes(), messageProperties);
		if(messagesCount != null && messagesCount > 50000) {
			throw new Exception("Queue is Full ");
		}
		amqpTemplate.send(message);
		System.out.println("Sent message from GtnProducer.");
	}
	
	 public Integer getCounts(){
	        Properties props;
	        Integer messageCount;
	            props = admin.getQueueProperties("gtnQueue");
	            messageCount = Integer.parseInt(props.get("QUEUE_MESSAGE_COUNT").toString());
	            System.out.println("gtnQueue "  + " has " + messageCount + " messages");
	            return messageCount;
	    }
}
