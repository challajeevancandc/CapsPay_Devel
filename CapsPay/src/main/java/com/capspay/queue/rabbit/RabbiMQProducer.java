package com.capspay.queue.rabbit;


import org.springframework.amqp.core.AmqpTemplate;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageProperties;
import org.springframework.beans.factory.annotation.Required;
import org.springframework.stereotype.Component;
import org.springframework.stereotype.Service;

import com.capspay.queue.CommonProducer;

public class RabbiMQProducer extends CommonProducer {

	protected AmqpTemplate amqpTemplate;

	@Required
	public void setAmqpTemplate(AmqpTemplate amqpTemplate) {
		this.amqpTemplate = amqpTemplate;
	}

	@Override
	public void sendToQueue(String obj) {
		MessageProperties messageProperties = new MessageProperties();
		messageProperties.setContentType("text/plain");
		Message message = new Message(obj.getBytes(), messageProperties);
		amqpTemplate.send(message);
		System.out.println("Sent message.");
	}
	
}
