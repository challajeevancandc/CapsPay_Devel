/**
 * 
 */
package com.capspay.util.aws;


import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

/**	
 * @author vyella
 *	
 */	
public class GTNSQSConsumer {	
	//private static final Logger logger = LoggerFactory.getLogger(GTNSQSConsumer.class);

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

	public void setConsumer(com.capspay.util.aws.JMSMessageListener consumer) {
		this.consumer = consumer;
	}
	
}
