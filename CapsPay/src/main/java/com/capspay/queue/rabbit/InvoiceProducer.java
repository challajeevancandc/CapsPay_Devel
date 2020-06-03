/**
 * 
 */
package com.capspay.queue.rabbit;

import java.util.Properties;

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
public class InvoiceProducer extends CommonProducer {
	
	AmqpTemplate amqpTemplateInvoice;
	
	@Required
	public void setAmqpTemplateInvoice(AmqpTemplate amqpTemplateInvoice) {
		this.amqpTemplateInvoice = amqpTemplateInvoice;
	}

	/* (non-Javadoc)
	 * @see com.capspay.queue.CommonProducer#sendToQueue(java.lang.String, java.lang.String, com.capspay.queue.Priority)
	 */
	@Override
	public void sendToQueue(String obj, String type, Priority priority) throws Exception {
		MessageProperties messageProperties = new MessageProperties();
		messageProperties.setContentType("text/plain");
		messageProperties.setHeader("type", type);
		messageProperties.setHeader("test", type);
		messageProperties.setPriority(priority.getValue());
		
		Message message = new Message(obj.getBytes(), messageProperties);
		
		amqpTemplateInvoice.send(message);
		System.out.println("Sent message from InvoiceProducer.");
	}
	

}
