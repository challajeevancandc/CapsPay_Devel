/**
 * 
 */
package com.capspay.util.aws;


import javax.jms.Connection;
import javax.jms.JMSException;
import javax.jms.MessageConsumer;
import javax.jms.Session;

import com.capspay.dao.system.QueueLogDao;
import com.capspay.queue.rabbit.ConsumerProcessService;
/**	
 * This class is used to consume GTN (Invoicing and pre-invoice) requests
 * @author vyella
 *	
 */	
public class GTNSQSConsumer {	
	private Connection connection;
	private String queueName;
	private ConsumerProcessService consumerProcessService;
	private QueueLogDao queueLogDao;
	
	public void processConsumer() throws JMSException, InterruptedException {
		Session session = connection.createSession(false, Session.CLIENT_ACKNOWLEDGE);
		MessageConsumer messageConsumer = session.createConsumer(session.createQueue(queueName));
		messageConsumer.setMessageListener(new JMSMessageListener(consumerProcessService, queueLogDao));
		connection.start();
		Thread.sleep(2000);
	}
	public void destroy() throws JMSException {
		if(connection != null) {
			connection.close();
		}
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

	public void setQueueLogDao(QueueLogDao queueLogDao) {
		this.queueLogDao = queueLogDao;
	}

}
