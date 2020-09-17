/**
 * 
 */
package com.capspay.util.aws;


import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;
/**	
 * This class is used to consume GTN (Invoicing and pre-invoice) requests
 * @author vyella
 *	
 */	
public class GTNSQSConsumer {	
	private Connection connection;
	private String queueName;
	private JMSMessageListener consumer;

	public void processConsumer() throws JMSException, InterruptedException {
		Session session = connection.createSession(false, Session.AUTO_ACKNOWLEDGE);
		MessageConsumer messageConsumer = session.createConsumer(session.createQueue(queueName));
		messageConsumer.setMessageListener(consumer);
		connection.start();
		Thread.sleep(10000);
	}

	public void setQueueName(String queueName) {
		this.queueName = queueName;
	}

	public void setConnection(Connection connection) {
		this.connection = connection;
	}

	public void setConsumer(JMSMessageListener consumer) {
		this.consumer = consumer;
	}

}
