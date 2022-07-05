/**
 * 
 */
package com.capspay.util.aws;


import java.util.concurrent.Executors;

import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;

import com.capspay.queue.rabbit.ConsumerProcessService;

/*import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;

import com.amazon.sqs.javamessaging.AmazonSQSMessagingClientWrapper;
import com.amazon.sqs.javamessaging.ProviderConfiguration;
import com.amazon.sqs.javamessaging.SQSConnection;
import com.amazon.sqs.javamessaging.SQSConnectionFactory;
import com.amazonaws.services.elasticbeanstalk.model.Queue;
import com.amazonaws.services.sqs.AmazonSQS;
import com.amazonaws.services.sqs.AmazonSQSClientBuilder;
import com.capspay.queue.rabbit.ConsumerProcessService;
import com.sun.xml.internal.bind.annotation.OverrideAnnotationOf;*/
/**	
 * This class is used to consume GTN (Invoicing and pre-invoice) requests
 * @author vyella
 *	
 */	

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
public class GTNSQSConsumer {
	
	private static final Logger logger = LoggerFactory.getLogger(GTNSQSConsumer.class);
	private Connection connection;
	private String queueName;
	private ConsumerProcessService consumerProcessService;
	
	
	public void processConsumer() throws JMSException, InterruptedException {
		
		/*
		 * SQSConnectionFactory connectionFactory = new SQSConnectionFactory(new
		 * ProviderConfiguration(), AmazonSQSClientBuilder.defaultClient());
		 * 
		 * SQSConnection connection = connectionFactory.createConnection();
		 * 
		 * AmazonSQSMessagingClientWrapper client =
		 * connection.getWrappedAmazonSQSClient();
		 * 
		 * Session session = connection.createSession(false,
		 * Session.CLIENT_ACKNOWLEDGE);
		 * 
		 * javax.jms.Queue queue =
		 * session.createQueue(environment.getProperty("CHECK_QUEUE_URL"));
		 * 
		 * MessageConsumer consumer = session.createConsumer(queue);
		 * 
		 * consumer.setMessageListener(new JMSMessageListener(consumerProcessService));
		 * 
		 * connection.start();
		 * 
		 * Thread.sleep(30000);
		 */
		
		System.out.println("****************************Inside gtn listener*****************************************");
		Session session = connection.createSession(false, Session.CLIENT_ACKNOWLEDGE);
		MessageConsumer messageConsumer = session.createConsumer(session.createQueue(queueName));
		messageConsumer.setMessageListener(new JMSMessageListener(consumerProcessService));
		connection.start();
		Thread.sleep(30000);
	
	}
	public void close() {
		 Executors.newSingleThreadExecutor().execute(new Runnable() {
		        public void run() {
		        	try {
						connection.stop();
						connection.close();
					} catch (JMSException e) {
						// TODO Auto-generated catch block
						logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
					}
		        }
		    });
	}
	
	public void setQueueName(String queueName) {
		this.queueName = queueName;
	}

	public void setConnection(Connection connection) {
		this.connection = connection;
	}

	public void setConsumerProcessService(ConsumerProcessService consumerProcessService) {
		this.consumerProcessService = consumerProcessService;
	}
}
