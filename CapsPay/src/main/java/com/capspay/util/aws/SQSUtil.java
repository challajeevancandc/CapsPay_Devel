package com.capspay.util.aws;

import java.io.IOException;
import java.util.List;

import javax.jms.BytesMessage;
import javax.jms.JMSException;
import javax.jms.ObjectMessage;
import javax.jms.TextMessage;

import com.amazon.sqs.javamessaging.AmazonSQSMessagingClientWrapper;
import com.amazon.sqs.javamessaging.SQSConnection;
import com.amazonaws.services.sqs.AmazonSQS;
import com.amazonaws.services.sqs.model.DeleteMessageRequest;
import com.amazonaws.services.sqs.model.Message;
import com.amazonaws.util.Base64;
import com.fasterxml.jackson.core.JsonParseException;
import com.fasterxml.jackson.databind.JsonMappingException;
import com.fasterxml.jackson.databind.ObjectMapper;

public class SQSUtil {
	
	  /**
     * A utility function to check the queue exists and create it if needed. For most  
     * use cases this is usually done by an administrator before the application is run. 
     */
    public static void ensureQueueExists(SQSConnection connection, String queueName) throws JMSException {
        AmazonSQSMessagingClientWrapper client = connection.getWrappedAmazonSQSClient();
        
        /**
         * In most cases, you can do this with just a createQueue call, but GetQueueUrl 
         * (called by queueExists) is a faster operation for the common case where the queue 
         * already exists. Also many users and roles have permission to call GetQueueUrl
         * but don't have permission to call CreateQueue.
         */
        if( !client.queueExists(queueName) ) {
            client.createQueue( queueName );
        }
    }
 
  
 
    public static MessageVO handleMessage(javax.jms.Message message) throws JMSException, JsonParseException, JsonMappingException, IOException {
        MessageVO messageVO = new MessageVO();
        if( message instanceof TextMessage ) {
            TextMessage txtMessage = ( TextMessage ) message;
            ObjectMapper mapper = new ObjectMapper();
			messageVO = mapper.readValue(txtMessage.getText(), MessageVO.class);
        } else if( message instanceof BytesMessage ){
            BytesMessage byteMessage = ( BytesMessage ) message;
            // Assume the length fits in an int - SQS only supports sizes up to 256k so that
            // should be true
            byte[] bytes = new byte[(int)byteMessage.getBodyLength()];
            byteMessage.readBytes(bytes);
            messageVO.setMessage(Base64.encodeAsString( bytes ));
        } 
        messageVO.setMessageId(message.getJMSMessageID());
        return messageVO;
    }
    
    public static MessageVO handleMessage(Message message) throws JMSException, JsonParseException, JsonMappingException, IOException {
    	MessageVO messageVO = null;
    	ObjectMapper mapper = new ObjectMapper();
    	messageVO = mapper.readValue(message.getBody(), MessageVO.class);
    	messageVO.setMessageId(message.getMessageId());
    	return messageVO;
    }
    
    
    public static void deleteMessage(List<Message> messages, String queueUrl, AmazonSQS sqsExtended) {
        // Delete the messages
        for (Message message : messages) {
            DeleteMessageRequest dmr = new DeleteMessageRequest();
            dmr.withQueueUrl(queueUrl).withReceiptHandle(message.getReceiptHandle());
            sqsExtended.deleteMessage(dmr);
        }

    }
}
