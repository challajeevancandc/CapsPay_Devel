package com.capspay.util.aws;

import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;

/**
 * This class will consume queue messages from SQS asynchronously 
 * and process them to complete the flow  
 * 
 * @author vyella
 *
 */
public class JMSConsumer {
	
	
	private Connection connection;
	private String queueName;
	private com.capspay.util.aws.JMSMessageListener consumer;
	
	public void processAsyncJMSConsumer() throws JMSException, InterruptedException {
		Session session = connection.createSession(false, Session.CLIENT_ACKNOWLEDGE);
		
		MessageConsumer messageConsumer = session.createConsumer(session.createQueue("capspay-sqs-dev-gtn"));
		messageConsumer.setMessageListener(consumer);
		
		/*MessageConsumer checkPrintMessageConsumer = session.createConsumer(session.createQueue(checkQueueName));
		checkPrintMessageConsumer.setMessageListener(new com.capspay.util.aws.MessageConsumer());
		
		MessageConsumer reportsMessageConsumer = session.createConsumer(session.createQueue(reportQueueName));
		reportsMessageConsumer.setMessageListener(new com.capspay.util.aws.MessageConsumer());
		*/
		connection.start();
		Thread.sleep(10000);
	}

	public void setConnection(Connection connection) {
		this.connection = connection;
	}

	public void setConsumer(com.capspay.util.aws.JMSMessageListener consumer) {
		this.consumer = consumer;
	}
	
	

}
