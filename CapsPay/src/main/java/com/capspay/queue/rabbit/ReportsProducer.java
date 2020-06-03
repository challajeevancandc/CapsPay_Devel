package com.capspay.queue.rabbit;


import org.springframework.amqp.core.AmqpTemplate;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageProperties;
import org.springframework.beans.factory.annotation.Required;

import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;

public class ReportsProducer extends CommonProducer {

	protected AmqpTemplate amqpTemplateRep;

	@Required
	public void setAmqpTemplateRep(AmqpTemplate amqpTemplateRep) {
		this.amqpTemplateRep = amqpTemplateRep;
	}

	@Override
	public void sendToQueue(String obj, String type, Priority priority)throws Exception  {
		MessageProperties messageProperties = new MessageProperties();
		messageProperties.setContentType("text/plain");
		messageProperties.setHeader("test", type);
		messageProperties.setHeader("type", type);
		messageProperties.setPriority(5);
		System.out.println(messageProperties.getPriority());
		Message message = new Message(obj.getBytes(), messageProperties);
		amqpTemplateRep.send(message);
		System.out.println("Sent message from ReportsProducer .");
	}
	
}
