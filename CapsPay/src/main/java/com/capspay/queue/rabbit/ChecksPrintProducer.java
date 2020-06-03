/**
 * 
 */
package com.capspay.queue.rabbit;

import org.springframework.amqp.core.AmqpTemplate;
import org.springframework.amqp.core.Message;
import org.springframework.amqp.core.MessageProperties;
import org.springframework.beans.factory.annotation.Required;

import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;

/**
 * @author vyella
 *
 */
public class ChecksPrintProducer extends CommonProducer {
	
	AmqpTemplate amqpTemplateChecksPrint;
	
	@Required
	public void setAmqpTemplateChecksPrint(AmqpTemplate amqpTemplateChecksPrint) {
		this.amqpTemplateChecksPrint = amqpTemplateChecksPrint;
	}

	/* (non-Javadoc)
	 * @see com.capspay.queue.CommonProducer#sendToQueue(java.lang.String, java.lang.String, com.capspay.queue.Priority)
	 */
	@Override
	public void sendToQueue(String obj, String type, Priority priority) throws Exception {
		MessageProperties messageProperties = new MessageProperties();
		messageProperties.setContentType("text/plain");
		messageProperties.setHeader("test", type);
		messageProperties.setHeader("type", type);
		messageProperties.setPriority(priority.getValue());
		Message message = new Message(obj.getBytes(), messageProperties);
		amqpTemplateChecksPrint.send(message);
		System.out.println("Sent message from ChecksPrintProducer.");
	}
	

}
