package com.capspay.util.aws;

import com.capspay.queue.rabbit.ConsumerProcessService;
import com.capspay.utils.ApplicationConstants;
import com.fasterxml.jackson.databind.ObjectMapper;
import lombok.extern.slf4j.Slf4j;
import org.json.JSONObject;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.cloud.aws.messaging.listener.SqsMessageDeletionPolicy;
import org.springframework.cloud.aws.messaging.listener.annotation.SqsListener;
import org.springframework.stereotype.Component;

import javax.jms.JMSException;
import javax.jms.Message;
import javax.jms.TextMessage;
import java.io.FileInputStream;
import java.io.IOException;
import java.io.InputStream;
import java.util.Properties;

@Component
@Slf4j
public class CustomMessageQueue {
    private static final Logger logger = LoggerFactory.getLogger(CustomMessageQueue.class);

    private ConsumerProcessService consumerProcessService;
    private Properties prop;
    private Properties mailProp;

    @SqsListener(value = "${capspay-sqs-local-paid-gross}", deletionPolicy = SqsMessageDeletionPolicy.ON_SUCCESS)
    public void receive(Message message) {
        String methodName = new Throwable().getStackTrace()[0].getMethodName();
        if (message instanceof TextMessage) {
            try {
                logger.debug("Entry into onMessage " + message.getJMSMessageID());
                //	commonDao.saveAPILog(methodName, "msg_listener", "In JMSMessageListener with Message Id: "+message.getJMSMessageID(), null);
                String json = ((TextMessage) message).getText();
                ObjectMapper mapper = new ObjectMapper();// here you have your event object as json string
                MessageVO messageVO = mapper.readValue(json, MessageVO.class); // convert back to event object
                messageVO.setMessageId(message.getJMSMessageID());
                logger.debug("Before calling process on message " + message.getJMSMessageID());
                //    commonDao.saveAPILog(methodName, "msg_listener", "Before calling process on message with Message Id: "+message.getJMSMessageID(), null);
                //this.processOnMessage(message, messageVO);
                logger.debug("After calling process on message " + message.getJMSMessageID());
            } catch (JMSException | IOException ex) {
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
                    //sendEmail(ex.getMessage(), message);

                    String messageData = ((TextMessage) message).getText();
                    messageData = messageData.substring(0, messageData.indexOf("\"Message\":")) + "\"Message\":" + null + "," + messageData.substring(messageData.indexOf("\"MessageAttributes\":") - 1);
                    JSONObject json = new JSONObject(messageData);
                    JSONObject queueAttributes = json.getJSONObject("MessageAttributes");
                    String queueAttribute = queueAttributes.getJSONObject("queue_type").getString("Value");
                    if (ApplicationConstants.QUEUE_TYPE_TIMECARD.equals(queueAttribute)) {
                        logger.debug("Message Id before consuming process" + message.getJMSMessageID());
                        //	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before consuming process: "+message.getJMSMessageID(), null);
                        consumerProcessService.processConsumer(queueAttribute, null, message, "", 0);
                        //	commonDao.saveAPILog(methodName, "msg_listener", "Message Id after consuming process: "+message.getJMSMessageID(), null);
                        //message.acknowledge();
                    } else {
                        logger.debug("Message Id before acknowledging" + message.getJMSMessageID());
                        //	commonDao.saveAPILog(methodName, "msg_listener", "Message Id before acknowledging: "+message.getJMSMessageID(), null);
                        message.acknowledge();
                    }


                } catch (Exception e) {
                    logger.error("Exception in Class : " + e.getStackTrace()[1].getClassName() + " and Method : " + e.getStackTrace()[1].getMethodName() + " : " + e.getMessage());
                    //	commonDao.saveAPILog(methodName, "Exception", "Exception in Class : "+e.getStackTrace()[1].getClassName()+" and Method : "+e.getStackTrace()[1].getMethodName()+" : "+e.getMessage(), null);
                }
                // throw new RuntimeException(ex);
            }
        } else {
            throw new IllegalArgumentException("Message must be of type TextMessage");
        }
    }
}