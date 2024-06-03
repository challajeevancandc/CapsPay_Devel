/**
 * 
 */
package com.capspay.queue;

import org.springframework.stereotype.Component;

/**
 * @author vyella
 *
 */
@Component
public abstract class CommonProducer {

	public abstract boolean sendToQueue(String obj, String type, Priority priority, String invoiceGroupId, String timecardHeaderId)throws Exception ;

}
