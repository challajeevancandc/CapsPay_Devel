/**
 * 
 */
package com.capspay.util.aws;

import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;
import java.util.ResourceBundle;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.MessageListener;
import javax.jms.TextMessage;
import javax.mail.MessagingException;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.AddressException;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.databind.ObjectMapper;

/**
 * @author vyella
 *
 */


public class JMSMessageListener implements MessageListener {
	private static final Logger logger = LoggerFactory.getLogger(JMSMessageListener.class);
	
	private ConsumerProcessService consumerProcessService;
	private Properties prop;
	private Properties mailProp;
	
	
	public JMSMessageListener(ConsumerProcessService consumerProcessService) {
		super();
		this.consumerProcessService = consumerProcessService;
	}


	@Override
	public void onMessage(Message message) {
		if (message instanceof TextMessage) {// we set the converter targetType to text
	        try {
	            String json = ((TextMessage) message).getText(); 
	            ObjectMapper mapper = new ObjectMapper();// here you have your event object as json string
	            MessageVO messageVO = mapper.readValue(json, MessageVO.class); // convert back to event object
	            messageVO.setMessageId(message.getJMSMessageID());
	            logger.info("Before calling process on message " +message.getJMSMessageID());
	            this.processOnMessage(message, messageVO);
	            logger.info("After calling process on message " +message.getJMSMessageID());
	        }
	        catch (JMSException | IOException ex) {
	        	try {
	        		//local -> C:/var/capspay/login.properties
	        		InputStream input = new FileInputStream("/var/capspay/login.properties");
	        		prop = new Properties();
	        		prop.load(input);
	        		mailProp = new Properties();
	        		mailProp.put("mail.smtp.auth", false);
	        		mailProp.put("mail.smtp.starttls.enable", "true");
	        		mailProp.put("mail.smtp.host", prop.getProperty("SMTP_SERVER"));
	        		sendEmail(ex.getMessage(), message.getJMSMessageID());
	        		message.acknowledge();
				} catch (JMSException | IOException e) {
					e.printStackTrace();
				}
	           // throw new RuntimeException(ex);
	        }
	    }
	    else {
	        throw new IllegalArgumentException("Message must be of type TextMessage");
	    }
	}
	
	
	private void processOnMessage(Message message, MessageVO messageVO) throws JMSException {
		String queueAttribute = null;
		try {
			String invoiceGroupId = "";
			queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
			if(messageVO.getMessageAttributes().keySet().contains(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP)) {
				invoiceGroupId = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue();
			}
			logger.info("******************************Invoice started consuming **************************************************" + invoiceGroupId);
			if(message != null && message.getJMSRedelivered() == false) {
				logger.info("Message Id before consuming process" + message.getJMSMessageID());
				consumerProcessService.processConsumer(queueAttribute, messageVO.getMessage(), message, invoiceGroupId, 0);	
				logger.info("Message Id after consuming process" + message.getJMSMessageID());
			} else {
				message.acknowledge();
			}
			
		} catch (Exception e) {
			message.acknowledge();
		}

	}
	
	private void sendEmail(String message, String msgId) {
		Session session=Session.getInstance(mailProp,null);
		MimeMessage jMessage = new MimeMessage(session);
		try {
			jMessage.setFrom(new InternetAddress(prop.getProperty("EMAIL_FROM_ADDR")));
			jMessage.addRecipient(javax.mail.Message.RecipientType.TO, new InternetAddress(prop.getProperty("CAPSPAY_DEV_EMAIL")));
			StringBuilder msg = new StringBuilder(); 
			ResourceBundle resource = ResourceBundle.getBundle("buildInfo");
			String serverEnvironment = resource.getString("serverEnvironment");
			String environmentName = "";
			if (!"PROD".equals(serverEnvironment)) {
				environmentName = " in "+serverEnvironment;
			}
			String subject = "Message Retrival from Queue"+ " Errored  in "+environmentName;
			jMessage.setSubject(subject);
			msg.append("Hi,\n\nAWS SQS message with message Id: " ).append(msgId).append(", errored while retriving from Queue for below error.").append("\n" );
			msg.append(message).append(" \n");
			msg.append("\n\nThanks\nCapsPay Team");
			jMessage.setText(msg.toString());
			Transport.send(jMessage);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			e.printStackTrace();
		} 
	}
	 
}
