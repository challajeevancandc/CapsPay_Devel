/**
 * 
 */
package com.capspay.util.aws;

import java.util.HashMap;
import java.util.Map;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import com.amazonaws.auth.DefaultAWSCredentialsProviderChain;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.sns.AmazonSNS;
import com.amazonaws.services.sns.AmazonSNSClientBuilder;
import com.amazonaws.services.sns.model.MessageAttributeValue;
import com.amazonaws.services.sns.model.PublishRequest;
import com.capspay.controller.gtn.GtnController;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class SNSSendMessage extends CommonProducer {
	private static final Logger logger = LoggerFactory.getLogger(SNSSendMessage.class);

	String topicArn;
	String region;

	public SNSSendMessage(String topicArn, String region) {
		super();
		this.topicArn = topicArn;
		this.region = region;
	}

	@Override
	public boolean sendToQueue(String obj, String type, Priority priority, String invoiceGroupId) throws Exception {
		try {
			logger.info("Sent To Queue has started ");
			Map<String, MessageAttributeValue> messageAttributes = new HashMap<>();
			MessageAttributeValue messageAttributeValue = new MessageAttributeValue();
			messageAttributeValue.setDataType(String.class.getSimpleName());
			messageAttributeValue.setStringValue(type);
			
			MessageAttributeValue messageAttributeValueInvGrp = new MessageAttributeValue();
			messageAttributeValueInvGrp.setDataType(String.class.getSimpleName());
			messageAttributeValueInvGrp.setStringValue(invoiceGroupId);
			
			messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE, messageAttributeValue);
			logger.info("The Message Attribute Value :" + messageAttributeValue);
			messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE_INVGRP, messageAttributeValueInvGrp);
			logger.info("The Message Attribute Value InvGrp :" + messageAttributeValueInvGrp);
			Regions regions = Regions.fromName(region);
			logger.info("Region :" + regions);
			AmazonSNS awsSNS = AmazonSNSClientBuilder.standard().withCredentials(new DefaultAWSCredentialsProviderChain())
					.withRegion(regions)
					.build();
			logger.info("AWS SNS topic list :" + awsSNS.listTopics().getTopics());
			if(awsSNS.listTopics().getTopics() == null || awsSNS.listTopics().getTopics().isEmpty()) {
				return false;
			}
			PublishRequest publishReq = new PublishRequest()
					.withTopicArn(topicArn)
					.withMessage(obj).withMessageAttributes(messageAttributes);
			awsSNS.publish(publishReq);
			return true;
		} catch (Exception e) {
			e.printStackTrace();
			return false;
		}
	}
}
