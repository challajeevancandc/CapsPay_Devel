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
import javax.mail.Authenticator;
import javax.mail.MessagingException;
import javax.mail.PasswordAuthentication;
import javax.mail.Session;
import javax.mail.Transport;
import javax.mail.internet.AddressException;
import javax.mail.internet.InternetAddress;
import javax.mail.internet.MimeMessage;

import org.json.JSONException;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;

import com.capspay.dao.common.CommonDao;
import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;
import com.capspay.utils.EmailService;
import com.fasterxml.jackson.annotation.JsonProperty;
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
	
//	@Autowired
//	CommonDao commonDao;
	
	public JMSMessageListener(ConsumerProcessService consumerProcessService) {
		super();
		this.consumerProcessService = consumerProcessService;
	}


	@Override
	public void onMessage(Message message) {
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		if (message instanceof TextMessage) {// we set the converter targetType to text
			
	        try {
	        	logger.info("Entry into onMessage " +message.getJMSMessageID());
	        //	commonDao.saveAPILog(methodName, "msg_listener", "In JMSMessageListener with Message Id: "+message.getJMSMessageID(), null);
	            String json = ((TextMessage) message).getText(); 
	            ObjectMapper mapper = new ObjectMapper();// here you have your event object as json string
	            MessageVO messageVO = mapper.readValue(json, MessageVO.class); // convert back to event object
	            messageVO.setMessageId(message.getJMSMessageID());
	            logger.info("Before calling process on message " +message.getJMSMessageID());
	        //    commonDao.saveAPILog(methodName, "msg_listener", "Before calling process on message with Message Id: "+message.getJMSMessageID(), null);
	            this.processOnMessage(message, messageVO);
	            logger.info("After calling process on message " +message.getJMSMessageID());
	        //    commonDao.saveAPILog(methodName, "msg_listener", "After calling process on message with Message Id: "+message.getJMSMessageID(), null);
		           
	        }
	        catch (JMSException | IOException ex) {
	        	try {
	        		//local -> C:/var/capspay/login.properties
	        		InputStream input = new FileInputStream("/var/capspay/login.properties");
	        		prop = new Properties();
	        		prop.load(input);
	        		mailProp = new Properties();
	        		mailProp.put("mail.smtp.auth", true);
	        		mailProp.put("mail.smtp.starttls.enable", "true");
	        		mailProp.put("mail.smtp.host", prop.getProperty("SMTP_SERVER"));
	        		mailProp.put("mail.smtp.port", prop.getProperty("SMTP_PORT"));
	        		sendEmail(ex.getMessage(), message);
	        		
	        		String messageData = ((TextMessage) message).getText();
	        		messageData=messageData.substring(0, messageData.indexOf("\"Message\":"))+"\"Message\":"+null+","+messageData.substring(messageData.indexOf("\"MessageAttributes\":")-1);
	        		JSONObject json = new JSONObject(messageData);
	        		JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
	        		String queueAttribute = queueAttributes.getJSONObject("queue_type").getString("Value");
	        		if(ApplicationConstants.QUEUE_TYPE_TIMECARD.equals(queueAttribute)) {
	        			logger.info("Message Id before consuming process" + message.getJMSMessageID());
	        		//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before consuming process: "+message.getJMSMessageID(), null);
	        			consumerProcessService.processConsumer(queueAttribute, null, message, "", 0);	
	        		//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id after consuming process: "+message.getJMSMessageID(), null);	     		       
						//message.acknowledge();
	        		} if(ApplicationConstants.QUEUE_TYPE_PAIDGROSS.equals(queueAttribute)) {
						consumerProcessService.processConsumer(queueAttribute, null, message, "", 0);
					} if (ApplicationConstants.QUEUE_TYPE_SUBMIT_REPORT.equals(queueAttribute)) {
						consumerProcessService.processConsumer(queueAttribute, null, message, "", 0);
					} else {
	        			logger.info("Message Id before acknowledging" + message.getJMSMessageID());
	        		//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before acknowledging: "+message.getJMSMessageID(), null);	     		       
	        			message.acknowledge();
	        		}
					
	        		
				} catch (Exception e ) {
					logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
				//	commonDao.saveAPILog(methodName, "Exception", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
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
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		try {
			String invoiceGroupId = "";
			queueAttribute = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE).getValue();
			if(messageVO.getMessageAttributes().keySet().contains(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP)) {
				invoiceGroupId = messageVO.getMessageAttributes().get(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP).getValue();
			}
			logger.info("******************************Invoice started consuming **************************************************" + invoiceGroupId);
		//	commonDao.saveAPILog(methodName, "msg_listener", "****Invoice started consuming *******"+invoiceGroupId, null);
			if(message != null && message.getJMSRedelivered() == false) {
				logger.info("Message Id before consuming process" + message.getJMSMessageID());
			//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before consuming process for inv grp id: "+invoiceGroupId+" is: "+message.getJMSMessageID(), null);
				consumerProcessService.processConsumer(queueAttribute, messageVO.getMessage(), message, invoiceGroupId, 0);	
				logger.info("Message Id after consuming process" + message.getJMSMessageID());
			//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id after consuming process for inv grp id: "+invoiceGroupId+" is: "+message.getJMSMessageID(), null);
			} else {
				logger.info("Message Id before acknowledging in processonmessage" + message.getJMSMessageID());
			//	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before acknowledging in processonmessage for inv grp id: "+invoiceGroupId+" is: "+message.getJMSMessageID(), null);
				message.acknowledge();
			}
			
		} catch (Exception e) {
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
			logger.info("Message Id before acknowledging in processonmessage exception" + message.getJMSMessageID());
		//	commonDao.saveAPILog(methodName, "Exception", "Message Id before acknowledging in processonmessage exception: "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			message.acknowledge();
		}

	}
	
	private void sendEmail(String errorMsg, Message message) {
		Authenticator auth = new Authenticator() {
			protected PasswordAuthentication getPasswordAuthentication() {  
			    return new PasswordAuthentication(prop.getProperty("EMAIL_SVR_USER"), prop.getProperty("EMAIL_SVR_PWD"));  
			      }  
		};
		String methodName = new Throwable().getStackTrace()[0].getMethodName();
		Session session=Session.getInstance(mailProp, auth);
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
			String subject = "Message Retrieval from Queue Errored "+environmentName;
			jMessage.setSubject(subject);
			msg.append("Hi,\n\nAWS SQS message with message Id: " ).append(message.getJMSMessageID()).append(", errored while retrieving from Queue for below error.").append("\n" );
			msg.append(errorMsg).append(" \n");
			msg.append("\n\nThanks\nCapsPay Team");
			jMessage.setText(msg.toString());
			Transport.send(jMessage);
		} catch (Exception e) {
			// TODO Auto-generated catch block
			logger.error("Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage());
		//	commonDao.saveAPILog(methodName, "Exception", "Errored while retrieving message from Queue: "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
			
		} 
	}
	 
}
