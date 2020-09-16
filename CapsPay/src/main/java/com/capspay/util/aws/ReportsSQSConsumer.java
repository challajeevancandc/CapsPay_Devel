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
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.core.env.Environment;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.services.sqs.AmazonSQSAsync;
import com.amazonaws.services.sqs.AmazonSQSAsyncClientBuilder;
import com.amazonaws.services.sqs.buffered.AmazonSQSBufferedAsyncClient;
import com.amazonaws.services.sqs.buffered.QueueBufferConfig;

/**
 * @author vyella
 *
 */
public class ReportsSQSConsumer {
	
	private static final Logger logger = LoggerFactory.getLogger(ReportsSQSConsumer.class);

	
	private Connection connection;
	private String queueName;
	private com.capspay.util.aws.JMSMessageListener consumer;
	
	@Autowired
	Environment environment;
	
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
