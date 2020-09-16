/**
 * 
 */
package com.capspay.util.aws;

import java.util.Date;
import java.util.HashMap;
import java.util.Map;

import com.amazonaws.auth.AWSStaticCredentialsProvider;
import com.amazonaws.auth.BasicAWSCredentials;
import com.amazonaws.regions.Regions;
import com.amazonaws.services.sns.AmazonSNS;
import com.amazonaws.services.sns.AmazonSNSClientBuilder;
import com.amazonaws.services.sns.model.MessageAttributeValue;
import com.amazonaws.services.sns.model.PublishRequest;
import com.capspay.queue.CommonProducer;
import com.capspay.queue.Priority;
import com.capspay.utils.ApplicationConstants;

/**
 * @author vyella
 *
 */
public class SNSSendMessage extends CommonProducer {

	String topicArn;
	String region;

	public SNSSendMessage(String topicArn, String region) {
		super();
		this.topicArn = topicArn;
		this.region = region;
	}

	@Override
	public boolean sendToQueue(String obj, String type, Priority priority) throws Exception {
		try {
			Map<String, MessageAttributeValue> messageAttributes = new HashMap<>();
			MessageAttributeValue messageAttributeValue = new MessageAttributeValue();
			messageAttributeValue.setDataType(String.class.getSimpleName());
			messageAttributeValue.setStringValue(type);
			messageAttributes.put(ApplicationConstants.QUEUE_MESSAGE_ATTRIBUTE, messageAttributeValue);

			Regions regions = Regions.fromName(region);
			AmazonSNS awsSNS = AmazonSNSClientBuilder.standard().withCredentials(new AWSStaticCredentialsProvider(new BasicAWSCredentials("AKIAZ2UCNPUIMNJK2NDP", "cgKhMse2/R/oftN5isPOoSH2JqYwPkl8VCrLNj4q")))
					.withRegion(regions)
					.build();
			PublishRequest publishReq = new PublishRequest()
					.withTopicArn(topicArn)
					.withMessage(obj).withMessageAttributes(messageAttributes);
			awsSNS.publish(publishReq);
			return true;
		} catch (Exception e) {
			return false;
		}
	}
}
